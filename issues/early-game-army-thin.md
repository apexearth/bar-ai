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
