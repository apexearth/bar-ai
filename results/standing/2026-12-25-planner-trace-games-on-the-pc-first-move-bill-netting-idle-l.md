<!-- meta {"date": "2026-12-25", "topic": "standing", "title": "Planner trace games on the PC: first-move bill netting, idle lathe in the ladder, lines read at full pay", "games": 3, "W": 0, "L": 0, "w": 1, "l": 2, "inc20": 0.95, "verdict": "Not strength tests. (1) first lab 8.0 vs 7.8 min, income flat: no gain seen, not committed. (2) the term fires (26-50% unpaid from minute 6) but turrets barely moved: 24 by minute 10. (3) turrets 6 by minute 8 and 11 by minute 10, first advanced lab 6.5 min, four advanced extractors by 12.6; income 146 at minute 12, not higher. Full games on the Mac (brj12)."} -->
# Planner trace games on the PC: first-move bill netting, idle lathe in the ladder, lines read at full pay

- **Date:** 2026-12-25
- **Topic:** standing
- **Purpose:** Three 13-minute 4v4 Comet games vs BARb hard (+50, Cortex both, speed 20) on lane unlock, one per change on top of 617ca7fa: (1) an on-ladder start charged only the wait past the plan's own first-move bill (not kept, saved as a patch); (2) a nano turret credited only the lathe past what stands unpaid; (3) the same plus the army lines' output read at full pay (4ab6834e).
- **Result:** 3 games: won 0, lost 0, timeouts ahead 1, behind 2; income at 20 min x0.95 ours/theirs
- **Verdict:** Not strength tests. (1) first lab 8.0 vs 7.8 min, income flat: no gain seen, not committed. (2) the term fires (26-50% unpaid from minute 6) but turrets barely moved: 24 by minute 10. (3) turrets 6 by minute 8 and 11 by minute 10, first advanced lab 6.5 min, four advanced extractors by 12.6; income 146 at minute 12, not higher. Full games on the Mac (brj12).
- **Game build tested:** test-32305-b6ea122 (3 games) | **his lobby's build:** test-32368-452d1d6
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `6588918851+a5178e2ac27e` (1 games); Apexunlock-lane-unlock-standard = `6588918851+bf46854e5bad` (1 games); Apexunlock-lane-unlock-standard = `6588918851+f7c2f2fd1c8a` (1 games); BARb-stable-hard = `?` (3 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 13 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 13 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 13.0 | x0.71 | 6588918851+bf46854e5bad, ? | `matches/20261226-022038-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 13.0 | x1.40 | 6588918851+a5178e2ac27e, ? | `matches/20261226-022544-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 13.0 | x0.86 | 6588918851+f7c2f2fd1c8a, ? | `matches/20261226-022946-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.37 | 2.24 | - | ok |
| t2->4th moho (min) | 2.73 | 2.24 | 3.00 | ok |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -26.35 | -42.68 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.08 | 0.00 | 0.00 | ok, short of aim |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 23.33 | - | 0.00 | n/a |
| oldest plant order min | 2.40 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.33 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.83 | 4.83 | - | ok |
| -commander forward share, min 4-10 | 0.14 | 0.03 | - | ok |
| minute the commander first stood a quarter of the way out | 5.71 | 5.97 | - | ok |
| free extractor spots the commander walked past, minutes 1-8 | 6.58 | - | - | n/a |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 617.95 | 366.24 | - | worse, within noise (79% of resamples) |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.58 | 0.58 | - | ok |
| seconds the start stood with no gun after the commander left | 50.25 | 426.00 | - | ok |
| their gun-minutes on our ground by 20 | 6.67 | 0.00 | - | ok |
| their extractors on our ground at minute 10 | 0.33 | 0.33 | 0.00 | ok, short of aim |
| constructor trips over a minute, min 0-10 | 12.50 | - | - | n/a |
| mex lost to ticks by 10 min | 0.08 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.38 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.49 | 0.31 | 0.00 | worse, within noise (75% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 216.06 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 1.00 | 0.83 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 2.08 | 2.33 | - | ok |
| metal in ground guns at home by minute 5 | 213.75 | 227.50 | - | ok |
| radars and ground guns standing by minute 2 | 1.50 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -157.92 | -494.17 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.75 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 230.00 | 222.50 | - | ok |
| extractors short of the opponent at minute 5 | 0.33 | 1.83 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 2.42 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 21.17 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.75 | 0.00 | - | FAIL (worse than release, 96% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.31 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.58 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.50 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.22 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 2.33 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.39 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 110.00 | 12.08 | - | worse, within noise (69% of resamples) |
| constructors owed an escort that hold one (neg) | -0.69 | - | - | n/a |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | 28.00 | - | - | n/a |
| economy metal with no gun reaching it | 0.18 | 0.08 | - | worse, within noise (63% of resamples) |
| gun metal guarding less than its cost | 0.17 | 0.38 | - | ok |
| raider repeat kills /10min | 3.40 | 1.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -3.96 | -10.28 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.01 | - | - | n/a |
| lost per killed | 3.16 | 1.10 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.27 | -0.05 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.01 | 0.00 | worse, within noise (60% of resamples) |
| army lost outgunned | 0.67 | 0.57 | - | worse, within noise (77% of resamples) |
| army joins fights late | 0.23 | 0.21 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.56 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.44 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.61 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.97 | 0.35 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.28 | 0.28 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.87 | 0.48 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.31 | 0.19 | 0.00 | worse, within noise (57% of resamples) |
| half-built frames left with nobody building | 0.33 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.03 | 0.00 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.57 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.92 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.05 | 0.11 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.65 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 1.87 | 2.17 | - | ok |
| advanced constructor elections to repair or reclaim | - | - | - | n/a |
| buildings killed unanswered | 0.04 | 0.22 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.05 | 0.20 | 0.00 | ok, short of aim |
| army off the line | 0.11 | 0.10 | - | ok |
| army metal standing far from every building of our side | 0.06 | 0.13 | - | ok |
| army metal standing in the middle of the map | 0.10 | 0.14 | - | ok |
| minute the army first reached the enemy start nearest its own | 3.14 | 3.89 | - | ok |
| share of army metal lost to enemy towers by minute 20 | 0.24 | 0.18 | - | worse, within noise (76% of resamples) |
| army idle in our base while their army is in it | 0.24 | 0.24 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | - | - | n/a |
| -scouts and radar planes built /10min | -0.35 | -0.49 | - | ok |
| -army share in attack groups, min 10-20 | 0.00 | - | - | n/a |
| -fighters guarding per bomber sortie | -0.14 | - | - | n/a |
| minutes without a land lab | 0.46 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 11.00 | 16.11 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 71.50 | 117.08 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.42 | -4.50 | - | ok |
| army when the advanced lab starts (neg) | -975.00 | -987.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -7.03 | -10.27 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 3.58 | 2.25 | 0.00 | worse, within noise (66% of resamples) |
| share of started buildings dropped | 0.16 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| gantry metal in units under 30 s of income | - | - | - | n/a |
| ground army metal from advanced labs after the gantry | - | - | - | n/a |
| plant copies beyond one of each kind at the end, with a gantry | - | - | - | n/a |
| seats with no gantry unit in a 30+ minute game | - | - | 0.00 | n/a |
| gantry metal short of the opponent's (share) | - | - | - | n/a |
| basic generators and converters standing 10+ min after the first fusion | - | - | - | n/a |
| enemy metal killed by missile silos (share) | 0.00 | 0.00 | - | ok |
| opposing gantry metal per heavy gun standing at the end | - | - | - | n/a |
| defence under half its target while buildings die | 0.37 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.66 | - | 0.00 | n/a |
| wiped bomber runs | 0.56 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 11.46 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.81 | 0.58 | - | FAIL (worse than release, 96% of resamples) |
| air kills worth less than the plane | 0.66 | 0.95 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.22 | 0.22 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.29 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.05 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.85 | -1.16 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.80 | - | worse, within noise (64% of resamples) |
| army share (neg) | 0.45 | 0.51 | - | worse, within noise (68% of resamples) |
| share of the game stalled on energy | 0.70 | 0.40 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.04 | 0.06 | - | ok |
| share of the game stalled on metal | 0.67 | 0.27 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | - | - | - | n/a |
| same costly building started again unpaid /10min | 0.42 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.55 | 0.43 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.56 | 0.43 | - | ok |
| enemy buildings on our half, min 5-20 | 0.49 | 0.14 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -1.53 | -3.75 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.36 | 0.44 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 264.58 | 591.67 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | - | 0.00 | n/a |
| gun metal lost to longer-ranged killers /10min | 69.79 | 63.54 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | 0.49 | 0.54 | - | ok |
| games won or ahead | 0.67 | 0.50 | - | ok |

Contract: **FAIL (27)** over 3 games (12 of our seats, 12 release seats); 25 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.29 (run `python tools/anomaly.py build`)
```
