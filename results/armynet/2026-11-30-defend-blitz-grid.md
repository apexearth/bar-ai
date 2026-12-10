<!-- meta {"date": "2026-11-30", "topic": "armynet", "title": "The defend grid rule in real games: G2 + --defend-grid against plain G2, Battle Blitz", "games": 16, "W": 7, "L": 7, "w": 0, "l": 0, "verdict": "Level with plain G2: 7-7 with 2 at the cap, 8.0 of 16 against the mirror's 8.0 on the same seats. The row the rule was built for did not move (costly building metal lost with the army away 0.300 vs 0.286). It answered 66% of threat runs, 85% of the sent metal from units at home and not fighting; 11% came from fights we were winning. No tuning (Fable)."} -->
# The defend grid rule in real games (Battle Blitz)

- **Date:** 2026-11-30. Follows `2026-11-30-defend-grid.md` (the scenario judgement that chose the grid rule).
- **Code:** both seats served from the frozen copy `runtime/armynet/online/222b90e9a9` (`serve_guards.py`, the rule
  `defend.py` md5 fbfc3bd2, and its tables `defend-grid.json`, `feint-rate.json`). Candidate: G2
  (`runtime/armynet/enemy1-absent/model-010000.pt`) with G2's flags plus `--defend-grid`. Other seat: plain G2, same
  flags without it. Runner `runtime/armynet/defend_blitz2.sh` (`tools/armynet/blitz_games.sh`), lane blitz2.
- **Games:** Battle Blitz with the lobby's tweaks, Comet Catcher Remake 1.8 1v1, both +50, Armada, speed 4, 40-min
  cap; seeds 21-28, both seatings (sets `grid-vs-g2`, `gridswap-vs-g2`). Folders `matches/mvr-grid-vs-g2-sNN`,
  `matches/mvr-gridswap-vs-g2-sNN`; run logs `runtime/armynet/mvr-<set>.log`.
- **Reader memory:** fix ON (`BARAI_ABSENT=1`).
- **Compared with:** the G2 mirror's same seeds and seats (`blitz-g2-vs-g2`, Mac; `runtime/armynet/mac/paired-16.md`).

## Result: level with plain G2

| seating | grid | the mirror's same seats |
|---|---|---|
| original (candidate t1 on odd seeds) | W2 L5, 1 cap: 2.5 of 8 | 4.5 of 8 |
| swapped | W5 L2, 1 cap: 5.5 of 8 | 3.5 of 8 |
| all 16 | W7 L7, 2 cap: **8.0** | **8.0** |

Cap = 0.5. Both capped games were behind on metal built (123k vs 213k; 153k vs 232k). In a mirror the expected score is
exactly 0.5 a game. The staged gain (`2026-11-30-defend-grid.md`) did not carry into real games, and there was no
regression either.

## Loss turns (the grid seat; `tools/armynet/loss_turn.py`, minute behind for good)

| set | seed | result | army | income | buildings killed |
|---|---|---|---|---|---|
| grid-vs-g2 | 21 | L 21 min | 8 | 10 | 12 |
| grid-vs-g2 | 22 | L 37 min | 36 | 36 | - |
| grid-vs-g2 | 23 | L 17 min | 12 | 10 | 12 |
| grid-vs-g2 | 24 | cap | 16 | 8 | 8 |
| grid-vs-g2 | 25 | W 22 min | - | - | - |
| grid-vs-g2 | 26 | L 31 min | 24 | 2 (never ahead) | 4 |
| grid-vs-g2 | 27 | W 18 min | - | - | - |
| grid-vs-g2 | 28 | L 8 min | 4 | 2 (never ahead) | 4 (never ahead) |
| gridswap-vs-g2 | 21 | W 17 min | - | - | - |
| gridswap-vs-g2 | 22 | L 14 min | 12 | 8 | 8 |
| gridswap-vs-g2 | 23 | cap | 16 | 14 | 36 |
| gridswap-vs-g2 | 24 | L 15 min | 12 | 6 | 12 |
| gridswap-vs-g2 | 25 | W 29 min | - | - | - |
| gridswap-vs-g2 | 26 | W 11 min | - | - | - |
| gridswap-vs-g2 | 27 | W 20 min | - | - | - |
| gridswap-vs-g2 | 28 | W 15 min | - | - | - |

## Contract rows, grid seat against the G2 seat in the same 16 games

Both seats are the same AI build, so `tools/contract.py`'s name split cannot tell them apart. These rows are its
check functions applied per seat, with the seat taken from the run log (`runtime/armynet/defend-blitz-contract.txt`).

| row | grid seat | G2 seat | n grid / G2 |
|---|---|---|---|
| **costly building metal lost, army away** (mean) | **0.300** | **0.286** | 16 / 15 |
| lost per killed (median) | 1.078 | 1.163 | 16 / 16 |
| outarmied (median) | 0.250 | 0.399 | 15 / 16 |
| army lost outgunned (median) | 0.293 | 0.453 | 16 / 16 |
| army off the line (median) | 0.036 | 0.063 | 16 / 16 |
| ground given up (median) | 0.287 | 0.308 | 15 / 15 |
| breach unanswered (mean) | 0.277 | 0.251 | 16 / 15 |

The row the rule exists for did not move. The seats play each other, so the other rows are partly mirror images of
each other.

## What the rule did (`tools/armynet/defend_blitz_read.py`, `runtime/armynet/defend-blitz-read.txt`)

- **Threats:** 106 threat runs over the 16 games (decisions with a threat to a costly building, gaps under 2 s
  joined). 66% got an answer: 84 answers, 167,835 metal sent counting each answer's first decision.
- **What the sent units were doing in the 10 s before.** The serve log has no unit ids, so sent units are found in
  the recording as ours closing on the building by 25% and 300 or more within 20 s, the most-closing first. That
  matched 41k metal:
  - home, not in contact: 85%;
  - in contact and winning their fight (ours over theirs within 800 above 1.2, ground truth): 11%;
  - in contact and losing: 3%;
  - forward, not in contact: 0%.

  Fable's guess to test, that the rule answers too often and gives up fights it was winning, is not supported for
  the second half: most answers came from units at home.
- **Exchange in the 120 s after an answer, grid minus the mirror's same seed, team and window:** -8,795 per answer
  [90% -12,691, -5,378], n 58. Mirror logs were available for seeds 21, 23, 26, 27 and 28; 22, 24 and 25 are on the
  Mac, which is offline. Answers overlap in time, so the interval is optimistic.
  - Two games carry it: s26 (20 answers, about -19.9k each) and s28 (7, about -19.3k). Both were collapsing games,
    and by then the mirror's same window is a different game.
  - Per game, the means run from -19.9k to +8.5k.
  - This is not the rule's effect at the moment of answering.

Per game:

| game | grid seat | result | threats | answered | share | metal sent | sent from: contact-win / contact-lose / forward / home | exchange 120 s after: grid / mirror / diff |
|---|---|---|---|---|---|---|---|---|
| grid-vs-g2 s21 | t1 | L | 5 | 4 | 60% | 3640 | 0 / 0 / 0 / 975 | -4182 / -3165 / -1018 |
| grid-vs-g2 s22 | t0 | L | 10 | 4 | 40% | 12800 | 1000 / 0 / 0 / 0 | -36748 / no mirror log |
| grid-vs-g2 s23 | t1 | L | 3 | 2 | 67% | 1190 | 0 / 0 / 0 / 350 | -2635 / -1660 / -975 |
| grid-vs-g2 s24 | t0 | cap | 11 | 5 | 45% | 7230 | 0 / 0 / 0 / 2105 | -8270 / no mirror log |
| grid-vs-g2 s25 | t1 | W | 1 | 1 | 100% | 460 | 0 / 0 / 0 / 0 | -3100 / no mirror log |
| grid-vs-g2 s26 | t0 | L | 18 | 20 | 67% | 85920 | 2780 / 1000 / 0 / 14345 | -19596 / +280 / -19877 |
| grid-vs-g2 s27 | t1 | W | 8 | 6 | 62% | 7780 | 240 / 0 / 0 / 2070 | +524 / -7967 / +8491 |
| grid-vs-g2 s28 | t0 | L | 5 | 7 | 80% | 9145 | 220 / 0 / 0 / 3085 | -20646 / -1351 / -19296 |
| gridswap-vs-g2 s21 | t0 | W | 4 | 4 | 100% | 5105 | 0 / 380 / 0 / 2045 | -1439 / -700 / -739 |
| gridswap-vs-g2 s22 | t1 | L | 3 | 3 | 100% | 2360 | 0 / 0 / 0 / 0 | -2190 / no mirror log |
| gridswap-vs-g2 s23 | t0 | cap | 15 | 7 | 47% | 5650 | 420 / 0 / 0 / 940 | -2276 / -916 / -1360 |
| gridswap-vs-g2 s24 | t1 | L | 8 | 7 | 88% | 7120 | 0 / 25 / 0 / 860 | -10359 / no mirror log |
| gridswap-vs-g2 s25 | t0 | W | 6 | 6 | 83% | 9985 | 0 / 25 / 0 / 3725 | -1101 / no mirror log |
| gridswap-vs-g2 s26 | t1 | W | 3 | 3 | 100% | 4065 | 0 / 0 / 0 / 1100 | -1003 / -3450 / +2447 |
| gridswap-vs-g2 s27 | t0 | W | 5 | 5 | 100% | 5385 | 0 / 0 / 0 / 3860 | -1073 / +2392 / -3465 |
| gridswap-vs-g2 s28 | t1 | W | 1 | 0 | 0% | 0 | 0 / 0 / 0 / 0 | - |

## Late orders (serve's per-game count: orders written more than 10 frames after the state they answer)

Both seats run late by about the same amount. The long games run the most: 37% of decisions for the G2 seat in
gridswap s23 and 35% in grid-vs-g2 s24, against 22% and 2% for the grid seat in those games. Mean lag is 3-12 frames, max 120-220. Per game, in
`runtime/armynet/mvr-<set>-sNN.log` (grid) and `...-other.log` (G2), on the 'late orders' minute lines.

## Not done

- army_place against the mirror: the mirror's infologs are only partly local (5 of 8 seeds), so it waits for the Mac.
- No tuning of the rule (Fable). Contact and weigh stay behind their flags; weigh showed no gain clear of zero over
  grid (engaged +20 [-134, +178], corners -56 [-185, +60], 240 pairs each).
