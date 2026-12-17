<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Re-run: plant constructors by claim speed, record once, line worth at a fair share of the map", "games": 20, "W": 0, "L": 1, "w": 4, "l": 15, "inc20": 0.55, "verdict": "Kept. Metal at 10/14/20 25.7/46.0/58.4 (veh 38.2/42.0/38.4, lft 25.5/33.2/43.0): the veh minute-10 jump did not repeat, so it was batch noise; minute 20 is the best of the day but inside the same spread. Opening still 20 of 20 bot lab."} -->
# Re-run: plant constructors by claim speed, record once, line worth at a fair share of the map

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** The veh batch read metal at minute 10 38 vs the usual 25-27; this re-runs that code plus PlantLifeMInc (the bank change reverted) to see whether it holds. +0 vs BARb hard, Red Comet, 20 min.
- **Result:** 20 games: won 0, lost 1, timeouts ahead 4, behind 15; income at 20 min x0.55 ours/theirs
- **Verdict:** Kept. Metal at 10/14/20 25.7/46.0/58.4 (veh 38.2/42.0/38.4, lft 25.5/33.2/43.0): the veh minute-10 jump did not repeat, so it was batch noise; minute 20 is the best of the day but inside the same spread. Opening still 20 of 20 bot lab.
- **Game build tested:** test-32189-2da8472 (20 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard, Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `c23542b4a2+92fc863554db` (10 games); Apexplant-lane-plant-standard = `c23542b4a2+92fc863554db` (10 games); BARb-stable-hard = `?` (20 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.45 | ?, c23542b4a2+92fc863554db | `matches/20261216-235136-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.42 | ?, c23542b4a2+92fc863554db | `matches/20261216-235136-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.23 | ?, c23542b4a2+92fc863554db | `matches/20261216-235312-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.85 | ?, c23542b4a2+92fc863554db | `matches/20261216-235313-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.22 | ?, c23542b4a2+92fc863554db | `matches/20261216-235448-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | L | 17.82 | - | ?, c23542b4a2+92fc863554db | `matches/20261216-235449-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.35 | ?, c23542b4a2+92fc863554db | `matches/20261216-235616-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.23 | ?, c23542b4a2+92fc863554db | `matches/20261216-235622-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.51 | ?, c23542b4a2+92fc863554db | `matches/20261216-235752-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.09 | ?, c23542b4a2+92fc863554db | `matches/20261216-235801-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 10 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x3.12 | ?, c23542b4a2+92fc863554db | `matches/20261216-235927-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.62 | ?, c23542b4a2+92fc863554db | `matches/20261216-235938-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 12 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.53 | ?, c23542b4a2+92fc863554db | `matches/20261217-000105-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 13 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.43 | ?, c23542b4a2+92fc863554db | `matches/20261217-000113-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 14 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.32 | ?, c23542b4a2+92fc863554db | `matches/20261217-000242-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 15 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.44 | ?, c23542b4a2+92fc863554db | `matches/20261217-000250-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 16 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.24 | ?, c23542b4a2+92fc863554db | `matches/20261217-000419-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 17 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.48 | ?, c23542b4a2+92fc863554db | `matches/20261217-000427-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 18 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.23 | ?, c23542b4a2+92fc863554db | `matches/20261217-000555-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 19 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.70 | ?, c23542b4a2+92fc863554db | `matches/20261217-000607-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.93 | 4.33 | - | ok |
| t2->4th moho (min) | 5.36 | 4.33 | 3.00 | worse, within noise (48% of resamples) |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -25.95 | -38.72 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.36 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 2.11 | - | - | n/a |
| no t2 by minute 20 | 0.47 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.82 | 0.00 | - | worse, within noise (84% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.05 | 0.00 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 2.15 | 0.15 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.15 | 0.07 | - | ok |
| outlying extractors with no turret | 0.27 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 159.76 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.07 | 0.00 | n/a |
| ground guns at home by minute 5 | 4.45 | 2.90 | - | FAIL (worse than release, 92% of resamples) |
| metal in ground guns at home by minute 5 | 388.75 | 246.50 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 1.65 | 0.60 | 0.00 | FAIL (worse than release, 99% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -101.75 | -400.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.05 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.95 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 54.70 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.05 | 0.00 | - | worse, within noise (61% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.05 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.40 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 2.71 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.40 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.05 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.43 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.32 | 0.05 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.06 | 0.03 | - | ok |
| gun metal guarding less than its cost | 0.42 | 0.56 | - | ok |
| raider repeat kills /10min | 9.09 | 3.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.21 | -13.27 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.69 | - | - | n/a |
| lost per killed | 2.32 | 0.71 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.42 | -0.16 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.38 | 0.29 | - | worse, within noise (74% of resamples) |
| army joins fights late | 0.25 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 76.97 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.55 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.80 | - | - | n/a |
| building metal killed beside an idle escort | 0.28 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.62 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.28 | 0.06 | 0.00 | worse, within noise (54% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.61 | 0.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.18 | 0.11 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.13 | 0.35 | - | FAIL (worse than release, 97% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.64 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.72 | 2.11 | - | FAIL (worse than release, 98% of resamples) |
| advanced constructor elections to repair or reclaim | 1.00 | - | - | n/a |
| buildings killed unanswered | 0.08 | 0.09 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.06 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 9.65 | 12.10 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 100.28 | 91.58 | - | worse, within noise (83% of resamples) |
| basic extractors standing at minute 4 (neg) | -4.45 | -6.50 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2200.00 | -2395.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.99 | -12.00 | - | worse, within noise (59% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 3.35 | 1.60 | 0.00 | FAIL (worse than release, 94% of resamples) |
| share of started buildings dropped | 0.07 | 0.02 | 0.00 | FAIL (worse than release, 94% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.29 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | -0.04 | - | 0.00 | n/a |
| wiped bomber runs | 0.58 | - | 0.00 | n/a |
| runs turned back | 0.07 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 12.45 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.72 | - | - | n/a |
| air kills worth less than the plane | 0.69 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.07 | - | 0.00 | n/a |
| ground given up share | 0.16 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.23 | -1.40 | - | worse, within noise (66% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.10 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.66 | - | ok |
| army share (neg) | 0.57 | 0.37 | - | ok |
| share of the game stalled on energy | 0.39 | 0.37 | - | ok |
| share of the first 4 minutes stalled on energy | 0.27 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.28 | 0.25 | - | ok |
| -log income at 20 | -3.54 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.07 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.05 | -7.79 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.27 | 0.30 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 642.50 | 558.33 | 0.00 | ok, short of aim |
| games won or ahead | 0.05 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (29)** over 20 games (20 of our seats, 20 release seats); 22 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
