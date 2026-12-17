<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "The bank a build draws on, less what ordered builds still owe; a plant's units priced at a fair share of the map", "games": 20, "W": 0, "L": 0, "w": 2, "l": 18, "inc20": 0.4, "verdict": "Bank change reverted: opening still 20 of 20 bot lab (vehicle value 5.6 -> 20.9 vs lab 33.8); metal at 10/14/20 38.2/42.0/38.4 -> 26.5/35.3/34.4, extractors at 10 12.0 -> 10.4, energy at 20 1092 -> 845. Back to the lft levels (25.5/33.2/43.0), so the veh batch's minute-10 jump is in doubt; re-running veh + the map-share line worth."} -->
# The bank a build draws on, less what ordered builds still owe; a plant's units priced at a fair share of the map

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** The first plant is chosen on frame 1 with no income, and ValueOf's feed held a flat half of the bank back, so a 590 m vehicle plant read 147 s of build against the lab's 16. The feed now holds back only what ordered builds owe past what income pays over this build. Plant line worth priced at the income of our seats' share of the map's spots (PlantLifeMInc, 45.9 m/s on Red Comet). +0 vs BARb hard, Red Comet, 20 min; baseline veh.
- **Result:** 20 games: won 0, lost 0, timeouts ahead 2, behind 18; income at 20 min x0.40 ours/theirs
- **Verdict:** Bank change reverted: opening still 20 of 20 bot lab (vehicle value 5.6 -> 20.9 vs lab 33.8); metal at 10/14/20 38.2/42.0/38.4 -> 26.5/35.3/34.4, extractors at 10 12.0 -> 10.4, energy at 20 1092 -> 845. Back to the lft levels (25.5/33.2/43.0), so the veh batch's minute-10 jump is in doubt; re-running veh + the map-share line worth.
- **Game build tested:** test-32189-2da8472 (20 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard, Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `c23542b4a2+a19e0d3a03ae` (10 games); Apexplant-lane-plant-standard = `c23542b4a2+a19e0d3a03ae` (10 games); BARb-stable-hard = `?` (20 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.30 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-233437-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.31 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-233438-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.86 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-233615-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.14 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-233618-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.23 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-233751-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.30 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-233753-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.65 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-233925-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.63 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-233926-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.31 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-234100-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.26 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-234100-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 10 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.30 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-234234-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.64 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-234237-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 12 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.24 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-234409-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 13 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.36 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-234410-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 14 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.52 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-234543-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 15 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.29 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-234544-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 16 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.40 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-234718-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 17 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.37 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-234719-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 18 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.14 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-234852-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 19 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.49 | ?, c23542b4a2+a19e0d3a03ae | `matches/20261216-234856-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.69 | 4.05 | - | ok |
| t2->4th moho (min) | 4.99 | 4.05 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -27.24 | -38.72 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.73 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 5.10 | - | 0.00 | n/a |
| oldest plant order min | 2.25 | - | - | n/a |
| no t2 by minute 20 | 0.45 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.55 | 0.00 | - | worse, within noise (54% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.55 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.13 | 0.06 | - | ok |
| outlying extractors with no turret | 0.29 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 155.06 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 4.10 | 3.10 | - | ok |
| metal in ground guns at home by minute 5 | 359.00 | 263.50 | - | worse, within noise (87% of resamples) |
| radars and ground guns standing by minute 2 | 1.40 | 0.70 | 0.00 | worse, within noise (84% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -38.50 | -326.50 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.25 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 2.55 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 47.35 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.03 | 0.00 | - | worse, within noise (56% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.20 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.30 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 1.95 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.45 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.45 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.20 | 0.10 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.07 | 0.02 | - | ok |
| gun metal guarding less than its cost | 0.41 | 0.50 | - | ok |
| raider repeat kills /10min | 8.32 | 2.53 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.55 | -11.78 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.78 | - | - | n/a |
| lost per killed | 2.35 | 0.75 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.45 | -0.08 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.36 | 0.33 | - | ok |
| army joins fights late | 0.23 | 0.23 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 64.47 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.30 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.83 | - | - | n/a |
| building metal killed beside an idle escort | 0.20 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.35 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.38 | 0.03 | 0.00 | FAIL (worse than release, 96% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.61 | 0.32 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.20 | 0.12 | 0.00 | ok, short of aim |
| basic share of solar-type generator starts, minutes 8-20 | 0.62 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.59 | 1.67 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | 0.89 | - | - | n/a |
| buildings killed unanswered | 0.09 | 0.08 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.06 | 0.08 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 7.85 | 10.65 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 97.48 | 113.77 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.00 | -6.20 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2190.00 | -3475.00 | - | FAIL (worse than release, 99% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -12.61 | -12.28 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 3.20 | 1.40 | 0.00 | FAIL (worse than release, 96% of resamples) |
| share of started buildings dropped | 0.07 | 0.03 | 0.00 | worse, within noise (81% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.08 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.30 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.05 | - | 0.00 | n/a |
| wiped bomber runs | 0.21 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 12.77 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.51 | - | - | n/a |
| air kills worth less than the plane | 0.78 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.05 | - | 0.00 | n/a |
| ground given up share | 0.14 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.98 | -1.62 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.78 | 0.70 | - | ok |
| army share (neg) | 0.58 | 0.39 | - | ok |
| share of the game stalled on energy | 0.38 | 0.35 | - | ok |
| share of the first 4 minutes stalled on energy | 0.25 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.28 | 0.24 | - | ok |
| -log income at 20 | -3.38 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.15 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.17 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.85 | -7.19 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.24 | 0.33 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 742.50 | 752.78 | 0.00 | ok, short of aim |
| games won or ahead | 0.15 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (27)** over 20 games (20 of our seats, 20 release seats); 20 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
