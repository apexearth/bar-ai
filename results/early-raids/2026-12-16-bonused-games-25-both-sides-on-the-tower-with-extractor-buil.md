<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Bonused games, +25 both sides, on the tower-with-extractor build", "games": 10, "W": 0, "L": 0, "w": 1, "l": 9, "inc20": 0.49, "verdict": "Level until minute 14, far behind by 20: BARb upgrades its extractors and we do not (advanced extractors standing at minute 20: BARb 6-9, ours ~0). See the page's table; minutes 10-20 we lose more extractors with fewer towers near (34% vs BARb's 60-64%)."} -->
# Bonused games, +25 both sides, on the tower-with-extractor build

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** His question: do we do better against BARb hard with a resource bonus? Same code as the twe batch (towers bought with their extractor), both sides at +25%, Red Comet, Armada mirror, 20 minutes, 10 games.
- **Result:** 10 games: won 0, lost 0, timeouts ahead 1, behind 9; income at 20 min x0.49 ours/theirs
- **Verdict:** Level until minute 14, far behind by 20: BARb upgrades its extractors and we do not (advanced extractors standing at minute 20: BARb 6-9, ours ~0). See the page's table; minutes 10-20 we lose more extractors with fewer towers near (34% vs BARb's 60-64%).
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `ec4a34cf6b+4b2c4b01565f` (10 games); BARb-stable-hard = `?` (10 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 25; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 20 --handicap 25 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.45 | ?, ec4a34cf6b+4b2c4b01565f | `matches/20261216-200957-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.25 | ?, ec4a34cf6b+4b2c4b01565f | `matches/20261216-201224-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.57 | ?, ec4a34cf6b+4b2c4b01565f | `matches/20261216-201446-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.34 | ?, ec4a34cf6b+4b2c4b01565f | `matches/20261216-201653-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.40 | ?, ec4a34cf6b+4b2c4b01565f | `matches/20261216-201921-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.64 | ?, ec4a34cf6b+4b2c4b01565f | `matches/20261216-202151-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.32 | ?, ec4a34cf6b+4b2c4b01565f | `matches/20261216-202410-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.27 | ?, ec4a34cf6b+4b2c4b01565f | `matches/20261216-202637-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.63 | ?, ec4a34cf6b+4b2c4b01565f | `matches/20261216-202846-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.53 | ?, ec4a34cf6b+4b2c4b01565f | `matches/20261216-203105-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.45 | 5.21 | - | ok |
| t2->4th moho (min) | 5.95 | 5.21 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -38.36 | -44.53 | - | worse, within noise (86% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.22 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 2.43 | - | - | n/a |
| no t2 by minute 20 | 0.10 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.20 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.90 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.13 | 0.06 | - | ok |
| outlying extractors with no turret | 0.25 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 247.99 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 4.30 | 3.10 | - | worse, within noise (57% of resamples) |
| metal in ground guns at home by minute 5 | 401.50 | 263.50 | - | worse, within noise (88% of resamples) |
| radars and ground guns standing by minute 2 | 1.80 | 0.60 | 0.00 | FAIL (worse than release, 97% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -101.00 | -643.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.20 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.50 | 0.00 | - | worse, within noise (86% of resamples) |
| walkers called back before reaching their site by minute 15 | 67.10 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.10 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.95 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.50 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.90 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 2.45 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.30 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.39 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.44 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.90 | 0.00 | 0.00 | FAIL (worse than release, 94% of resamples) |
| seconds a fusion takes to build | 208.00 | - | - | n/a |
| economy metal with no gun reaching it | 0.11 | 0.04 | - | ok |
| gun metal guarding less than its cost | 0.46 | 0.46 | - | ok |
| raider repeat kills /10min | 10.65 | 5.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.55 | -14.39 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.73 | - | - | n/a |
| lost per killed | 1.96 | 0.89 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.48 | -0.10 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.31 | 0.32 | - | ok |
| army joins fights late | 0.25 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 89.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.13 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.86 | - | - | n/a |
| building metal killed beside an idle escort | 0.31 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.00 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.30 | 0.06 | 0.00 | worse, within noise (57% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.62 | 0.32 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.11 | 2.19 | - | FAIL (worse than release, 98% of resamples) |
| advanced constructor elections to repair or reclaim | 0.89 | - | - | n/a |
| buildings killed unanswered | 0.03 | 0.09 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.01 | 0.09 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.03 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 14.50 | 13.20 | - | worse, within noise (47% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 100.73 | 114.99 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.10 | -6.30 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -3720.00 | -3422.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.41 | -11.00 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 4.60 | 1.40 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.06 | 0.02 | 0.00 | worse, within noise (72% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.11 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.24 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.00 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 9.94 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.62 | - | - | n/a |
| air kills worth less than the plane | 0.77 | - | - | n/a |
| strike wing size at first contact (neg) | -2.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.06 | - | 0.00 | n/a |
| ground given up share | 0.16 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.06 | -1.57 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.10 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.79 | 0.60 | - | ok |
| army share (neg) | 0.59 | 0.34 | - | ok |
| share of the game stalled on energy | 0.33 | 0.36 | - | ok |
| share of the first 4 minutes stalled on energy | 0.20 | 0.05 | - | FAIL (worse than release, 95% of resamples) |
| share of the game stalled on metal | 0.20 | 0.21 | - | ok |
| -log income at 20 | -3.97 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.34 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.15 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.60 | -8.11 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.22 | 0.27 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1101.25 | 1038.89 | 0.00 | ok, short of aim |
| games won or ahead | 0.40 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (24)** over 10 games (10 of our seats, 10 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
