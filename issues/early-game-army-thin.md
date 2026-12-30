# The early game is weak: plant time goes to constructors, not army

Reported 12-29 from online play on beta 0c5bb744: the early game nearly always feels weak; more army is wanted
early, and much of the early plant time looks spent on constructors.

Contract row: `constructors, share of plant metal by minute 10`. Three PC games (4v4 Comet, +50, against BARb hard):
ours 0.40, 0.33, 0.29 against their 0.35, 0.31, 0.22.

To read before a change: army metal standing and built at minutes 4, 6, 8, 10 against the enemy's; what the first
lab orders in order; what each early constructor's worth was priced on (claims, plan need) against the fighter
beside it in the same draw.

## Reading, Mac, 16 games a build (4v4 Comet, +50, random factions), ours against BARb hard in the same games

Three builds (p56 / p57 / p58) agree, so one line each:

- Constructor share of plant metal: by minute 6 ours 0.32-0.35, theirs 0.27-0.30; by minute 10 ours 0.32-0.34,
  theirs 0.23.
- Resurrection bots on top: by minute 6 ours 0.09-0.10, theirs 0.04-0.05; by minute 10 ours 0.13-0.14, theirs
  0.05-0.06. Builders of both kinds are 0.45-0.47 of our plant metal by minute 10 against 0.28.
- Army metal built by minutes 4/6/8/10: ours 0.53k/1.2k/2.1k/3.3k, theirs 0.85k/1.7k/3.1k/4.7k (60% of theirs at
  minute 4, 70% at minute 10). Standing: ours 0.53k/1.1k/1.7k/2.5k, theirs 0.9k/1.5k/2.4k/3.4k.
- First eight units of the first lab: ours carry 3-4 constructors, often two up front (CCFFFFCC, CFFFCFFC); theirs
  alternate with a fighter first (FCFCFCFF, CFCFCFFF).
- What the builders buy: extractors ours/theirs 9.0/7.4 at minute 6 and 12.8/9.6 at minute 10 (+30%), for about
  1.4k less army a seat by minute 10.
- The first fight is close to even locally (0.3k against 0.4k within 1,500 of the first death, both sides).

In the lab's draw the constructor is cut and the resurrection bot carries about 1% of the weight (`prodrank` at
minute 2.9: armck cut, armrectr 9,070 against armpw 629,973), so both are ordered by a path ahead of the draw. That
path is where to look first.

## Where the constructors come from, and what the lab is short of (three PC games, then 64 Mac seats)

- Every early constructor is a forced order ahead of the lab's draw: 144 by the constructor floor and 12 as the first
  hand of a kind, 1 through the draw, minutes 0-10 over three games. The split that weighs the army's shortfall
  against the hands' (`prod-split`) never ran before minute 10: it reads the army against its share divided by the
  constructor head's multiplier (5.5-7), about 5% of spend.
- By the seats' own ledger the army took 0.16-0.29 of spend through minute 10 against a 0.33 target; the economy
  0.32-0.58 against 0.27. BARb puts 33% of what it spends into army (4.7k of 14.3k by minute 10), we put 21% (3.3k of
  15.6k).
- The lab works alone. Ours against BARb over 64 seats: first nano turret at minute 6.1 (quartiles 4.9-8.2, 12 seats
  none by minute 10) against 4.3 (3.9-5.1); constructors within 400 of the first lab 2.4 against 3.3. Our metal bank
  climbs 444 -> 1,131 (78% of storage) from minute 2 to 6 with energy 82-94% full; the plan's draw falls to half its
  feed over minutes 4-6. BARb banks as much metal but spends its energy (33-49% full at minutes 2-4).
- What the few hands do meanwhile, one seat, minutes 2-6.5: 8 light towers, a radar, 4 solars, 4 extractors, an
  advanced solar, a converter, an advanced lab; the turret at minute 5.4.
- If builders took BARb's 28% of plant output for our 46%, the same lab time gives 4.4k of army by minute 10 for
  3.3k (BARb 4.7k).

First change under test (branch `exp-nanohands`): a turret beside a lab making owed constructors is priced for the
hand-time it saves, as a hand guarding that lab already is. Not yet run.

## Direction, 12-29 (second report): urgency, and a spend balance that moves

More military, territory taken aggressively, and the army's share rising hard when they take our ground.
What moves the army's share today (`apex: budget armyW=` factors, a lost low-conversion game): stance 0.85-1.0,
loss 1.0-1.05, protect 1.0 at minute 4 and 3.0 from minute 9; the territory factor stays 1.00 all game while our
share of held spots falls 0.24 -> 0.05, because its switch (`apex_army_price`) is off and its formula fades when we
are out-armied. Under test on the Mac: the switch on, 16 Comet games against the nano build.

Also read 12-29 (64 seats, Comet): first labs are not late there (finished at 0.80 min, worst 1.55, BARb 1.05), no
commander chose a job over 1,200 away before its lab; the far walk seen online is a start with no spot near. Towers
beside a spot with no extractor: 1.2 a game by minute 10 against BARb's 0.4; in each traced case a hand on the
extractor frame was pulled to a tower or solar and the frame died.
