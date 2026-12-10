<!-- meta {"date": "2026-12-08", "topic": "armynet", "title": "Chat commands switch the zone model per seat mid-game, 2v2 test", "games": 1, "W": 0, "L": 0, "w": 1, "l": 0, "inc20": 2.85, "verdict": "Switches work per seat and all seats; zone orders released at once; replies correct."} -->
# Chat commands switch the zone model per seat mid-game, 2v2 test

- **Date:** 2026-12-08
- **Topic:** armynet
- **Game build tested:** test-32018-ad135b9 (BAR.sdd synced 11-21) | **his lobby's build:** test-32189-2da8472 (his newest demo, 12-09)
- **Purpose:** L90: !apex help/status/model zone/model 4m [team], injected at set frames through the same code path; zone orders stop and resume per seat
- **Result:** 1 games: won 0, lost 0, timeouts ahead 1, behind 0; income at 20 min x2.85 ours/theirs
- **Verdict:** Switches work per seat and all seats; zone orders released at once; replies correct.
- **Ours:** Apexcand-lane-cand-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexcand-lane-cand-standard = `ea68e61340+a478b89fdd21` (1 games); BARb-stable-hard = `?` (1 games)
- **Maps:** Flats and Forests v2.2
- **Sides:** Armada; **bonus:** [50, 50]; **time cap:** 14 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexcand:lane-cand:standard --b BARb:stable:hard --map Flats and Forests v2.2 --per-side 2 --minutes 14 --seed 3 --sides Armada,Armada --handicap 50,50 --out matches/chat-test`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Flats and Forests v2.2 | Armada | 3 | 0 | w | 14.0 | x2.85 | ?, ea68e61340+a478b89fdd21 | `matches/chat-test` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.71 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| t2->4th moho (min) | 2.89 | 0.11 | 3.00 | FAIL (worse than release, 100% of resamples) |
| lab-job leaves/job | 0.35 | - | 0.00 | n/a |
| adv plant frame x | 1.31 | - | 1.50 | n/a |
| near-done /10k built | 0.21 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 18.75 | - | 0.00 | n/a |
| oldest plant order min | 1.10 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 3.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 3.50 | 1.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| raider repeat kills /10min | 3.63 | 1.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -2.62 | -7.08 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.43 | - | - | n/a |
| lost per killed | 2.87 | 0.79 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | - | -0.32 | - | n/a |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.00 | 0.00 | 0.00 | ok, short of aim |
| army lost outgunned | 0.76 | 0.35 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.55 | 0.19 | - | FAIL (worse than release, 100% of resamples) |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.61 | - | - | n/a |
| buildings killed unanswered | 0.26 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| costly building metal lost with the army away | 0.12 | 0.08 | 0.00 | ok, short of aim |
| army off the line | 0.07 | 0.23 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -5037.50 | -4872.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.44 | -10.98 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.12 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 1.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 9.78 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| ground given up share | 0.13 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.49 | -1.04 | - | ok |
| army share (neg) | 0.54 | 0.58 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on energy | 0.01 | 0.08 | - | ok |
| share of the game stalled on metal | 0.00 | 0.06 | - | ok |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 12.03 | - | - | n/a |
| same costly building started again unpaid /10min | 0.00 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -0.83 | -2.50 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.28 | 0.38 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1422.02 | 1152.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| games won or ahead | 1.00 | 0.50 | - | ok |

Contract: **FAIL (15)** over 1 games (2 of our seats, 2 release seats); 8 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## What was played

Apexcand:lane-cand with DLL 0b1890e2 (chat commands, plus a test-only hook `BARAI_ARMYNET_CHATTEST` that runs a
command line at a frame through the command half; the player gate is the half it skips) and helper zone8 7d75369e.
Commands: help at 0:10, `model 4m` at 5:00, status, `model zone 0` at 7:30, status, `model zone` at 10:00, status.

## Zone waves sent by each seat's helper, per window

| seat | 0-5 min | 5-7.5 | 7.5-10 | 10-14 |
|---|---|---|---|---|
| t0 | 36 | 0 | 33 | 115 |
| t1 | 39 | 0 | 0 | 117 |

At 5:00 the helpers released 5 and 2 standing zone orders at once. Every switch is logged on each seat
(`chat-switch ... game marked`); the status replies matched; only the lowest seat replied.

Replies: the engine shows an AI's plain text to no one (only '/' actions pass `AICallback::SendTextMsg`), so the DLL
now sends `/say Apex: ...` (DLL 34f5381f). In the netmatch with the same injected commands (Flats 4v4, seed 12) the
replies reached the spectator client as chat from the host player, and the two processes stayed in sync.
