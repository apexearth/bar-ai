<!-- meta {"date": "2026-12-16", "topic": "t2-lab-timing", "title": "Great Divide 1v1 Legion +50 vs BARb hard: checkpoint c8c32ae5 (lab site, displaced work, upgrade keep, stay price)", "games": 8, "W": 4, "L": 3, "w": 1, "l": 0, "inc20": 1.05, "verdict": "4 won, 3 lost, 1 timeout; with his two watched wins 6-3. Our T2 lab first in 6 of 8 (median minute 11.7). Energy spilled after minute 10 6-32% (BARb 2-30%): converters lag."} -->
# Great Divide 1v1 Legion +50 vs BARb hard: checkpoint c8c32ae5 (lab site, displaced work, upgrade keep, stay price)

- **Date:** 2026-12-16
- **Topic:** t2-lab-timing
- **Purpose:** His request after three watched wins: 8 more games of the same setup on the committed checkpoint.
- **Result:** 8 games: won 4, lost 3, timeouts ahead 1, behind 0; income at 20 min x1.05 ours/theirs
- **Verdict:** 4 won, 3 lost, 1 timeout; with his two watched wins 6-3. Our T2 lab first in 6 of 8 (median minute 11.7). Energy spilled after minute 10 6-32% (BARb 2-30%): converters lag.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `44c4f27531+5beff5d0d6b7` (8 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Great Divide V1
- **Sides:** Legion; **bonus:** 50; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Great Divide --minutes 40 --handicap 50 --speed 20 --sides Armada,Armada --sides Legion,Legion`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Great Divide V1 | Legion | None | 0 | W | 37.4 | x2.86 | 44c4f27531+5beff5d0d6b7, ? | `matches/20261217-061410-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Great Divide V1 | Legion | None | 0 | L | 26.69 | x0.45 | 44c4f27531+5beff5d0d6b7, ? | `matches/20261217-061416-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Great Divide V1 | Legion | None | 0 | W | 18.26 | - | 44c4f27531+5beff5d0d6b7, ? | `matches/20261217-061743-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Great Divide V1 | Legion | None | 0 | w | 40.0 | x0.87 | 44c4f27531+5beff5d0d6b7, ? | `matches/20261217-062002-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Great Divide V1 | Legion | None | 0 | W | 10.9 | - | 44c4f27531+5beff5d0d6b7, ? | `matches/20261217-062016-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 5 | Great Divide V1 | Legion | None | 0 | L | 31.05 | x0.76 | 44c4f27531+5beff5d0d6b7, ? | `matches/20261217-062135-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 6 | Great Divide V1 | Legion | None | 0 | W | 28.64 | x3.02 | 44c4f27531+5beff5d0d6b7, ? | `matches/20261217-062524-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 7 | Great Divide V1 | Legion | None | 0 | L | 25.46 | x0.53 | 44c4f27531+5beff5d0d6b7, ? | `matches/20261217-062707-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.29 | 15.01 | - | ok |
| t2->4th moho (min) | 6.86 | 15.01 | 3.00 | ok, short of aim |
| lab-job leaves/job | 1.00 | - | 0.00 | n/a |
| -income at T2 start | -30.09 | -32.40 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 2.86 | - | - | n/a |
| no t2 by minute 20 | 0.00 | 0.17 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.50 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.38 | 0.00 | 0.00 | FAIL (worse than release, 97% of resamples) |
| commander about-turns, minutes 0-10 | 5.62 | 4.00 | - | worse, within noise (64% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 1.00 | 1.00 | - | ok |
| outlying extractors with no turret | 1.00 | 1.00 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.00 | 0.05 | - | ok |
| mean metal banked, minutes 2 to 15 | 143.77 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | - | 0.00 | n/a |
| ground guns at home by minute 5 | 0.00 | 0.00 | - | ok |
| metal in ground guns at home by minute 5 | 0.00 | 0.00 | - | ok |
| radars and ground guns standing by minute 2 | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -159.38 | -212.50 | - | worse, within noise (56% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 0.62 | 0.62 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 4.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 31.12 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 2.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.40 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -1.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.83 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 2.25 | 0.00 | - | worse, within noise (89% of resamples) |
| nano turrets started beside two open nano frames | 13.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 3.84 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.06 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 1.00 | 0.00 | - | FAIL (worse than release, 92% of resamples) |
| constructors owed an escort that hold one (neg) | -0.48 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.14 | 1.00 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 166.33 | - | - | n/a |
| economy metal with no gun reaching it | 1.00 | 1.00 | - | ok |
| gun metal guarding less than its cost | - | - | - | n/a |
| raider repeat kills /10min | 7.21 | 2.19 | 0.00 | FAIL (worse than release, 97% of resamples) |
| their mex killed /10min (neg) | -4.27 | -3.91 | - | ok |
| their army / ours, 8-12 min | 0.64 | - | - | n/a |
| lost per killed | 2.20 | 0.72 | - | FAIL (worse than release, 97% of resamples) |
| reclaimed / killed (neg) | -0.28 | -0.06 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.25 | 0.37 | - | ok |
| army joins fights late | 0.27 | 0.36 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 123.37 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 11.33 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.01 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.25 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.69 | - | - | n/a |
| building metal killed beside an idle escort | 0.13 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.99 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.00 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 1.00 | 1.00 | 0.00 | ok, short of aim |
| tower frames started and never finished | - | - | 0.00 | n/a |
| half-built frames left with nobody building | 0.62 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.20 | 0.13 | 0.00 | worse, within noise (63% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | - | - | - | n/a |
| basic share of solar-type generator starts, minutes 8-20 | 0.69 | 0.44 | 0.00 | worse, within noise (85% of resamples) |
| minutes until a lost extractor spot is retaken | 4.30 | 3.71 | - | ok |
| advanced constructor elections to repair or reclaim | 0.70 | - | - | n/a |
| buildings killed unanswered | 0.03 | 0.05 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.04 | 0.02 | 0.00 | ok, short of aim |
| army off the line | 0.02 | 0.02 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 22.62 | 25.88 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 93.97 | 76.85 | - | FAIL (worse than release, 100% of resamples) |
| basic extractors standing at minute 4 (neg) | -5.12 | -5.12 | - | ok |
| army when the advanced lab starts (neg) | -1445.00 | -1980.00 | - | worse, within noise (59% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.61 | -9.98 | - | worse, within noise (78% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 5.25 | 3.38 | 0.00 | worse, within noise (72% of resamples) |
| share of started buildings dropped | 0.07 | 0.08 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 3.75 | 0.00 | 0.00 | FAIL (worse than release, 94% of resamples) |
| advanced plants standing before the first gantry | 1.75 | 1.29 | - | ok |
| defence under half its target while buildings die | 0.18 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.83 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 11.61 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | - | - | - | n/a |
| air kills worth less than the plane | - | - | - | n/a |
| strike wing size at first contact (neg) | - | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | - | 0.00 | n/a |
| ground given up share | 0.30 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.16 | -1.92 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.14 | 0.00 | 0.00 | ok, short of aim |
| first gantry order minute | 28.00 | 28.00 | - | ok |
| ground cleared then not built on | 0.75 | 0.00 | 0.00 | worse, within noise (79% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.58 | - | ok |
| army share (neg) | 0.60 | 0.43 | - | ok |
| share of the game stalled on energy | 0.34 | 0.30 | - | ok |
| share of the first 4 minutes stalled on energy | 0.11 | 0.06 | - | ok |
| share of the game stalled on metal | 0.26 | 0.14 | - | FAIL (worse than release, 99% of resamples) |
| -log income at 20 | -4.40 | -4.70 | - | worse, within noise (59% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 9.45 | 23.00 | - | ok |
| heaviest units standing idle, longest min | - | 0.67 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.00 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.12 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.36 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.31 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.52 | -5.62 | - | FAIL (worse than release, 98% of resamples) |
| largest unit type, share of army metal | 0.24 | 0.37 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 0.00 | 0.00 | ok |
| games won or ahead | 0.62 | 0.50 | - | ok |

Contract: **FAIL (19)** over 8 games (8 of our seats, 8 release seats); 23 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
