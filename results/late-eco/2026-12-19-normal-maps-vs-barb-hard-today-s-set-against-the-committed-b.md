<!-- meta {"date": "2026-12-19", "topic": "late-eco", "title": "Normal maps vs BARb hard: today's set against the committed build", "games": 20, "W": 1, "L": 1, "w": 8, "l": 10, "inc20": 0.64, "verdict": "Metal at minute 20, mean of 4: control 135, np 150, nn 150, nr ~86 (one Comet collapse, one game ended). No regression; Comet Catcher is weak in the committed build too (early BARb raids kill every extractor and we never recover)."} -->
# Normal maps vs BARb hard: today's set against the committed build

- **Date:** 2026-12-19
- **Topic:** late-eco
- **Purpose:** Comet Catcher x2, Tangerine, Carrot, Cortex vs Armada, 20 min at +50: does the field-income / crew / converter / C++ set hurt maps without a metal field? nc = committed build (control); np = full set, pull-back on (the beta); nn = full set, pull-back off; nr = pull-back off without the crew change; nm = first set, other sides.
- **Result:** 20 games: won 1, lost 1, timeouts ahead 8, behind 10; income at 20 min x0.64 ours/theirs
- **Verdict:** Metal at minute 20, mean of 4: control 135, np 150, nn 150, nr ~86 (one Comet collapse, one game ended). No regression; Comet Catcher is weak in the committed build too (early BARb raids kill every extractor and we never recover).
- **Game build tested:** test-32279-1d0dc3b (20 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard, Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `65c713bba6+788aa9f447d1` (4 games); Apexplant-lane-plant-standard = `65c713bba6+ce10429a168e` (4 games); Apexunlock-lane-unlock-standard = `65c713bba6` (4 games); Apexunlock-lane-unlock-standard = `65c713bba6+6d9a77aa748c` (8 games); BARb-stable-hard = `?` (20 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Supreme Isthmus v2.1, Tangerine_Remake 1.0
- **Sides:** Armada/Cortex, Cortex/Armada; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 20 --handicap 50 --speed 20 --sides Cortex,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | l | 20.0 | x0.22 | 65c713bba6, ? | `matches/20261219-030756-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Tangerine_Remake 1.0 | Cortex/Armada | None | 0 | l | 20.0 | x0.51 | 65c713bba6, ? | `matches/20261219-030940-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | l | 20.0 | x0.62 | 65c713bba6, ? | `matches/20261219-031148-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Carrot Mountains v2.0 | Cortex/Armada | None | 0 | w | 20.0 | x2.22 | 65c713bba6, ? | `matches/20261219-031338-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | l | 20.0 | x0.10 | 65c713bba6+ce10429a168e, ? | `matches/20261219-030507-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Tangerine_Remake 1.0 | Cortex/Armada | None | 0 | w | 20.0 | x1.45 | 65c713bba6+ce10429a168e, ? | `matches/20261219-030652-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | l | 20.0 | x0.37 | 65c713bba6+ce10429a168e, ? | `matches/20261219-030902-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Carrot Mountains v2.0 | Cortex/Armada | None | 0 | w | 20.0 | x1.45 | 65c713bba6+ce10429a168e, ? | `matches/20261219-031047-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 8 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | l | 20.0 | x0.42 | 65c713bba6+6d9a77aa748c, ? | `matches/20261219-025048-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 9 | Tangerine_Remake 1.0 | Cortex/Armada | None | 0 | l | 20.0 | x0.16 | 65c713bba6+6d9a77aa748c, ? | `matches/20261219-025228-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 10 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | l | 20.0 | x0.47 | 65c713bba6+6d9a77aa748c, ? | `matches/20261219-025413-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 11 | Carrot Mountains v2.0 | Cortex/Armada | None | 0 | w | 20.0 | x4.39 | 65c713bba6+6d9a77aa748c, ? | `matches/20261219-025558-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 12 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | l | 20.0 | x0.01 | 65c713bba6+788aa9f447d1, ? | `matches/20261219-025820-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 13 | Tangerine_Remake 1.0 | Cortex/Armada | None | 0 | w | 20.0 | x6.04 | 65c713bba6+788aa9f447d1, ? | `matches/20261219-025947-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 14 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | l | 20.0 | x0.52 | 65c713bba6+788aa9f447d1, ? | `matches/20261219-030143-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 15 | Carrot Mountains v2.0 | Cortex/Armada | None | 0 | W | 13.76 | - | 65c713bba6+788aa9f447d1, ? | `matches/20261219-030328-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 16 | Tangerine_Remake 1.0 | Armada/Cortex | None | 0 | w | 20.0 | x1.11 | 65c713bba6+6d9a77aa748c, ? | `matches/20261219-024256-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 17 | Comet Catcher Remake 1.8 | Armada/Cortex | None | 0 | L | 19.28 | - | 65c713bba6+6d9a77aa748c, ? | `matches/20261219-024453-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 18 | Carrot Mountains v2.0 | Armada/Cortex | None | 0 | w | 20.0 | x2.45 | 65c713bba6+6d9a77aa748c, ? | `matches/20261219-024620-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 19 | Supreme Isthmus v2.1 | Armada/Cortex | None | 0 | w | 20.0 | x1.64 | 65c713bba6+6d9a77aa748c, ? | `matches/20261219-024825-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.19 | 7.33 | - | ok |
| t2->4th moho (min) | 5.14 | 7.33 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -47.84 | -44.62 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.12 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 430.00 | - | 0.00 | n/a |
| oldest plant order min | 2.29 | - | - | n/a |
| no t2 by minute 20 | 0.11 | - | - | n/a |
| frozen minutes | 0.10 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.03 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.05 | 0.00 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 7.40 | 3.80 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 3.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.68 | 0.14 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.77 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.07 | 0.03 | - | ok |
| mean metal banked, minutes 2 to 15 | 777.66 | - | - | n/a |
| second advanced plant framed before the first stood | 0.32 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 0.25 | 1.35 | - | ok |
| metal in ground guns at home by minute 5 | 21.50 | 115.75 | - | ok |
| radars and ground guns standing by minute 2 | 0.10 | 0.20 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -94.25 | -316.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 3.05 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 272.00 | 450.00 | - | ok |
| extractors short of the opponent at minute 5 | 2.20 | 0.30 | 0.00 | FAIL (worse than release, 98% of resamples) |
| extractor trips dropped by minute 5 | 0.65 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 57.80 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.50 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.40 | 0.00 | - | FAIL (worse than release, 94% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 2.40 | 0.00 | - | FAIL (worse than release, 95% of resamples) |
| nano turrets started beside two open nano frames | 1.45 | 0.00 | - | worse, within noise (88% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 5.04 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.65 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.53 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.20 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 217.50 | 13.25 | - | FAIL (worse than release, 94% of resamples) |
| constructors owed an escort that hold one (neg) | -0.38 | - | - | n/a |
| fusions short of the opponent at minute 20 | 1.42 | 0.21 | 0.00 | FAIL (worse than release, 99% of resamples) |
| seconds a fusion takes to build | 131.55 | - | - | n/a |
| economy metal with no gun reaching it | 0.46 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.49 | 0.50 | - | ok |
| raider repeat kills /10min | 13.76 | 2.49 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.68 | -18.19 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.71 | - | - | n/a |
| lost per killed | 2.85 | 0.61 | - | FAIL (worse than release, 99% of resamples) |
| reclaimed / killed (neg) | -0.39 | -0.12 | - | ok |
| bare-hands minutes | 0.20 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.37 | 0.40 | - | ok |
| army joins fights late | 0.22 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 47.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.53 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.81 | - | - | n/a |
| building metal killed beside an idle escort | 0.24 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.95 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.82 | 0.06 | 0.00 | FAIL (worse than release, 99% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.92 | 0.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.35 | 0.14 | 0.00 | FAIL (worse than release, 98% of resamples) |
| half-built frames left with nobody building | 0.65 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.09 | 0.07 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 2.45 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.05 | 0.06 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.77 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.18 | 1.73 | - | FAIL (worse than release, 90% of resamples) |
| advanced constructor elections to repair or reclaim | 0.33 | - | - | n/a |
| buildings killed unanswered | 0.12 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.14 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.04 | - | ok |
| army idle in our base while their army is in it | 0.42 | 0.36 | - | ok |
| minutes without a land lab | 0.20 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 10.25 | 14.55 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 83.80 | 120.64 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.05 | -5.95 | - | FAIL (worse than release, 99% of resamples) |
| army when the advanced lab starts (neg) | -2100.00 | -2877.50 | - | worse, within noise (90% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -10.00 | -9.66 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 7.35 | 1.30 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.12 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 1.30 | 0.20 | 0.00 | worse, within noise (54% of resamples) |
| advanced plants standing before the first gantry | 1.89 | 1.00 | - | FAIL (worse than release, 93% of resamples) |
| defence under half its target while buildings die | 0.42 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.20 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.63 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 11.01 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.66 | - | - | n/a |
| air kills worth less than the plane | 0.81 | - | - | n/a |
| strike wing size at first contact (neg) | -2.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.00 | - | 0.00 | n/a |
| ground given up share | 0.25 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.89 | -1.83 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.25 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.66 | 0.63 | - | ok |
| army share (neg) | 0.47 | 0.36 | - | ok |
| share of the game stalled on energy | 0.34 | 0.25 | - | worse, within noise (74% of resamples) |
| share of the first 4 minutes stalled on energy | 0.23 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.28 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -5.05 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | 0.01 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.03 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.45 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.65 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.49 | 0.51 | - | ok |
| enemy buildings on our half, min 5-20 | 0.30 | 1.11 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.61 | -3.50 | - | worse, within noise (66% of resamples) |
| largest unit type, share of army metal | 0.34 | 0.35 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 786.75 | 1377.78 | 0.00 | ok, short of aim |
| games won or ahead | 0.55 | 0.50 | - | ok |

Contract: **FAIL (35)** over 20 games (20 of our seats, 20 release seats); 30 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
