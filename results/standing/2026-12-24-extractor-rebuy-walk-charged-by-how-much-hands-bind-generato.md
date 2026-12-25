<!-- meta {"date": "2026-12-24", "topic": "standing", "title": "Extractor rebuy walk charged by how much hands bind; generators at one build-speed record", "games": 4, "W": 0, "L": 0, "w": 1, "l": 3, "inc20": 0.65, "verdict": "Decision moved: keep 0 readings 69 of 168 to 34 of 168, extractor projects per seat 7-32 to 42-56 (14-min games). 25 min vs BARb hard: extractors 122/87, income m20 392/349 and m24 462/407, energy 15150/11272, army 85k/98k, metal built m20-24 375/391 per s; first game ahead of BARb on income at minute 24 with a full economy. vs v0.5.28: extractors 86/109, income 218/702, metal built per s 128/170 in m8-12 and 221/549 in m20-24: our build rate falls from 155 to 128 per s after minute 8 while theirs rises; not fixed. No winners."} -->
# Extractor rebuy walk charged by how much hands bind; generators at one build-speed record

- **Date:** 2026-12-24
- **Topic:** standing
- **Purpose:** Seats held 30-45 open extractor spots from minute 8 with 16 constructors building towers: a bare extractor read keep 0 in 124 of 157 samples because the rebuy walk was charged at the fleet's average earnings per hand
- **Result:** 4 games: won 0, lost 0, timeouts ahead 1, behind 3; income at 20 min x0.65 ours/theirs
- **Verdict:** Decision moved: keep 0 readings 69 of 168 to 34 of 168, extractor projects per seat 7-32 to 42-56 (14-min games). 25 min vs BARb hard: extractors 122/87, income m20 392/349 and m24 462/407, energy 15150/11272, army 85k/98k, metal built m20-24 375/391 per s; first game ahead of BARb on income at minute 24 with a full economy. vs v0.5.28: extractors 86/109, income 218/702, metal built per s 128/170 in m8-12 and 221/549 in m20-24: our build rate falls from 155 to 128 per s after minute 8 while theirs rises; not fixed. No winners.
- **Game build tested:** test-32305-b6ea122 (4 games) | **his lobby's build:** test-32347-d46b6e9
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** Apex-v0.5.28-standard, BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (3 games); Apexgant-lane-gant-standard = `ef7d765e00+0abf8dc905b0` (3 games); Apexgant-lane-gant-standard = `ef7d765e00+830e1c35cac7` (1 games); BARb-stable-hard = `?` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 14, 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b Apex:v0.5.28:standard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 14 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 14.0 | x0.59 | 3808f5663a+9d4856ba76ea, ef7d765e00+830e1c35cac7 | `matches/20261225-021727-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 14.0 | x0.54 | 3808f5663a+9d4856ba76ea, ef7d765e00+0abf8dc905b0 | `matches/20261225-022736-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x1.12 | ?, ef7d765e00+0abf8dc905b0 | `matches/20261225-023624-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.49 | 3808f5663a+9d4856ba76ea, ef7d765e00+0abf8dc905b0 | `matches/20261225-023648-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.37 | 4.40 | - | ok |
| t2->4th moho (min) | 6.97 | 7.16 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.75 | 0.33 | 0.00 | worse, within noise (84% of resamples) |
| -income at T2 start | -27.94 | -36.54 | - | worse, within noise (71% of resamples) |
| adv plant frame x | - | 1.84 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.23 | 0.00 | ok |
| t2 cons given early | 0.19 | 0.06 | 0.00 | ok, short of aim |
| supers before 4 moho | 0.00 | 0.90 | 0.00 | ok |
| lone t2 con minutes | 0.67 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 169.17 | 7.14 | 0.00 | ok, short of aim |
| oldest plant order min | 2.40 | 2.78 | - | ok |
| no t2 by minute 20 | 0.12 | 0.12 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.59 | 0.88 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.19 | 0.00 | 0.00 | FAIL (worse than release, 92% of resamples) |
| commander about-turns, minutes 0-10 | 5.75 | 4.69 | - | worse, within noise (50% of resamples) |
| -commander forward share, min 4-10 | 0.14 | 0.11 | - | ok |
| minute the commander first stood a quarter of the way out | 6.86 | 7.00 | - | ok |
| free extractor spots the commander walked past, minutes 1-8 | 7.25 | 7.75 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 742.09 | 568.49 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.38 | 0.44 | - | ok |
| seconds the start stood with no gun after the commander left | 46.05 | 96.33 | - | ok |
| their gun-minutes on our ground by 20 | 21.00 | 0.50 | - | worse, within noise (69% of resamples) |
| their extractors on our ground at minute 10 | 0.50 | 0.25 | 0.00 | ok, short of aim |
| constructor trips over a minute, min 0-10 | 19.06 | - | - | n/a |
| mex lost to ticks by 10 min | 0.06 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.20 | 0.14 | - | ok |
| outlying extractors with no turret | 0.43 | 0.20 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 93.72 | 497.94 | - | ok |
| second advanced plant framed before the first stood | 0.07 | 0.25 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.88 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground guns at home by minute 5 | 3.88 | 3.25 | - | ok |
| metal in ground guns at home by minute 5 | 394.69 | 430.62 | - | ok |
| radars and ground guns standing by minute 2 | 1.81 | 1.25 | 0.00 | worse, within noise (61% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -355.62 | -408.75 | - | worse, within noise (57% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.38 | 4.75 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 368.12 | 508.12 | - | ok |
| extractors short of the opponent at minute 5 | 2.94 | 0.56 | 0.00 | FAIL (worse than release, 94% of resamples) |
| extractor trips dropped by minute 5 | 2.62 | 0.56 | - | FAIL (worse than release, 99% of resamples) |
| walkers called back before reaching their site by minute 15 | 34.56 | 70.19 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.00 | 0.62 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.78 | 0.72 | - | FAIL (worse than release, 94% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -1.00 | -3.33 | - | worse, within noise (70% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.20 | -4.33 | - | worse, within noise (70% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 1.50 | 1.38 | - | ok |
| nano turrets started beside two open nano frames | 4.44 | 7.50 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.74 | 3.48 | - | worse, within noise (56% of resamples) |
| basic plants framed by minute 6 | 1.25 | 0.81 | - | worse, within noise (69% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.29 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.31 | 0.00 | - | worse, within noise (70% of resamples) |
| constructor metal the enemy killed on their half by minute 20 | 262.81 | 256.88 | - | ok |
| constructors owed an escort that hold one (neg) | -0.58 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 2.38 | 0.88 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 192.33 | 146.50 | - | worse, within noise (71% of resamples) |
| economy metal with no gun reaching it | 0.04 | 0.09 | - | ok |
| gun metal guarding less than its cost | 0.16 | 0.44 | - | ok |
| raider repeat kills /10min | 4.46 | 3.10 | 0.00 | worse, within noise (76% of resamples) |
| their mex killed /10min (neg) | -6.45 | -8.39 | - | ok |
| their army / ours, 8-12 min | 1.49 | 1.16 | - | worse, within noise (64% of resamples) |
| lost per killed | 1.71 | 0.89 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.28 | -0.16 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.59 | 0.55 | - | ok |
| army joins fights late | 0.29 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 11.54 | 12.97 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 0.00 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.65 | 0.62 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.98 | 0.23 | 0.00 | FAIL (worse than release, 92% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.81 | 0.83 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.75 | 0.63 | 0.00 | worse, within noise (74% of resamples) |
| tower frames started and never finished | 0.30 | 0.21 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.19 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 2.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.04 | 0.10 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 2.75 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 0.56 | 0.31 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | 1376.67 | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.19 | - | FAIL (worse than release, 94% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.54 | 0.21 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.13 | 3.17 | - | ok |
| advanced constructor elections to repair or reclaim | 0.74 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.13 | 0.12 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.12 | 0.22 | - | ok |
| army metal standing far from every building of our side | 0.05 | 0.08 | - | ok |
| army metal standing in the middle of the map | 0.07 | 0.29 | - | ok |
| minute the army first reached the enemy start nearest its own | 5.04 | 4.10 | - | ok |
| army idle in our base while their army is in it | 0.19 | 0.22 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.13 | 0.15 | - | ok |
| -scouts and radar planes built /10min | -0.49 | -2.08 | - | worse, within noise (68% of resamples) |
| -army share in attack groups, min 10-20 | 0.04 | 0.13 | - | worse, within noise (78% of resamples) |
| -fighters guarding per bomber sortie | -0.05 | -0.32 | - | worse, within noise (74% of resamples) |
| minutes without a land lab | 0.22 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 9.12 | 12.31 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 76.84 | 83.22 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.27 | -5.44 | - | FAIL (worse than release, 96% of resamples) |
| army when the advanced lab starts (neg) | -612.50 | -1100.00 | - | worse, within noise (58% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.06 | -11.88 | - | worse, within noise (84% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 5.38 | 3.88 | 0.00 | worse, within noise (64% of resamples) |
| share of started buildings dropped | 0.11 | 0.06 | 0.00 | worse, within noise (74% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.25 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.29 | 1.27 | - | ok |
| defence under half its target while buildings die | 0.32 | 0.15 | 0.00 | FAIL (worse than release, 96% of resamples) |
| minutes 2-10 without a constructor | 0.25 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.24 | 0.69 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.54 | 0.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.84 | 13.05 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.77 | 0.67 | - | worse, within noise (67% of resamples) |
| air kills worth less than the plane | 0.69 | 0.64 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -2.25 | - | worse, within noise (61% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.33 | 0.23 | 0.00 | worse, within noise (70% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.19 | 0.23 | 0.00 | ok, short of aim |
| ground given up share | 0.05 | 0.03 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.84 | -1.02 | - | worse, within noise (79% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.12 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.25 | 0.12 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.64 | 0.61 | - | ok |
| army share (neg) | 0.38 | 0.35 | - | ok |
| share of the game stalled on energy | 0.80 | 0.46 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.09 | 0.14 | - | ok |
| share of the game stalled on metal | 0.73 | 0.34 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -4.15 | -4.54 | - | worse, within noise (62% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.33 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.19 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.19 | 0.50 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.84 | 27.01 | - | ok |
| same costly building started again unpaid /10min | 1.79 | 1.11 | 0.00 | worse, within noise (82% of resamples) |
| extractor share, team game, min 8-20 (neg) | 0.48 | 0.51 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.47 | 0.51 | - | worse, within noise (64% of resamples) |
| enemy buildings on our half, min 5-20 | 1.20 | 0.11 | 0.00 | worse, within noise (57% of resamples) |
| their basic towers killed /10min (neg) | -2.40 | -4.53 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.32 | 0.34 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 428.12 | 510.42 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 199.55 | 143.10 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | 0.51 | 0.76 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (21)** over 4 games (16 of our seats, 16 release seats); 46 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
