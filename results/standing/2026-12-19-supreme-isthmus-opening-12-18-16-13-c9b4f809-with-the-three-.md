<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Supreme Isthmus opening: 12-18 16:13 (c9b4f809) with the three fixes", "games": 4, "W": 0, "L": 0, "w": 2, "l": 2, "inc20": 0.94, "verdict": "Opening fine: income at 10 min 34, 65, 40, 25 (mean 41); energy stalled 38-91 s by minute 5.5."} -->
# Supreme Isthmus opening: 12-18 16:13 (c9b4f809) with the three fixes

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** Same question, the next build. 4 games, 12 min, +0.
- **Result:** 4 games: won 0, lost 0, timeouts ahead 2, behind 2; income at 20 min x0.94 ours/theirs
- **Verdict:** Opening fine: income at 10 min 34, 65, 40, 25 (mean 41); energy stalled 38-91 s by minute 5.5.
- **Game build tested:** test-32279-1d0dc3b (4 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (4 games); Apexnano-lane-nano-standard = `d560111015` (4 games)
- **Maps:** Supreme Isthmus v1.8
- **Sides:** Cortex; **bonus:** 0; **time cap:** 12 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Supreme Isthmus v1.8 --minutes 12 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 12.0 | x0.75 | 3808f5663a+9d4856ba76ea, d560111015 | `matches/20261220-015958-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 1 | Supreme Isthmus v1.8 | Cortex | None | 0 | w | 12.0 | x1.24 | 3808f5663a+9d4856ba76ea, d560111015 | `matches/20261220-020128-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 12.0 | x0.67 | 3808f5663a+9d4856ba76ea, d560111015 | `matches/20261220-020259-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 3 | Supreme Isthmus v1.8 | Cortex | None | 0 | w | 12.0 | x1.23 | 3808f5663a+9d4856ba76ea, d560111015 | `matches/20261220-020429-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 0.53 | - | - | n/a |
| t2->4th moho (min) | 0.53 | - | 3.00 | n/a |
| lab-job leaves/job | - | 0.17 | 0.00 | n/a |
| -income at T2 start | -44.02 | -30.01 | - | ok |
| adv plant frame x | - | 1.52 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.36 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | - | 0.00 | n/a |
| lone t2 con minutes | 0.00 | - | 0.00 | n/a |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 0.90 | 1.20 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 1.75 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.25 | 2.50 | - | FAIL (worse than release, 96% of resamples) |
| -commander forward share, min 4-10 | 0.01 | 0.31 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.75 | 0.00 | 0.00 | worse, within noise (60% of resamples) |
| extractors with no turret reaching them | 0.86 | 0.49 | - | FAIL (worse than release, 96% of resamples) |
| outlying extractors with no turret | 0.96 | 0.54 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.05 | - | ok |
| mean metal banked, minutes 2 to 15 | 316.18 | 955.36 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | - | - | 0.00 | n/a |
| ground guns at home by minute 5 | 0.00 | 1.00 | - | ok |
| metal in ground guns at home by minute 5 | 0.00 | 168.75 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.00 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -642.50 | -211.25 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 2.25 | 3.50 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 115.00 | 0.00 | - | FAIL (worse than release, 94% of resamples) |
| extractors short of the opponent at minute 5 | 5.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.25 | 0.25 | - | ok |
| walkers called back before reaching their site by minute 15 | 13.25 | 31.75 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.50 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.68 | 1.72 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | - | 0.00 | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | - | 0.00 | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.75 | 0.75 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 0.48 | 10.84 | - | ok |
| basic plants framed by minute 6 | 1.00 | 1.25 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.97 | 0.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 0.00 | 36.25 | - | ok |
| constructors owed an escort that hold one (neg) | -0.54 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.75 | 0.41 | - | FAIL (worse than release, 94% of resamples) |
| gun metal guarding less than its cost | 0.59 | 0.61 | - | ok |
| raider repeat kills /10min | 2.08 | 8.00 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -10.21 | -6.50 | - | ok |
| their army / ours, 8-12 min | 0.43 | 0.67 | - | ok |
| lost per killed | 1.87 | 1.38 | - | worse, within noise (58% of resamples) |
| reclaimed / killed (neg) | -0.00 | - | - | n/a |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -5.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.00 | 0.00 | 0.00 | ok, short of aim |
| army lost outgunned | 0.04 | 0.73 | - | ok |
| army joins fights late | 0.20 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 0.21 | 6.25 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.84 | 0.69 | - | worse, within noise (66% of resamples) |
| building metal killed beside an idle escort | 0.24 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.21 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.00 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 0.99 | 0.72 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.16 | 0.10 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.50 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | - | - | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.18 | - | 0.00 | n/a |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.00 | 0.25 | 0.00 | ok |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.08 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.63 | 0.21 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 2.13 | 0.94 | - | worse, within noise (65% of resamples) |
| advanced constructor elections to repair or reclaim | - | - | - | n/a |
| buildings killed unanswered | 0.03 | 0.08 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.00 | 0.12 | 0.00 | ok |
| army off the line | 0.05 | 0.04 | - | ok |
| army idle in our base while their army is in it | 0.42 | 0.26 | - | worse, within noise (70% of resamples) |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | - | 0.00 | - | n/a |
| -scouts and radar planes built /10min | 0.00 | -1.50 | - | worse, within noise (77% of resamples) |
| -army share in attack groups, min 10-20 | 0.00 | 0.00 | - | ok |
| -fighters guarding per bomber sortie | - | - | - | n/a |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 5.50 | 8.50 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 124.17 | - | - | n/a |
| basic extractors standing at minute 4 (neg) | -4.50 | -10.00 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -3195.00 | -1312.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.54 | -8.73 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 1.50 | 1.75 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.02 | 0.05 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.20 | 0.25 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.82 | 13.83 | 0.00 | ok, short of aim |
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
| ground given up share | 0.06 | 0.05 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.79 | -1.17 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.62 | 0.61 | - | ok |
| army share (neg) | 0.46 | 0.36 | - | ok |
| share of the game stalled on energy | 0.27 | 0.13 | - | FAIL (worse than release, 94% of resamples) |
| share of the first 4 minutes stalled on energy | 0.26 | 0.01 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.27 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | - | - | - | n/a |
| same costly building started again unpaid /10min | 0.00 | 0.00 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.41 | 0.62 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 0.42 | 0.00 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.50 | 0.00 | - | ok |
| largest unit type, share of army metal | 0.89 | 0.38 | - | FAIL (worse than release, 100% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 0.00 | 0.00 | ok |
| games won or ahead | 0.75 | 0.50 | - | ok |

Contract: **FAIL (18)** over 4 games (4 of our seats, 4 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
