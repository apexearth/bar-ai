# Advanced extractors come late and few; the economy is flat from minute 6 to 20

Measured on the Mac, 4v4 Comet, Cortex both, +50, planner on, against v0.5.28 (brj29 seed 3, 12-27).

- Team metal income: ours 163 at minute 6, 199 at minute 12, 158 at minute 20. Theirs 138 at 8, 255 at 12, 623 at 24.
- Advanced extractors standing by minute 20: ours 4 (seats 0/1/3/0), theirs 23 (3/8/5/7). Advanced constructors
  started in minutes 12-18: ours 5, theirs 14. Advanced labs stand at similar times (ours 10.3-14.2, theirs 7.6-17.7).
- Metal started is equal to minute 12 (45k against 48k in minutes 6-12), then 55k against 93k in minutes 12-18.
- The planner's own unserved upgrade stream reads 150-240 metal a second from minute 12 to 18.
- One seat, traced: advanced constructor out at 11.6, first upgrade chosen at 12.8 and finished at 15.8 (184 s for
  640 metal, expected queue 189 s). In those three minutes the seat's other hands placed 2 Punishers, 8 advanced
  solars, 9 solars, 15 converters and 3 nano turrets, about 7,500 metal, on 54-70 income with 17-19 frames open.
- In minutes 12-18 we started 3 more advanced labs (7,800) and 52 solars of both kinds (12,200) to their 12
  upgrades (7,700) and 14 advanced constructors (6,600).

Each small start is charged the few seconds its own bill delays the open frames; none is charged for the upgrade
it holds back, so starts never stop. `brain-exp-paym` (brj20) charged that and cut basic solar starts; it was judged
on fusions and the tally, not on upgrades. Next: judge on advanced extractors standing at minutes 16 and 20.

Also seen in the same game: 35 of 83 constructor trips to an extractor spot ended with a teammate's extractor
already on it.

## Correction, same day: one game is not the rule

Mac count over whole batches (advanced extractors finished by minute 16 / by minute 20, advanced constructors by 16,
ours / theirs, against v0.5.28):

| batch | seeds | by 16 | by 20 | constructors |
|---|---|---|---|---|
| brj18 (brain at 6d31a57f) | 1-8 | 54 / 38 | 91 / 102 | 82 / 76 |
| brj18 | 1-4 | 43 / 17 | 73 / 47 | 52 / 38 |
| brj20 (`brain-exp-paym`) | 1-4 | 15 / 25 | 42 / 61 | 33 / 38 |
| brj30 (`brain-exp-gunworth`) | 1-4 | 18 / 20 | 36 / 76 | 37 / 41 |

A game runs from 0 to 27 of ours by minute 20. Over eight seeds brj18 was level with v0.5.28; the traced game was a
poor one. Both later variants read about half brj18 on the same four seeds, so the starts they add or remove may
cost upgrades: any change is now also judged on this count.

## 12-27: extractor trips, and where the mid-game is lost (brj31 = brain + trip log, 4 games vs v0.5.28)

- Baseline brain on seeds 1-4: advanced extractors by minute 20 49 / 44, constructors 30 / 30, ahead at minute 24 in
  1 of 4. One game had 12 upgrades to their 7 at minute 20 and income 91 to 605 at minute 24: the fall after
  minute 16 is ground lost to their army, not upgrades.
- Extractor trips to minute 12 (one game, `pn-mexsend` / `pn-mexleft`): 160 sent; 56 left an extractor of ours, 22
  one of a teammate's, 82 nothing. Of the 82, 71 were taken off on the way (36 inside 10 s, mostly to another
  extractor), about 2,000 hand-seconds over four seats; 383 hot-site releases in the game. Metal, not hands, is
  short in these minutes, so this is not the first thing to fix.
- Minutes 12-18, one game: they started 87 constructors and resurrection bots to our 30, and 93k metal to our 55k,
  while we lost 22-44k every four minutes on their side of the map. Our army dying under their guns is metal they
  reclaim; every Mac batch so far has run the old army, not the learned one.
