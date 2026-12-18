<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Isthmus Armada: the commander's sites not priced as pulled", "games": 6, "W": 0, "L": 1, "w": 1, "l": 4, "inc20": 0.45, "verdict": "First land lab now started at 0.6-0.9 min in 6 of 6 (iv: one game never built one). Income ratio at 20 better (0.83, 0.28, 0.37, 0.22, 0.95 vs iv 0.09-0.69) but still 0 of 6 ahead and one dead at 12.7. Kept: removes a cost he never pays"} -->
# Isthmus Armada: the commander's sites not priced as pulled

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** PnSitePulled priced a site in enemy reach at zero for the commander, though neither the builder guard nor the hot-site let-go ever moves him
- **Result:** 6 games: won 0, lost 1, timeouts ahead 1, behind 4; income at 20 min x0.45 ours/theirs
- **Verdict:** First land lab now started at 0.6-0.9 min in 6 of 6 (iv: one game never built one). Income ratio at 20 better (0.83, 0.28, 0.37, 0.22, 0.95 vs iv 0.09-0.69) but still 0 of 6 ahead and one dead at 12.7. Kept: removes a cost he never pays
- **Game build tested:** test-32279-1d0dc3b (6 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `9ddeadd3ed+d3fa8ef3977d` (6 games); BARb-stable-hard = `?` (6 games)
- **Maps:** Supreme Isthmus v2.1
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Supreme Isthmus v2.1 --minutes 25 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 25.0 | x0.91 | 9ddeadd3ed+d3fa8ef3977d, ? | `matches/20261218-182919-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 12.65 | - | 9ddeadd3ed+d3fa8ef3977d, ? | `matches/20261218-183157-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 25.0 | x0.30 | 9ddeadd3ed+d3fa8ef3977d, ? | `matches/20261218-183315-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 25.0 | x0.29 | 9ddeadd3ed+d3fa8ef3977d, ? | `matches/20261218-183552-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 25.0 | x0.22 | 9ddeadd3ed+d3fa8ef3977d, ? | `matches/20261218-183820-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 5 | Supreme Isthmus v2.1 | Armada | None | 0 | w | 25.0 | x1.01 | 9ddeadd3ed+d3fa8ef3977d, ? | `matches/20261218-184043-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.41 | 13.72 | - | ok |
| t2->4th moho (min) | 7.30 | 13.72 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -49.38 | -49.01 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 2.20 | - | - | n/a |
| no t2 by minute 20 | 0.20 | 0.00 | - | worse, within noise (72% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.17 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.17 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| commander about-turns, minutes 0-10 | 4.00 | 5.67 | - | ok |
| mex lost to ticks by 10 min | 2.17 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.65 | 0.14 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.76 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.17 | 0.04 | - | FAIL (worse than release, 95% of resamples) |
| mean metal banked, minutes 2 to 15 | 934.98 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground guns at home by minute 5 | 0.83 | 0.50 | - | ok |
| metal in ground guns at home by minute 5 | 70.83 | 42.50 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.33 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -45.00 | -1398.33 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 2.50 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 0.00 | 441.67 | - | ok |
| extractors short of the opponent at minute 5 | 1.00 | 0.50 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.33 | 0.00 | - | worse, within noise (68% of resamples) |
| walkers called back before reaching their site by minute 15 | 22.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.46 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -6.75 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -7.50 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 10.00 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| nano turrets started beside two open nano frames | 5.83 | 0.00 | - | FAIL (worse than release, 91% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 2.06 | 0.00 | - | FAIL (worse than release, 92% of resamples) |
| basic plants framed by minute 6 | 2.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.84 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.24 | - | - | n/a |
| fusions short of the opponent at minute 20 | 2.80 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 77.33 | - | - | n/a |
| economy metal with no gun reaching it | 0.43 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.51 | 0.42 | - | ok |
| raider repeat kills /10min | 9.65 | 1.32 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -2.08 | -11.60 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.88 | - | - | n/a |
| lost per killed | 2.36 | 0.56 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.12 | -0.07 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.33 | 0.31 | - | ok |
| army joins fights late | 0.17 | 0.33 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 33.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.80 | - | - | n/a |
| building metal killed beside an idle escort | 0.11 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.25 | 0.00 | 0.00 | FAIL (worse than release, 92% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.00 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 0.90 | 0.37 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.21 | 0.04 | 0.00 | FAIL (worse than release, 99% of resamples) |
| half-built frames left with nobody building | 0.50 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.19 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.33 | 0.00 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.06 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.77 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.70 | 2.91 | - | worse, within noise (74% of resamples) |
| advanced constructor elections to repair or reclaim | - | - | - | n/a |
| buildings killed unanswered | 0.14 | 0.20 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.49 | 0.00 | ok, short of aim |
| army off the line | 0.24 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| minutes without a land lab | 1.39 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 4.83 | 10.83 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 130.80 | 124.37 | - | worse, within noise (74% of resamples) |
| basic extractors standing at minute 4 (neg) | -4.83 | -5.33 | - | ok |
| army when the advanced lab starts (neg) | -2782.50 | -3290.00 | - | worse, within noise (57% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -10.32 | -9.04 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 9.67 | 1.83 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.09 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 2.00 | 1.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.50 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.41 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.71 | - | 0.00 | n/a |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 5.66 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.90 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 1.00 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.17 | - | 0.00 | n/a |
| ground given up share | 0.44 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.51 | -2.31 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 91% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.78 | 0.67 | - | ok |
| army share (neg) | 0.44 | 0.41 | - | ok |
| share of the game stalled on energy | 0.20 | 0.12 | - | worse, within noise (70% of resamples) |
| share of the first 4 minutes stalled on energy | 0.07 | 0.03 | - | ok |
| share of the game stalled on metal | 0.11 | 0.01 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -4.59 | -5.70 | - | worse, within noise (88% of resamples) |
| water-only weapons share against a fleet (neg) | 0.04 | 0.00 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.46 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.11 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.07 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.53 | 0.47 | - | ok |
| enemy buildings on our half, min 5-20 | 2.06 | 1.23 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -1.39 | -3.26 | - | worse, within noise (86% of resamples) |
| largest unit type, share of army metal | 0.28 | 0.30 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1679.17 | 818.75 | 0.00 | worse, within noise (52% of resamples) |
| games won or ahead | 0.17 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (31)** over 6 games (6 of our seats, 6 release seats); 25 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
