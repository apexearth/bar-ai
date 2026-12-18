<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Old generators: the reclaim's pull-over-income flag removed", "games": 4, "W": 1, "L": 3, "w": 0, "l": 0, "inc20": 0.67, "verdict": "Reverted: wind and solars standing past minute 25 52 (release 23, before 51); generators reclaimed then bought again 6.05 per 10 min (release 0.10): the planner buys back what is eaten. W1 L3. The missing cost is on the buy side: the ground a small generator holds"} -->
# Old generators: the reclaim's pull-over-income flag removed

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Retire a dwarfed generator whenever the surplus left after what generators already being reclaimed made covers its output; the flag that read short at 7,900 E/s spare removed. Comet Catcher vs BARb hard +50, 40 min, Armada and Cortex x2 (build also carried the standing-labs and bank-fed lab changes, since dropped)
- **Result:** 4 games: won 1, lost 3, timeouts ahead 0, behind 0; income at 20 min x0.67 ours/theirs
- **Verdict:** Reverted: wind and solars standing past minute 25 52 (release 23, before 51); generators reclaimed then bought again 6.05 per 10 min (release 0.10): the planner buys back what is eaten. W1 L3. The missing cost is on the buy side: the ground a small generator holds
- **Game build tested:** test-32279-1d0dc3b (4 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `c367a49512+054506ec1369` (4 games); BARb-stable-hard = `?` (4 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 40 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 26.78 | x0.39 | ?, c367a49512+054506ec1369 | `matches/20261218-202802-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 34.43 | x1.12 | ?, c367a49512+054506ec1369 | `matches/20261218-203024-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | L | 35.44 | x0.44 | ?, c367a49512+054506ec1369 | `matches/20261218-203337-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | W | 21.84 | x1.06 | ?, c367a49512+054506ec1369 | `matches/20261218-203641-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.70 | 18.75 | - | ok |
| t2->4th moho (min) | 6.84 | 18.75 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -41.62 | -40.42 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 1.00 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 3.31 | - | - | n/a |
| no t2 by minute 20 | 0.25 | 0.00 | - | worse, within noise (67% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.50 | 0.00 | - | ok |
| com lost on their half | 0.25 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| commander lost anywhere | 0.75 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander about-turns, minutes 0-10 | 5.25 | 7.00 | - | ok |
| mex lost to ticks by 10 min | 2.75 | 0.00 | 0.00 | FAIL (worse than release, 97% of resamples) |
| extractors with no turret reaching them | 0.42 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.54 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.01 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 930.08 | - | - | n/a |
| second advanced plant framed before the first stood | 0.75 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 1.50 | 2.25 | - | ok |
| metal in ground guns at home by minute 5 | 130.00 | 197.50 | - | ok |
| radars and ground guns standing by minute 2 | 0.50 | 0.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -37.50 | -672.50 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | 1.00 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 3.00 | 0.00 | 0.00 | worse, within noise (73% of resamples) |
| minutes 4-12 with nothing raiding | 3.25 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 115.00 | 547.50 | - | ok |
| extractors short of the opponent at minute 5 | 1.50 | 0.50 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 2.50 | 0.00 | - | FAIL (worse than release, 94% of resamples) |
| walkers called back before reaching their site by minute 15 | 56.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.85 | 0.00 | - | FAIL (worse than release, 94% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 6.00 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| nano turrets started beside two open nano frames | 6.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 5.36 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 3.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.27 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 2.75 | 0.00 | - | FAIL (worse than release, 93% of resamples) |
| constructor metal the enemy killed on their half by minute 20 | 230.00 | 165.00 | - | worse, within noise (61% of resamples) |
| constructors owed an escort that hold one (neg) | -0.32 | - | - | n/a |
| fusions short of the opponent at minute 20 | 1.50 | 0.50 | 0.00 | worse, within noise (56% of resamples) |
| seconds a fusion takes to build | 143.39 | - | - | n/a |
| economy metal with no gun reaching it | 0.21 | 0.13 | - | ok |
| gun metal guarding less than its cost | 0.60 | 0.48 | - | worse, within noise (55% of resamples) |
| raider repeat kills /10min | 34.74 | 3.86 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -8.37 | -32.79 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.82 | - | - | n/a |
| lost per killed | 2.70 | 0.54 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.32 | -0.06 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.32 | 0.28 | - | ok |
| army joins fights late | 0.32 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 257.68 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 11.27 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.81 | - | - | n/a |
| building metal killed beside an idle escort | 0.20 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 6.05 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.37 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.84 | 0.31 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.26 | 0.07 | 0.00 | FAIL (worse than release, 98% of resamples) |
| half-built frames left with nobody building | 0.50 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 4.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.08 | 0.05 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | 52.10 | 22.93 | 0.00 | FAIL (worse than release, 100% of resamples) |
| fusions standing at the first advanced fusion | 4.00 | 4.00 | - | ok |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 5.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | 2835.00 | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.15 | 0.16 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.88 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.77 | 4.38 | - | ok |
| advanced constructor elections to repair or reclaim | 0.87 | - | - | n/a |
| buildings killed unanswered | 0.10 | 0.21 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.28 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 12.25 | 16.50 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 84.76 | 122.97 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.50 | -5.50 | - | worse, within noise (65% of resamples) |
| army when the advanced lab starts (neg) | -2230.00 | -3850.00 | - | worse, within noise (83% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -9.73 | -8.63 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 18.50 | 4.75 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.18 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 2.25 | 1.00 | - | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.73 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.59 | - | 0.00 | n/a |
| wiped bomber runs | 0.75 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 5.53 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.75 | - | - | n/a |
| air kills worth less than the plane | 0.50 | - | - | n/a |
| strike wing size at first contact (neg) | -2.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.08 | - | 0.00 | n/a |
| ground given up share | 0.39 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.91 | -2.47 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 30.00 | 30.00 | - | ok |
| ground cleared then not built on | 0.25 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.53 | - | ok |
| army share (neg) | 0.54 | 0.37 | - | ok |
| share of the game stalled on energy | 0.35 | 0.36 | - | ok |
| share of the first 4 minutes stalled on energy | 0.11 | 0.06 | - | worse, within noise (49% of resamples) |
| share of the game stalled on metal | 0.17 | 0.03 | - | worse, within noise (89% of resamples) |
| -log income at 20 | -4.97 | -5.34 | - | worse, within noise (68% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | 3.60 | - | - | n/a |
| heaviest units standing idle, longest min | 0.08 | 0.04 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.50 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | -2.00 | - | n/a |
| large sites open, seconds of income | 2.28 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 1.47 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.50 | 0.50 | - | ok |
| enemy buildings on our half, min 5-20 | 1.34 | 1.56 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -5.38 | -13.06 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.20 | 0.26 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3013.07 | 1417.94 | 0.00 | worse, within noise (72% of resamples) |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (30)** over 4 games (4 of our seats, 4 release seats); 30 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
