# Over half the army never leaves home on Isthmus

BARb hard, +50, 12-30. Ground combat metal made at home in minutes 8-16 that never got three tenths of the way to their
starts: Isthmus 8v8 54% (6 games), Comet 4v4 12% (8 games), BARb 0% on both. On Isthmus we made 251k of it in that
window to their 105k. Our army metal in the first fifth of the way is about half of the army at minutes 12-18, theirs a
fifth; in the worst game 29.0k of 31.6k at minute 15.

It is not standing there: 70-85% of that metal is under a minute old or moving, about three quarters has never been
forward and has no enemy within 900. By type, never forward on Isthmus: mobile anti-air 84% (41.6k), Sumo 76%, Termite
79%, Crasher 69%, Halberd-class 38%.

Cause (`apex: wait-post`): a pool with no target goes to its seat's post on the line only if its own power beats all the
fire that reaches the post, else to the base. Refused 64% of the time on Isthmus (median pool 17.7 against 91.6), 28% on
Comet. Anti-air and support follow the pools, so they stay too. The choice had two places, the post or home, and nothing
between. Under test: the first ground back from the post that the pool can stand in.

Also at home and not covered by that: constructor escorts (20% of army metal at home on Isthmus).

Check: `contract.py`, "army units that never leave home".

## Two changes, 12-30

1. The waiting point is the first ground back from the post that the pool can stand in: refused 64% -> 6%, but never
   forward only 54% -> 47% (2 games). Not the main cause.
2. `behaviour.json` gave Sumo, Mortar, Crasher, Samson and the Cortex anti-air hovercraft the `support` attribute, which
   stock does not. Support units wait at the base until a squad opens within 1,000. Removed: never forward 47% -> 11%
   on Isthmus (2 games), army at minute 20 60k v 68k against 53k v 99k (4 games before both). Comet 40k v 20k.

Left: escorts 24% of army metal at home, anti-air 22%, raid 18%; Sumo itself still 33% never forward on Isthmus.
Armada's Recluse (`armsptk`) has `support` as its only role where stock has raider and siege; not touched, not measured.
