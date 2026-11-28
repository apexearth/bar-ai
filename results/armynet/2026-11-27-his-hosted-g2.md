# His hosted games 11-27 afternoon: G2 on one Apex seat, against its allied rules seats

Plan: the Fable session 11-27, after his session (13:40 to about 17:00). Read his hosted games with the objectives
tables and the order-source log, the team game apart from the duels.
- **There were five games, all team games, no duels:** Comet Catcher 4v4 (10.9 min), Riverdale 2v2 (33.0), Gasbag
  Grabens 3v3 (21.3), EmainMacha 6v8 (39.6), Factions and Factious 6v9 (34.2). A sixth start (Factions, 40 s) was
  aborted. In each, his side (ally 0, humans) faced an all-Apex side (v0.5.21, ally 1), every Apex seat with the army
  model option on.
- **The model commanded one seat a game.** play_online.py serves one bot. The bridge's minute lines (`apex: armynet
  t= ... applied=`) show which seat took orders: Comet t7 (288 orders applied), Riverdale t3 (1,936), Gasbag t5 (400),
  EmainMacha t13 (1,329), Factions t14 (1,772). Every other Apex seat shows applied=0: the rules army on the same
  team, a same-game control.
- **The order-source log did not run.** It is on only in test games (serve.py turns it on when the bridge path is under
  `matches/`), and his path is the install folder. That is by design (his online path untouched), so there is no
  order-source table for these games.
- Results: his side won four (Riverdale, Gasbag, EmainMacha, Factions); the Apex side won Comet Catcher at 10.9 min.
- Read: replays recorded (`tools/replay_orders.py`, G:/bar-ai-archive/replay-orders), each seat alone with
  `objectives_army.py --seat` (new: only that team's armed units are read and counted as ours in the odds, beside
  its allies' buildings and sight). The same definition applies to every seat, so seats compare. Tables:
  `tools/armynet/seat_table.py`, the raw per-seat outputs in `runtime/armynet/his-1127-seats/`, and the bot logs kept
  in `runtime/mpgames/his-1127-logs/` (the next game overwrites them in the install).

## The model seat against its allied rules seats (mean of the allied seats in brackets)

| game | their half (metal) | outgunned in contact | lost while outgunned | our metal there at first contact | lost fights | out-ranged deaths: share of army lost | building metal killed per 1k metal-min at a cluster | lost per killed there |
|---|---|---|---|---|---|---|---|---|
| Comet Catcher (t7) | .258 (.366) | .618 (.297) | 1.000 (.495) | .651 (.759) | .167 (.416) | .283 (.043) | - | - |
| Riverdale (t3) | .013 (.149) | .443 (.227) | .680 (.436) | .622 (.792) | .538 (.360) | .383 (.092) | - (6,200) | - |
| Gasbag (t5) | .025 (.023) | .710 (.540) | .927 (.658) | .444 (.612) | .385 (.530) | .191 (.244) | - (234) | - |
| EmainMacha (t13) | .011 (.027) | .565 (.197) | .855 (.517) | .440 (.693) | .312 (.286) | .092 (.131) | 2,530 (1,124) | 2.21 (1.64) |
| Factions (t14) | .012 (.051) | .252 (.311) | .537 (.708) | .504 (.515) | .227 (.274) | .118 (.159) | 789 (2,184) | 2.08 (0.81) |
| **mean of the five** | **.064 (.123)** | **.518 (.314)** | **.800 (.563)** | **.532 (.674)** | .326 (.373) | .213 (.134) | | |

Humans on his side, for scale (26 seats): outgunned in contact median .07 (0 to .50), their half median .25 (0 to .88).

## Read

1. **His outgunned read holds in team games, and it is the model's seat, not the side's.** On the same team, against
   the same enemies, the model seat entered contact outgunned in .52 of its contact time vs .31 for its rules
   allies. More of its losses came while outgunned (.80 vs .56). It was worse in four of the five games, all but
   Factions.
2. **It arrives in pieces there too.** At first contact .53 of its fighting metal is there vs .67 for the allies,
   lower in all five games. This matches the fights-in-pieces finding from the duels.
3. **It stays home more** (.06 of its metal in their half vs .12). In the two long games where it reached clusters,
   trades went either way (EmainMacha kills more and loses more; Factions kills about a third as much and loses about two
   and a half times as much per kill).
4. Caveats: one seat a game, five games, three of them short or lopsided for his side. The seat reading counts only
   the seat's own units as ours, so a seat fighting beside allies reads more outgunned than it is. That applies to
   every seat alike, but it is not the side's true odds.
5. This is the problem U1 (in-contact learning, `--unit-contact`) is aimed at, and the late-arrival arm proposal.
   Neither has played online yet.

## Follow-up 1: what the model seat sees of its allies (code as of 11-27)

**Allies are in the input, but only in the map planes and two token columns. The model gets no ally tokens, and it
can order only its own units.**
- The state the bridge writes includes allied units in full, and the static file gives every team its allyteam.
  In Factions, t14's `armynet_state.txt` carries team 11's units, and the static file lists `T 9..14 ally 1`.
  serve.py builds `Game.live(...)` from those, so serve and training share one input builder, `data.Game.example`.
- Map planes in `data.Game.example` (`friend` = same allyteam, `mine` = this team):
  5 allied mobile metal, 6 allied buildings, 13 the ground reach of every friendly armed unit or building (allies
  included), 14 friendly sight, 15 friendly radar, 28 friendly anti-air reach, 30 how soon friendly armed mobile metal
  can reach each cell (allies included). Enemy memory (8, 10, 11, 12, 29) is the allyteam's shared sight.
- Tokens are own units only (`ti = mine & FOCUS & built`). The per-unit fight column
  (`_fight_features`, token 40) is log(enemy armed metal in sight within 800) minus log(**our side's** armed metal
  within 800, **allies included**). Token 41, our side's losses within 800 over 10 s, counts allies too.
- So **the own-vs-enemy comparison the model is given counts allied army nearby.** serve's own rules make no odds
  comparison (`--force-threat`, `--cluster-fight` and `--force-idle` look only at enemies near our units).

## Follow-up 2: is it outgunned alone, or beside allies it does not count? (`objectives_army.py --seat`, split)

At each contact sample: allied armed metal within 1,000 of the unit, and the odds again with it counted. The table
gives the seat's contact time spent outgunned, first counting only its own units, then counting allies too.

| game | model: contact time with allies within 1,000 | model outgunned, seat only | model outgunned, allies counted | allied rules seats outgunned, allies counted (mean) | first contacts with allies within 1,000: model / allied seats |
|---|---|---|---|---|---|
| Comet Catcher | .915 | .618 | .308 | .194 | .875 / .626 |
| Riverdale | .135 | .444 | .440 | .218 | .467 / .097 |
| Gasbag | .858 | .710 | .466 | .356 | .692 / .567 |
| EmainMacha | .840 | .566 | .396 | .070 | .857 / .801 |
| Factions | .933 | .252 | .128 | .139 | .826 / .834 |
| **mean** | | **.518** | **.348** | **.195** | **.743 / .585** |

1. **It mostly walks in beside allies** (84-93% of its contact time in the four bigger games), and counting them
   takes a third off its outgunned time (.52 to .35).
2. **Counted the same way, it is still outgunned more than its rules allies** (.35 vs .20, worse in 4 of 5, all but
   Factions). In EmainMacha it is .40 against .07, beside the same allies.
3. It reaches first contact beside allies more often than they do (.74 vs .59). It goes where the fighting is and
   is outweighed there, not alone in the open.
4. **For roadmap 7:** an allies input exists already (planes 5, 6, 13, 30; token 40 counts allies). The gap is
   in how the model acts on it in team games, which points at team-game data and not a new input. Caveat: five
   games, one seat each.

<!-- meta {"topic": "armynet", "date": "2026-11-27", "title": "His hosted games 11-27 afternoon: G2 on one Apex seat, against its allied rules seats", "games": 5, "W": 1, "L": 4, "w": 0, "l": 0, "verdict": "Five team games (no duels), the model on one Apex seat each (bridge applied= count), its allies the rules army. Model seat vs allies: outgunned in contact .52 vs .31 (worse in 4 of 5), lost while outgunned .80 vs .56, at first contact .53 vs .67 (lower in all 5), their half .06 vs .12. Order-source log off on his path by design."} -->
