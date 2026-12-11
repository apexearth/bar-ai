<!-- meta {"date": "2026-12-09", "topic": "github-issues", "title": "v0.5.26 pre-#7/#9 build vs v0.5.23, Supreme Isthmus 4v4: fix measurements and the #9 control", "games": 6, "W": 0, "L": 0, "w": 3, "l": 3, "inc20": 0.89, "verdict": "No crashes or script errors. All six hit the time limit: the candidate ahead on metal and kills in 4, v0.5.23 in 1, no clear leader in 1. #3: commander retreats from 4,000+ away reading arrival 0 s: 0 against 86 (first three games); total retreats 77 against 220. #4: first shipyard order 4.4, 22.3 and 37.6 min against 4.0 and 10.2; not fixed, set aside (water maps later, his call). #5: one volley, at a seen army worth 19,800. #6: no enemy missile seen, not exercised. #10: no heavy bomber priced under its cost (v0.5.23 corcrwh median 932 against 5,100); none flown either side. LRPC ledger median 12, max 56 entries; median 2 written off per look."} -->
# v0.5.26 pre-#7/#9 build vs v0.5.23, Supreme Isthmus 4v4: fix measurements and the #9 control

- **Date:** 2026-12-09
- **Topic:** github-issues
- **Purpose:** The build with fixes #3 #4 #5 #6 #8 #10 and the LRPC fix plus review fixes (a82c0373), before #7 and #9: against v0.5.23, 45 min, speed 4, armynet=barb both, both orders, seeds 1-3, build 32189. Not a release gate (the release carries #7 and #9); kept as the control for the #9 batch and as the fixes' measurement.
- **Result:** 6 games: won 0, lost 0, timeouts ahead 3, behind 3; income at 20 min x0.89 ours/theirs
- **Verdict:** No crashes or script errors. All six hit the time limit: by income at the end the candidate is ahead in 3 and behind in 3 (behind in all three where it played Cortex), income at 20 min x0.89; by metal produced and kills together (review.py) ahead in 4, behind in 1, unclear in 1. Contract FAIL (4): T2 constructors given early, lone T2 constructor minutes, log peak constructors per income, nuke volleys that killed nothing (3 of our 3-4 volleys were one missile into one anti, two at a base guess; v0.5.23 fired none). #3: commander retreats from 4,000+ away reading arrival 0 s: 0 against 86 (first three games); total retreats 77 against 220. #4: first shipyard order 4.4, 22.3 and 37.6 min against 4.0 and 10.2; not fixed, set aside (water maps later, his call). #5: one volley, at a seen army worth 19,800. #6: no enemy missile seen, not exercised. #10: no heavy bomber priced under its cost (v0.5.23 corcrwh median 932 against 5,100); none flown either side. LRPC ledger median 12, max 56 entries; median 2 written off per look.
- **Game build tested:** test-32189-2da8472 (6 games) | **his lobby's build:** test-32189-2da8472
- **Ours:** Apexhist-lane-hist
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (6 games); Apexhist-lane-hist = `0dd69b613e+4fb099b8b834` (6 games)
- **Maps:** Supreme Isthmus v2.1
- **Sides:** Armada/Cortex; **bonus:** 0; **time cap:** 45 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist --b Apex:v0.5.23 --map Supreme Isthmus v2.1 --per-side 4 --minutes 45 --speed 4 --seed 1 --sides Armada,Cortex --ai-option armynet=barb --ai-option-b armynet=barb --out matches/g526-ab-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada/Cortex | 1 | 0 | l | 45.0 | x1.08 | 0dd69b613e+4fb099b8b834, d3bfae73d3+48ed861f3b3c | `matches/g526-ab-s1` |
| 1 | Supreme Isthmus v2.1 | Armada/Cortex | 1 | 1 | w | 45.0 | x0.87 | 0dd69b613e+4fb099b8b834, d3bfae73d3+48ed861f3b3c | `matches/g526-ba-s1` |
| 2 | Supreme Isthmus v2.1 | Armada/Cortex | 2 | 0 | w | 45.0 | x0.81 | 0dd69b613e+4fb099b8b834, d3bfae73d3+48ed861f3b3c | `matches/g526-ab-s2` |
| 3 | Supreme Isthmus v2.1 | Armada/Cortex | 2 | 1 | l | 45.0 | x0.86 | 0dd69b613e+4fb099b8b834, d3bfae73d3+48ed861f3b3c | `matches/g526-ba-s2` |
| 4 | Supreme Isthmus v2.1 | Armada/Cortex | 3 | 0 | w | 45.0 | x1.66 | 0dd69b613e+4fb099b8b834, d3bfae73d3+48ed861f3b3c | `matches/g526-ab-s3` |
| 5 | Supreme Isthmus v2.1 | Armada/Cortex | 3 | 1 | l | 45.0 | x0.46 | 0dd69b613e+4fb099b8b834, d3bfae73d3+48ed861f3b3c | `matches/g526-ba-s3` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.14 | 3.64 | - | ok |
| t2->4th moho (min) | 9.12 | 9.81 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.41 | 0.42 | 0.00 | ok, short of aim |
| adv plant frame x | 1.23 | 1.27 | 1.50 | ok |
| near-done /10k built | 0.10 | 0.18 | 0.00 | ok, short of aim |
| t2 cons given early | 1.42 | 0.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| supers before 4 moho | 1.54 | 0.96 | 0.00 | worse, within noise (54% of resamples) |
| lone t2 con minutes | 1.83 | 0.33 | 0.00 | FAIL (worse than release, 93% of resamples) |
| base lost /covered min | 64.36 | 68.44 | 0.00 | ok, short of aim |
| oldest plant order min | 4.96 | 4.89 | - | ok |
| no t2 by minute 20 | 0.08 | 0.08 | - | ok |
| frozen minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 1.71 | 1.06 | - | worse, within noise (64% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.00 | 0.04 | 0.00 | ok |
| raider repeat kills /10min | 3.30 | 2.34 | 0.00 | worse, within noise (60% of resamples) |
| their mex killed /10min (neg) | -3.87 | -3.00 | - | ok |
| their army / ours, 8-12 min | 0.51 | 0.76 | - | ok |
| lost per killed | 2.09 | 1.68 | - | worse, within noise (57% of resamples) |
| reclaimed / killed (neg) | -0.20 | -0.15 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.58 | 0.57 | - | ok |
| army joins fights late | 0.23 | 0.21 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 10.18 | 8.66 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.65 | 6.93 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.04 | 0.00 | ok |
| buildings killed with the commander away | 0.73 | 0.79 | - | ok |
| buildings killed unanswered | 0.25 | 0.30 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.30 | 0.32 | 0.00 | ok, short of aim |
| army off the line | 0.07 | 0.07 | - | ok |
| minutes without a land lab | 0.30 | 0.00 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1555.00 | -515.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -13.06 | -6.54 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.13 | 0.13 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.69 | 0.17 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.38 | 0.40 | 0.00 | ok, short of aim |
| runs turned back | 0.04 | 0.08 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.04 | 0.08 | 0.00 | ok, short of aim |
| army stuck /10min/1k army | 2.32 | 2.21 | 0.00 | ok, short of aim |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 1.18 | 2.36 | 0.00 | ok, short of aim |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 5.00 | 0.00 | ok |
| nuke volleys that killed nothing | 0.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| heavy bombers zeroed before a run | 0.00 | 0.92 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.80 | 0.79 | - | ok |
| air kills worth less than the plane | 0.53 | 0.61 | - | ok |
| strike wing size at first contact (neg) | -3.75 | -3.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.44 | 0.45 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.40 | 0.43 | 0.00 | ok, short of aim |
| ground given up share | 0.27 | 0.21 | 0.00 | worse, within noise (61% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.69 | -1.17 | - | FAIL (worse than release, 98% of resamples) |
| army share (neg) | 0.37 | 0.40 | - | ok |
| share of the game stalled on energy | 0.60 | 0.60 | - | ok |
| share of the game stalled on metal | 0.48 | 0.48 | - | ok |
| -log income at 20 | -3.86 | -3.90 | - | ok |
| water-only weapons share against a fleet (neg) | 0.02 | 0.00 | - | ok |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 10.57 | 12.64 | - | ok |
| heaviest units standing idle, longest min | 0.37 | 0.95 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | 0.25 | 0.83 | - | ok |
| air plant before min 8, no enemy air seen | 0.12 | 0.38 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 2.96 | 3.12 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | -1.12 | -0.70 | - | ok |
| large sites open, seconds of income | 67.75 | 85.44 | - | ok |
| same costly building started again unpaid /10min | 1.91 | 2.09 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | 0.49 | 0.49 | - | ok |
| their basic towers killed /10min (neg) | -2.33 | -2.51 | - | ok |
| largest unit type, share of army metal | 0.24 | 0.27 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 657.95 | 597.27 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (4)** over 6 games (24 of our seats, 24 release seats); 29 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
