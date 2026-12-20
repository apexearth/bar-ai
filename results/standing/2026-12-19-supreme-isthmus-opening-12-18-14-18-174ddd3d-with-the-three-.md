<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Supreme Isthmus opening: 12-18 14:18 (174ddd3d) with the three fixes", "games": 4, "W": 0, "L": 0, "w": 2, "l": 2, "inc20": 0.95, "verdict": "Opening fine: income at 10 min 29, 22, 65, 62 (mean 44.5)."} -->
# Supreme Isthmus opening: 12-18 14:18 (174ddd3d) with the three fixes

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** Where the Supreme Isthmus energy stall came in. 4 games, 12 min, +0. Bar builds average income at 10 min ~50, today's code with the fixes ~20 (10 games).
- **Result:** 4 games: won 0, lost 0, timeouts ahead 2, behind 2; income at 20 min x0.95 ours/theirs
- **Verdict:** Opening fine: income at 10 min 29, 22, 65, 62 (mean 44.5).
- **Game build tested:** test-32279-1d0dc3b (4 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (4 games); Apexplant-lane-plant-standard = `d560111015` (4 games)
- **Maps:** Supreme Isthmus v1.8
- **Sides:** Cortex; **bonus:** 0; **time cap:** 12 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Supreme Isthmus v1.8 --minutes 12 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 12.0 | x0.78 | 3808f5663a+9d4856ba76ea, d560111015 | `matches/20261220-015958-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 12.0 | x0.57 | 3808f5663a+9d4856ba76ea, d560111015 | `matches/20261220-020128-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | w | 12.0 | x1.21 | 3808f5663a+9d4856ba76ea, d560111015 | `matches/20261220-020259-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Supreme Isthmus v1.8 | Cortex | None | 0 | w | 12.0 | x1.56 | 3808f5663a+9d4856ba76ea, d560111015 | `matches/20261220-020429-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 0.03 | - | - | n/a |
| t2->4th moho (min) | 0.03 | - | 3.00 | n/a |
| lab-job leaves/job | - | 0.30 | 0.00 | n/a |
| -income at T2 start | -62.43 | -19.85 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.35 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | - | 0.00 | n/a |
| lone t2 con minutes | 0.00 | - | 0.00 | n/a |
| base lost /covered min | - | 0.00 | 0.00 | n/a |
| oldest plant order min | 1.33 | 0.99 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 1.62 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 2.25 | 3.00 | - | ok |
| -commander forward share, min 4-10 | 0.04 | 0.32 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.25 | 0.00 | ok |
| extractors with no turret reaching them | 0.86 | 0.52 | - | FAIL (worse than release, 96% of resamples) |
| outlying extractors with no turret | 1.00 | 0.59 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.02 | 0.05 | - | ok |
| mean metal banked, minutes 2 to 15 | 667.26 | 836.88 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | - | - | 0.00 | n/a |
| ground guns at home by minute 5 | 0.00 | 0.25 | - | ok |
| metal in ground guns at home by minute 5 | 0.00 | 22.50 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.50 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -506.25 | -323.75 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.25 | 3.25 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 172.50 | 242.50 | - | ok |
| extractors short of the opponent at minute 5 | 7.25 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.75 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 18.75 | 34.50 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.75 | 0.50 | - | FAIL (worse than release, 93% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.89 | 1.63 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | - | 0.00 | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | - | 0.00 | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.75 | 1.25 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 0.30 | 10.59 | - | ok |
| basic plants framed by minute 6 | 1.75 | 1.00 | - | worse, within noise (80% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.97 | 0.28 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 36.25 | 72.50 | - | ok |
| constructors owed an escort that hold one (neg) | -0.60 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.73 | 0.25 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.47 | 0.55 | - | ok |
| raider repeat kills /10min | 5.00 | 6.25 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -8.75 | -8.75 | - | ok |
| their army / ours, 8-12 min | 0.59 | 0.55 | - | ok |
| lost per killed | 0.83 | 1.67 | - | ok |
| reclaimed / killed (neg) | -0.09 | - | - | n/a |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -6.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.00 | 0.00 | ok, short of aim |
| army lost outgunned | 0.19 | 0.80 | - | ok |
| army joins fights late | 0.31 | 0.30 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 0.62 | 7.00 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.73 | 0.71 | - | ok |
| building metal killed beside an idle escort | 0.35 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.42 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.25 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 0.99 | 0.77 | 0.00 | FAIL (worse than release, 95% of resamples) |
| tower frames started and never finished | 0.43 | 0.20 | 0.00 | worse, within noise (77% of resamples) |
| half-built frames left with nobody building | 0.00 | 0.00 | 0.00 | ok |
| share of advanced extractors the enemy killed | - | - | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.07 | - | 0.00 | n/a |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.00 | 0.00 | 0.00 | ok |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.11 | - | worse, within noise (68% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.75 | 0.33 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes until a lost extractor spot is retaken | 1.90 | 0.67 | - | worse, within noise (80% of resamples) |
| advanced constructor elections to repair or reclaim | - | - | - | n/a |
| buildings killed unanswered | 0.01 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.01 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.04 | - | ok |
| army idle in our base while their army is in it | - | 0.28 | - | n/a |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | - | - | - | n/a |
| -scouts and radar planes built /10min | -0.21 | -0.50 | - | ok |
| -army share in attack groups, min 10-20 | 0.00 | 0.00 | - | ok |
| -fighters guarding per bomber sortie | - | - | - | n/a |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 5.75 | 6.75 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 111.12 | 150.89 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.25 | -11.25 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2980.00 | -1150.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.78 | -7.19 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 2.50 | 0.75 | 0.00 | worse, within noise (86% of resamples) |
| share of started buildings dropped | 0.08 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | - | 1.00 | - | n/a |
| defence under half its target while buildings die | 0.32 | 0.27 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 10.02 | 7.60 | 0.00 | worse, within noise (78% of resamples) |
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
| air metal lost, share of air trade | - | - | - | n/a |
| air kills worth less than the plane | - | - | - | n/a |
| strike wing size at first contact (neg) | - | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | - | 0.00 | n/a |
| ground given up share | 0.06 | 0.12 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.90 | -1.05 | - | worse, within noise (62% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.66 | 0.60 | - | ok |
| army share (neg) | 0.44 | 0.34 | - | ok |
| share of the game stalled on energy | 0.16 | 0.29 | - | ok |
| share of the first 4 minutes stalled on energy | 0.19 | 0.02 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.13 | 0.26 | - | ok |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | - | - | - | n/a |
| same costly building started again unpaid /10min | 0.00 | 0.25 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.44 | 0.59 | - | FAIL (worse than release, 96% of resamples) |
| enemy buildings on our half, min 5-20 | 1.42 | 0.42 | 0.00 | worse, within noise (54% of resamples) |
| their basic towers killed /10min (neg) | -1.25 | -0.50 | - | ok |
| largest unit type, share of army metal | 0.85 | 0.54 | - | FAIL (worse than release, 100% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 195.00 | 0.00 | ok |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (15)** over 4 games (4 of our seats, 4 release seats); 18 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
