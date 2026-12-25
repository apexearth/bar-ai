<!-- meta {"date": "2026-12-25", "topic": "standing", "title": "Build a252c2f1, 25 min vs BARb hard and v0.5.28", "games": 2, "W": 0, "L": 0, "w": 0, "l": 2, "inc20": 0.44, "verdict": "Both behind at the time limit. BARb hard: extractors built 43 against 27 at minute 8 and income level to minute 8 (127 against 135), then 238 against 563 at minute 24. v0.5.28: behind from minute 4 (income 81 against 108), 216 against 796 at minute 24. The opening is closer than before against BARb; the mid game is not: no advanced economy by minute 15 while both opponents have one."} -->
# Build a252c2f1, 25 min vs BARb hard and v0.5.28

- **Date:** 2026-12-25
- **Topic:** standing
- **Purpose:** The long pair on the four planner fixes of 12-25 (builder risk, constructor sizing, turret bank, saved seconds).
- **Result:** 2 games: won 0, lost 0, timeouts ahead 0, behind 2; income at 20 min x0.44 ours/theirs
- **Verdict:** Both behind at the time limit. BARb hard: extractors built 43 against 27 at minute 8 and income level to minute 8 (127 against 135), then 238 against 563 at minute 24. v0.5.28: behind from minute 4 (income 81 against 108), 216 against 796 at minute 24. The opening is closer than before against BARb; the mid game is not: no advanced economy by minute 15 while both opponents have one.
- **Game build tested:** test-32305-b6ea122 (2 games) | **his lobby's build:** test-32362-9633836
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** Apex-v0.5.28-standard, BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (1 games); Apexgant-lane-gant-standard = `e69e20db27+5b83c61a5266` (2 games); BARb-stable-hard = `?` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 25 --speed 20 --write-dir matches/_engine-gant-a`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.54 | ?, e69e20db27+5b83c61a5266 | `matches/20261225-104459-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.36 | 3808f5663a+9d4856ba76ea, e69e20db27+5b83c61a5266 | `matches/20261225-104519-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.81 | 7.26 | - | ok |
| t2->4th moho (min) | 10.12 | 9.03 | 3.00 | worse, within noise (76% of resamples) |
| lab-job leaves/job | 0.38 | 0.52 | 0.00 | ok, short of aim |
| -income at T2 start | -27.63 | -33.38 | - | worse, within noise (74% of resamples) |
| adv plant frame x | - | 1.41 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.09 | 0.00 | ok |
| t2 cons given early | 0.75 | 0.00 | 0.00 | worse, within noise (76% of resamples) |
| supers before 4 moho | 0.00 | 0.25 | 0.00 | ok |
| lone t2 con minutes | 1.71 | 0.25 | 0.00 | worse, within noise (75% of resamples) |
| base lost /covered min | 485.17 | 6.25 | 0.00 | ok, short of aim |
| oldest plant order min | 4.55 | 3.35 | - | worse, within noise (68% of resamples) |
| no t2 by minute 20 | 0.12 | 0.00 | - | worse, within noise (73% of resamples) |
| frozen minutes | 0.75 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.38 | 0.56 | - | ok |
| com lost on their half | 0.12 | 0.00 | 0.00 | worse, within noise (76% of resamples) |
| commander lost anywhere | 0.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander about-turns, minutes 0-10 | 5.25 | 4.38 | - | ok |
| -commander forward share, min 4-10 | 0.08 | 0.11 | - | ok |
| minute the commander first stood a quarter of the way out | 6.23 | 5.12 | - | worse, within noise (73% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 7.00 | 8.50 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 825.99 | 412.97 | - | FAIL (worse than release, 100% of resamples) |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.62 | 0.75 | - | ok |
| seconds the start stood with no gun after the commander left | 5.22 | 192.86 | - | ok |
| their gun-minutes on our ground by 20 | 98.00 | 15.00 | - | worse, within noise (72% of resamples) |
| their extractors on our ground at minute 10 | 3.00 | 0.50 | 0.00 | worse, within noise (73% of resamples) |
| constructor trips over a minute, min 0-10 | 7.62 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.16 | 0.15 | - | ok |
| outlying extractors with no turret | 0.31 | 0.25 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 173.48 | 604.88 | - | ok |
| second advanced plant framed before the first stood | 0.38 | 0.25 | 0.00 | worse, within noise (68% of resamples) |
| no anti-air standing when enemy air came | 0.50 | 0.88 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 5.50 | 3.12 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 586.88 | 408.75 | - | worse, within noise (74% of resamples) |
| radars and ground guns standing by minute 2 | 2.75 | 1.12 | 0.00 | worse, within noise (78% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -238.75 | -298.75 | - | worse, within noise (75% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 7.12 | 5.75 | 0.00 | FAIL (worse than release, 100% of resamples) |
| advanced solar and nano metal started by minute 5 | 218.75 | 317.50 | - | ok |
| extractors short of the opponent at minute 5 | 1.00 | 2.50 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.62 | 0.38 | - | worse, within noise (76% of resamples) |
| walkers called back before reaching their site by minute 15 | 30.00 | 48.75 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.88 | 0.50 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 9.09 | 0.88 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -0.83 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.17 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 1.38 | 2.38 | - | ok |
| nano turrets started beside two open nano frames | 5.38 | 24.25 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 5.84 | 1.68 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.62 | 0.50 | - | worse, within noise (72% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.31 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.12 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 260.00 | 90.00 | - | worse, within noise (75% of resamples) |
| constructors owed an escort that hold one (neg) | -0.44 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 2.75 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 168.00 | 109.14 | - | worse, within noise (66% of resamples) |
| economy metal with no gun reaching it | 0.04 | 0.09 | - | ok |
| gun metal guarding less than its cost | 0.16 | 0.48 | - | ok |
| raider repeat kills /10min | 5.83 | 1.41 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.95 | -6.30 | - | ok |
| their army / ours, 8-12 min | 1.56 | 0.68 | - | FAIL (worse than release, 100% of resamples) |
| lost per killed | 4.22 | 0.79 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.37 | -0.15 | - | ok |
| bare-hands minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -1.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.10 | 0.00 | ok, short of aim |
| army lost outgunned | 0.64 | 0.39 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.26 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 11.93 | 8.18 | - | worse, within noise (76% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.40 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.73 | 0.48 | - | FAIL (worse than release, 100% of resamples) |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.61 | 0.99 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.72 | 0.42 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.62 | 0.60 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.24 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 0.38 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.08 | 0.10 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 2.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 1.25 | 0.50 | 0.00 | worse, within noise (74% of resamples) |
| building metal killed by long-range guns with no shield standing | 1030.00 | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.12 | - | worse, within noise (73% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.52 | 0.20 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 6.38 | 5.94 | - | ok |
| advanced constructor elections to repair or reclaim | 0.84 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.14 | 0.23 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.25 | 0.00 | ok, short of aim |
| army off the line | 0.23 | 0.20 | - | ok |
| army metal standing far from every building of our side | 0.04 | 0.07 | - | ok |
| army metal standing in the middle of the map | 0.04 | 0.21 | - | ok |
| minute the army first reached the enemy start nearest its own | 3.94 | 3.58 | - | ok |
| share of army metal lost to enemy towers by minute 20 | 0.28 | 0.53 | - | ok |
| army idle in our base while their army is in it | 0.20 | 0.14 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.25 | 0.34 | - | ok |
| -scouts and radar planes built /10min | -4.53 | -1.77 | - | ok |
| -army share in attack groups, min 10-20 | 0.00 | 0.16 | - | FAIL (worse than release, 100% of resamples) |
| -fighters guarding per bomber sortie | -0.08 | -0.00 | - | ok |
| minutes without a land lab | 0.66 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 6.75 | 9.71 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 78.59 | 91.48 | - | ok |
| basic extractors standing at minute 4 (neg) | -6.00 | -6.00 | - | ok |
| army when the advanced lab starts (neg) | -512.50 | -1542.50 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.94 | -9.70 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 6.62 | 3.88 | 0.00 | worse, within noise (74% of resamples) |
| share of started buildings dropped | 0.11 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 1.50 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.75 | 1.12 | - | worse, within noise (76% of resamples) |
| defence under half its target while buildings die | 0.31 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.73 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| wiped bomber runs | 0.66 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 3.26 | 1.71 | 0.00 | worse, within noise (75% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.00 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.78 | 0.72 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.50 | 0.75 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -2.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.31 | 0.45 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.16 | 0.05 | 0.00 | worse, within noise (72% of resamples) |
| ground given up share | 0.09 | 0.05 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.09 | -1.47 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.12 | 0.75 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.70 | 0.62 | - | ok |
| army share (neg) | 0.37 | 0.34 | - | ok |
| share of the game stalled on energy | 0.71 | 0.58 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.05 | 0.09 | - | ok |
| share of the game stalled on metal | 0.63 | 0.46 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -4.17 | -4.90 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.28 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.12 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.25 | 0.25 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.63 | 24.13 | - | ok |
| same costly building started again unpaid /10min | 1.61 | 1.56 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | 0.44 | 0.54 | - | worse, within noise (76% of resamples) |
| extractor share of the board, min 4-12 (neg) | 0.48 | 0.51 | - | worse, within noise (75% of resamples) |
| enemy buildings on our half, min 5-20 | 3.57 | 0.21 | 0.00 | worse, within noise (74% of resamples) |
| their basic towers killed /10min (neg) | -2.81 | -7.45 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.31 | 0.26 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 439.58 | 337.50 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 699.48 | 159.11 | - | FAIL (worse than release, 100% of resamples) |
| gun metal with no construction turret in reach, min 10-20 | 0.50 | 0.74 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (34)** over 2 games (8 of our seats, 8 release seats); 47 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
