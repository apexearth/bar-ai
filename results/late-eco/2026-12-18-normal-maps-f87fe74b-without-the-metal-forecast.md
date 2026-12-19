<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Normal maps: f87fe74b without the metal forecast", "games": 8, "W": 0, "L": 0, "w": 5, "l": 3, "inc20": 0.81, "verdict": "Level with the control: minute 20 mean 193 (control 195), ahead of BARb in 6 of 8, median x1.42/x1.62. The forecast is the regression: it budgets bills on income from extractors not yet built by the same hands and metal"} -->
# Normal maps: f87fe74b without the metal forecast

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** 1v1 vs BARb hard +50, 20 min, Tangerine, Comet, Carrot, Isthmus, both sides. Knock-out: gPnBuildM back on today's income
- **Result:** 8 games: won 0, lost 0, timeouts ahead 5, behind 3; income at 20 min x0.81 ours/theirs
- **Verdict:** Level with the control: minute 20 mean 193 (control 195), ahead of BARb in 6 of 8, median x1.42/x1.62. The forecast is the regression: it budgets bills on income from extractors not yet built by the same hands and metal
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `f87fe74b62+edf5367d649e` (8 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Supreme Isthmus v2.1, Tangerine_Remake 1.0
- **Sides:** Armada/Cortex, Cortex/Armada; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Tangerine_Remake 1.0 --minutes 20 --handicap 50 --speed 20 --sides Armada,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Tangerine_Remake 1.0 | Armada/Cortex | None | 0 | w | 20.0 | x1.36 | ?, f87fe74b62+edf5367d649e | `matches/20261218-234657-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Armada/Cortex | None | 0 | l | 20.0 | x0.85 | ?, f87fe74b62+edf5367d649e | `matches/20261218-234849-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Carrot Mountains v2.0 | Armada/Cortex | None | 0 | w | 20.0 | x1.01 | ?, f87fe74b62+edf5367d649e | `matches/20261218-235032-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Supreme Isthmus v2.1 | Armada/Cortex | None | 0 | l | 20.0 | x0.39 | ?, f87fe74b62+edf5367d649e | `matches/20261218-235231-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Tangerine_Remake 1.0 | Cortex/Armada | None | 0 | w | 20.0 | x1.01 | ?, f87fe74b62+edf5367d649e | `matches/20261218-235425-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | l | 20.0 | x0.27 | ?, f87fe74b62+edf5367d649e | `matches/20261218-235622-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Carrot Mountains v2.0 | Cortex/Armada | None | 0 | w | 20.0 | x1.38 | ?, f87fe74b62+edf5367d649e | `matches/20261218-235801-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Supreme Isthmus v2.1 | Cortex/Armada | None | 0 | w | 20.0 | x1.08 | ?, f87fe74b62+edf5367d649e | `matches/20261218-235949-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.80 | 6.85 | - | ok |
| t2->4th moho (min) | 6.03 | 6.85 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -40.19 | -42.80 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.02 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.29 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 2.05 | - | - | n/a |
| no t2 by minute 20 | 0.12 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 6.88 | 3.38 | - | FAIL (worse than release, 99% of resamples) |
| mex lost to ticks by 10 min | 2.88 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| extractors with no turret reaching them | 0.58 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.65 | 0.14 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.08 | 0.01 | - | worse, within noise (72% of resamples) |
| mean metal banked, minutes 2 to 15 | 713.59 | - | - | n/a |
| second advanced plant framed before the first stood | 0.25 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 0.62 | 0.75 | - | ok |
| metal in ground guns at home by minute 5 | 54.38 | 64.38 | - | ok |
| radars and ground guns standing by minute 2 | 0.38 | 0.12 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -79.38 | -553.75 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 2.25 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 287.50 | 403.75 | - | ok |
| extractors short of the opponent at minute 5 | 1.12 | 0.75 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 0.62 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 48.62 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.50 | 0.00 | - | FAIL (worse than release, 95% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 3.51 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -3.60 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -4.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 7.62 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 4.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 4.34 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.60 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 35.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.37 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.88 | 0.12 | 0.00 | worse, within noise (70% of resamples) |
| seconds a fusion takes to build | 160.05 | - | - | n/a |
| economy metal with no gun reaching it | 0.37 | 0.07 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.41 | 0.50 | - | ok |
| raider repeat kills /10min | 9.44 | 2.36 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.69 | -17.43 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.70 | - | - | n/a |
| lost per killed | 2.38 | 0.77 | - | FAIL (worse than release, 99% of resamples) |
| reclaimed / killed (neg) | -0.46 | -0.08 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.37 | 0.42 | - | ok |
| army joins fights late | 0.22 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 119.69 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.70 | - | - | n/a |
| building metal killed beside an idle escort | 0.41 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.88 | 0.00 | 0.00 | FAIL (worse than release, 91% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.75 | 0.14 | 0.00 | worse, within noise (87% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.88 | 0.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.19 | 0.11 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.12 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.08 | 0.06 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.75 | 0.00 | 0.00 | worse, within noise (74% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.02 | 0.05 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.71 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.43 | 2.18 | - | worse, within noise (71% of resamples) |
| advanced constructor elections to repair or reclaim | 0.15 | - | - | n/a |
| buildings killed unanswered | 0.08 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.11 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 9.62 | 13.00 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 103.56 | 121.00 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.75 | -5.12 | - | ok |
| army when the advanced lab starts (neg) | -2095.00 | -3532.50 | - | worse, within noise (84% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -9.58 | -9.42 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 4.62 | 1.62 | 0.00 | FAIL (worse than release, 93% of resamples) |
| share of started buildings dropped | 0.06 | 0.02 | 0.00 | worse, within noise (60% of resamples) |
| minutes at 200+ metal income with no gantry | 2.00 | 0.75 | 0.00 | worse, within noise (53% of resamples) |
| advanced plants standing before the first gantry | 2.00 | 1.00 | - | FAIL (worse than release, 91% of resamples) |
| defence under half its target while buildings die | 0.56 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.25 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 12.27 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.69 | - | - | n/a |
| air kills worth less than the plane | 0.59 | - | - | n/a |
| strike wing size at first contact (neg) | -2.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.10 | - | 0.00 | n/a |
| ground given up share | 0.35 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.39 | -1.91 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.12 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.77 | 0.62 | - | ok |
| army share (neg) | 0.38 | 0.36 | - | ok |
| share of the game stalled on energy | 0.35 | 0.23 | - | FAIL (worse than release, 96% of resamples) |
| share of the first 4 minutes stalled on energy | 0.16 | 0.03 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.26 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -5.34 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | 0.01 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.33 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.75 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.54 | 0.46 | - | ok |
| enemy buildings on our half, min 5-20 | 0.25 | 0.59 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.00 | -3.06 | - | worse, within noise (76% of resamples) |
| largest unit type, share of army metal | 0.36 | 0.29 | - | worse, within noise (65% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 464.00 | 1530.56 | 0.00 | ok, short of aim |
| games won or ahead | 0.75 | 0.50 | - | ok |

Contract: **FAIL (28)** over 8 games (8 of our seats, 8 release seats); 28 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
