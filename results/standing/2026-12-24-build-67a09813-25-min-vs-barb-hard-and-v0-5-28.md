<!-- meta {"date": "2026-12-24", "topic": "standing", "title": "Build 67a09813, 25 min vs BARb hard and v0.5.28", "games": 2, "W": 0, "L": 0, "w": 1, "l": 1, "inc20": 0.74, "verdict": "Against BARb hard: income 803 against 436 at minute 24, extractors alive 33/31, no winner. Against v0.5.28: income 207 against 619; our bottom-middle commander died to a heavy tower they built on our half at minute 7.3 and two more commanders fell by minute 17; 53% of lost army metal went to towers. The tower change held against BARb and in the 16-minute game, not here."} -->
# Build 67a09813, 25 min vs BARb hard and v0.5.28

- **Date:** 2026-12-24
- **Topic:** standing
- **Purpose:** The long pair on the tower-odds and waiting-point change.
- **Result:** 2 games: won 0, lost 0, timeouts ahead 1, behind 1; income at 20 min x0.74 ours/theirs
- **Verdict:** Against BARb hard: income 803 against 436 at minute 24, extractors alive 33/31, no winner. Against v0.5.28: income 207 against 619; our bottom-middle commander died to a heavy tower they built on our half at minute 7.3 and two more commanders fell by minute 17; 53% of lost army metal went to towers. The tower change held against BARb and in the 16-minute game, not here.
- **Game build tested:** test-32305-b6ea122 (2 games) | **his lobby's build:** test-32362-9633836
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** Apex-v0.5.28-standard, BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (1 games); Apexgant-lane-gant-standard = `46ebda7959+20d00caccaca` (2 games); BARb-stable-hard = `?` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 25 --speed 20 --write-dir matches/_engine-gant-a`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x1.38 | 46ebda7959+20d00caccaca, ? | `matches/20261225-080600-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.39 | 3808f5663a+9d4856ba76ea, 46ebda7959+20d00caccaca | `matches/20261225-080621-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.80 | 7.47 | - | ok |
| t2->4th moho (min) | 7.47 | 7.47 | 3.00 | ok, short of aim |
| lab-job leaves/job | 1.00 | 0.54 | 0.00 | FAIL (worse than release, 100% of resamples) |
| -income at T2 start | -24.41 | -34.30 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 1.81 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.24 | 0.00 | ok |
| t2 cons given early | 0.88 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| supers before 4 moho | 0.00 | 0.86 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 18.39 | 0.00 | 0.00 | ok, short of aim |
| oldest plant order min | 3.69 | 4.54 | - | ok |
| no t2 by minute 20 | 0.25 | 0.12 | - | worse, within noise (76% of resamples) |
| frozen minutes | 0.25 | 0.25 | 0.00 | ok, short of aim |
| com minutes on their half | 1.12 | 1.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.38 | 0.12 | 0.00 | worse, within noise (74% of resamples) |
| commander about-turns, minutes 0-10 | 6.25 | 4.00 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.09 | 0.12 | - | ok |
| minute the commander first stood a quarter of the way out | 8.08 | 4.17 | - | FAIL (worse than release, 100% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 5.88 | 6.00 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 598.21 | 415.35 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.25 | 0.88 | - | worse, within noise (72% of resamples) |
| seconds the start stood with no gun after the commander left | 0.89 | 226.25 | - | ok |
| their gun-minutes on our ground by 20 | 48.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| their extractors on our ground at minute 10 | 0.50 | 1.00 | 0.00 | ok, short of aim |
| constructor trips over a minute, min 0-10 | 23.25 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.17 | 0.10 | - | ok |
| outlying extractors with no turret | 0.39 | 0.25 | 0.00 | worse, within noise (72% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 87.69 | 447.66 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.88 | 0.50 | 0.00 | worse, within noise (72% of resamples) |
| ground guns at home by minute 5 | 4.12 | 2.62 | - | worse, within noise (77% of resamples) |
| metal in ground guns at home by minute 5 | 436.88 | 275.62 | - | worse, within noise (77% of resamples) |
| radars and ground guns standing by minute 2 | 2.62 | 1.12 | 0.00 | worse, within noise (75% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -277.50 | -605.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 3.25 | 4.75 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 287.50 | 247.50 | - | ok |
| extractors short of the opponent at minute 5 | 1.75 | 1.38 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 2.88 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 42.62 | 36.38 | - | worse, within noise (75% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.00 | 0.50 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.26 | 0.60 | - | worse, within noise (72% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -1.20 | -5.00 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.20 | -6.00 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 2.75 | 2.50 | - | ok |
| nano turrets started beside two open nano frames | 5.38 | 7.50 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 5.89 | 2.54 | - | worse, within noise (77% of resamples) |
| basic plants framed by minute 6 | 1.25 | 0.50 | - | worse, within noise (72% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.45 | 0.16 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 240.00 | 354.38 | - | ok |
| constructors owed an escort that hold one (neg) | -0.51 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 2.00 | 0.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 244.12 | 143.43 | - | worse, within noise (70% of resamples) |
| economy metal with no gun reaching it | 0.03 | 0.10 | - | ok |
| gun metal guarding less than its cost | 0.12 | 0.38 | - | ok |
| raider repeat kills /10min | 4.90 | 2.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.89 | -9.11 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.28 | 0.90 | - | FAIL (worse than release, 100% of resamples) |
| lost per killed | 2.65 | 0.89 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.36 | -0.15 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -1.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.62 | 0.56 | - | worse, within noise (72% of resamples) |
| army joins fights late | 0.22 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 12.92 | 6.82 | - | worse, within noise (76% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.60 | 0.65 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.78 | 0.52 | 0.00 | worse, within noise (77% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.41 | 0.89 | 0.00 | worse, within noise (73% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.78 | 0.46 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.27 | 0.12 | 0.00 | worse, within noise (72% of resamples) |
| half-built frames left with nobody building | 0.38 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.07 | 0.07 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 4.00 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 0.62 | 0.12 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.02 | 0.21 | - | worse, within noise (71% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.51 | 0.16 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 6.75 | 6.48 | - | ok |
| advanced constructor elections to repair or reclaim | 0.80 | 0.17 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.11 | 0.12 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.11 | 0.00 | ok, short of aim |
| army off the line | 0.13 | 0.22 | - | ok |
| army metal standing far from every building of our side | 0.04 | 0.08 | - | ok |
| army metal standing in the middle of the map | 0.07 | 0.25 | - | ok |
| minute the army first reached the enemy start nearest its own | 3.02 | 4.27 | - | ok |
| share of army metal lost to enemy towers by minute 20 | 0.44 | 0.44 | - | ok |
| army idle in our base while their army is in it | 0.13 | 0.09 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.18 | 0.22 | - | ok |
| -scouts and radar planes built /10min | -0.83 | -0.62 | - | ok |
| -army share in attack groups, min 10-20 | 0.01 | 0.17 | - | FAIL (worse than release, 100% of resamples) |
| -fighters guarding per bomber sortie | -0.13 | -0.07 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 11.38 | 9.00 | - | FAIL (worse than release, 100% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 69.86 | 96.87 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.38 | -4.88 | - | ok |
| army when the advanced lab starts (neg) | -482.50 | -1297.50 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.68 | -13.77 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 6.38 | 4.00 | 0.00 | worse, within noise (78% of resamples) |
| share of started buildings dropped | 0.12 | 0.02 | 0.00 | worse, within noise (74% of resamples) |
| minutes at 200+ metal income with no gantry | 0.50 | 1.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.38 | 1.50 | - | ok |
| defence under half its target while buildings die | 0.25 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.52 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.50 | 0.65 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 12.36 | 2.38 | 0.00 | worse, within noise (77% of resamples) |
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
| air metal lost, share of air trade | 0.87 | 0.71 | - | worse, within noise (73% of resamples) |
| air kills worth less than the plane | 0.57 | 0.61 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.17 | 0.10 | 0.00 | worse, within noise (74% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.29 | 0.39 | 0.00 | ok, short of aim |
| ground given up share | 0.08 | 0.04 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.31 | -1.31 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.12 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.25 | 0.75 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.64 | 0.66 | - | ok |
| army share (neg) | 0.36 | 0.38 | - | ok |
| share of the game stalled on energy | 0.77 | 0.48 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.08 | 0.15 | - | ok |
| share of the game stalled on metal | 0.68 | 0.32 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -4.23 | -4.29 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.33 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.12 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 1.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.15 | 24.97 | - | ok |
| same costly building started again unpaid /10min | 1.88 | 1.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor share, team game, min 8-20 (neg) | 0.51 | 0.47 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.50 | 0.48 | - | ok |
| enemy buildings on our half, min 5-20 | 1.57 | 0.29 | 0.00 | worse, within noise (72% of resamples) |
| their basic towers killed /10min (neg) | -2.14 | -4.32 | - | worse, within noise (76% of resamples) |
| largest unit type, share of army metal | 0.30 | 0.28 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 487.50 | 543.75 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 141.41 | 216.41 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | 0.47 | 0.68 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (29)** over 2 games (8 of our seats, 8 release seats); 42 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
