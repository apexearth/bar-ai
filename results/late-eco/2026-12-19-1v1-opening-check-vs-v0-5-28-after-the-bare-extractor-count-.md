<!-- meta {"date": "2026-12-19", "topic": "late-eco", "title": "1v1 opening check vs v0.5.28 after the bare-extractor count fix", "games": 4, "W": 0, "L": 0, "w": 1, "l": 3, "inc20": 0.6, "verdict": "Extractors at 5/8/12 min within the noise of the previous build on four maps, level or ahead at minute 20 on three of four; income at minute 20 x0.60 against the previous build's x0.73 (8 games), not resolved by four games. All four to the time limit."} -->
# 1v1 opening check vs v0.5.28 after the bare-extractor count fix

- **Date:** 2026-12-19
- **Topic:** late-eco
- **Purpose:** The same counter prices the opening's extractor guards; check the count fix does not slow the 1v1 opening.
- **Result:** 4 games: won 0, lost 0, timeouts ahead 1, behind 3; income at 20 min x0.60 ours/theirs
- **Verdict:** Extractors at 5/8/12 min within the noise of the previous build on four maps, level or ahead at minute 20 on three of four; income at minute 20 x0.60 against the previous build's x0.73 (8 games), not resolved by four games. All four to the time limit.
- **Game build tested:** test-32279-1d0dc3b (4 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (4 games); Apexunlock-lane-unlock-standard = `a95abed131+b384c8e72fba` (4 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.47 | 3808f5663a+9d4856ba76ea, a95abed131+b384c8e72fba | `matches/20261219-095328-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.71 | 3808f5663a+9d4856ba76ea, a95abed131+b384c8e72fba | `matches/20261219-095458-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.40 | 3808f5663a+9d4856ba76ea, a95abed131+b384c8e72fba | `matches/20261219-095628-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.01 | 3808f5663a+9d4856ba76ea, a95abed131+b384c8e72fba | `matches/20261219-095758-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.69 | 3.70 | - | worse, within noise (50% of resamples) |
| t2->4th moho (min) | 4.92 | 6.55 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.18 | 0.00 | ok |
| -income at T2 start | -35.95 | -31.41 | - | ok |
| adv plant frame x | - | 1.71 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.12 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.50 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.50 | 0.00 | ok |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 2.86 | 3.05 | - | ok |
| no t2 by minute 20 | 0.00 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 1.12 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.25 | 0.00 | 0.00 | worse, within noise (69% of resamples) |
| commander about-turns, minutes 0-10 | 5.75 | 2.50 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.51 | 0.32 | - | FAIL (worse than release, 91% of resamples) |
| outlying extractors with no turret | 0.60 | 0.39 | 0.00 | FAIL (worse than release, 97% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 298.04 | 436.36 | - | ok |
| second advanced plant framed before the first stood | 0.50 | 0.00 | 0.00 | FAIL (worse than release, 94% of resamples) |
| no anti-air standing when enemy air came | 0.50 | 0.50 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.50 | 1.00 | - | ok |
| metal in ground guns at home by minute 5 | 45.00 | 142.50 | - | ok |
| radars and ground guns standing by minute 2 | 0.25 | 0.50 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -352.50 | -205.00 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.50 | 5.00 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 57.50 | 185.00 | - | ok |
| extractors short of the opponent at minute 5 | 6.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.00 | 0.25 | - | ok |
| walkers called back before reaching their site by minute 15 | 23.25 | 48.00 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.25 | 0.75 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.53 | 2.75 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -1.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -1.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 2.50 | 6.50 | - | ok |
| nano turrets started beside two open nano frames | 2.25 | 3.50 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 8.14 | 3.95 | - | FAIL (worse than release, 94% of resamples) |
| basic plants framed by minute 6 | 1.75 | 1.50 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.49 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.50 | 0.00 | - | worse, within noise (65% of resamples) |
| constructor metal the enemy killed on their half by minute 20 | 132.50 | 350.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.42 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.25 | 0.50 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 158.50 | 190.00 | - | ok |
| economy metal with no gun reaching it | 0.38 | 0.16 | - | FAIL (worse than release, 95% of resamples) |
| gun metal guarding less than its cost | 0.61 | 0.61 | - | ok |
| raider repeat kills /10min | 6.25 | 7.50 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -9.38 | -11.25 | - | ok |
| their army / ours, 8-12 min | 0.62 | 0.50 | - | ok |
| lost per killed | 2.38 | 1.49 | - | FAIL (worse than release, 93% of resamples) |
| reclaimed / killed (neg) | -0.33 | -0.18 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -6.50 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.25 | 0.47 | - | ok |
| army joins fights late | 0.26 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 230.00 | 10.83 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.27 | 7.53 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.80 | 0.73 | - | ok |
| building metal killed beside an idle escort | 0.20 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.00 | 0.14 | 0.00 | FAIL (worse than release, 94% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.38 | 0.56 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.88 | 0.72 | 0.00 | worse, within noise (87% of resamples) |
| tower frames started and never finished | 0.27 | 0.21 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 1.25 | 0.00 | 0.00 | worse, within noise (73% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.06 | 0.08 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 2.50 | 2.50 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 1.75 | 0.50 | 0.00 | FAIL (worse than release, 93% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.16 | 0.23 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.86 | 0.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 2.62 | 3.19 | - | ok |
| advanced constructor elections to repair or reclaim | - | 0.00 | - | n/a |
| buildings killed unanswered | 0.05 | 0.18 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.05 | 0.23 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.16 | - | ok |
| army idle in our base while their army is in it | 0.68 | 0.34 | - | FAIL (worse than release, 100% of resamples) |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.09 | 0.38 | - | worse, within noise (84% of resamples) |
| -scouts and radar planes built /10min | -3.38 | -8.33 | - | worse, within noise (69% of resamples) |
| -army share in attack groups, min 10-20 | 0.11 | 0.29 | - | FAIL (worse than release, 90% of resamples) |
| -fighters guarding per bomber sortie | -0.45 | -0.03 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 5.50 | 5.50 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 95.02 | 99.26 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.25 | -10.25 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1310.00 | -1667.50 | - | worse, within noise (57% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -12.31 | -8.78 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 8.50 | 4.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.14 | 0.08 | 0.00 | worse, within noise (79% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.75 | 1.25 | - | ok |
| defence under half its target while buildings die | 0.37 | 0.20 | 0.00 | worse, within noise (82% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.69 | 0.00 | ok |
| wiped bomber runs | 0.00 | 0.00 | 0.00 | ok |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 17.29 | 7.32 | 0.00 | FAIL (worse than release, 94% of resamples) |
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
| air metal lost, share of air trade | 0.61 | 0.49 | - | worse, within noise (77% of resamples) |
| air kills worth less than the plane | 0.52 | 0.83 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.15 | 0.44 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.45 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.13 | 0.31 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.58 | -1.29 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.67 | 0.69 | - | ok |
| army share (neg) | 0.42 | 0.33 | - | ok |
| share of the game stalled on energy | 0.55 | 0.49 | - | worse, within noise (61% of resamples) |
| share of the first 4 minutes stalled on energy | 0.27 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.49 | 0.36 | - | FAIL (worse than release, 94% of resamples) |
| -log income at 20 | -4.10 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.25 | 0.50 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.69 | 38.45 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 1.39 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.38 | 0.62 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.46 | 1.14 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.75 | -3.06 | - | ok |
| largest unit type, share of army metal | 0.36 | 0.29 | - | worse, within noise (58% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 324.00 | 781.94 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (25)** over 4 games (4 of our seats, 4 release seats); 35 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
