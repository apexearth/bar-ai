# Against BARb hard the planner build loses its ground by minute 12, then the game by minute 25-38

4v4 Comet, Cortex both, +50, planner on. brj32 = brain c10f5366, four 50-minute games: all lost (24.9-37.7 min).
His late-game points (gantry units, heavy guns, old generators) cannot be judged until this holds.

The same contract table for v0.5.28 against BARb (six 25-minute games), brj32 cut at 25 minutes | v0.5.28:

| check | brj32 | v0.5.28 | brj33 |
|---|---|---|---|
| their gun-minutes on our ground by 20 | 97.5 | 5.7 | 62.5 |
| enemy buildings on our half, minutes 5-20 | 3.1 | 0.4 | 2.2 |
| their basic towers killed per 10 min | 0.9 | 3.7 | 1.7 |
| lost per killed | 10.4 | 2.2 | 6.4 |
| commander lost, share of seats | 0.56 | 0.08 | 0.25 |
| share of gun metal started in the middle, minutes 10-20 | 0.02 | 0.24 | - |
| started buildings dropped | 0.23 | 0.08 | - |

- One game: BARb built 68 guns in the middle band and 35 on our side of it; we built 6 in the middle, 47 at
  home. After minute 4 the planner started no gun beyond a third of the way out.
- brj33 (merged): a tower post on our side is answered at what its guns stop (`apex_def_trade`), not its metal. A
  post of 290 had drawn 140 of bots and stood to minute 14.
- Still open, one game of brj33 that collapsed: in minutes 4-12 we lost 18.7k to their 7.4k, most of it in our own
  bases to vehicles (43 extractors, 22 solars, two advanced lab frames, 19 resurrection bots). By minute 8 the four
  seats had started 32k: 20% solars, 11% constructors, 10% nano turrets, 8% an advanced lab, 7% resurrection bots,
  6% towers, about 16% army.

## 12-27: constructors and resurrection bots fed to the enemy (his online games)

Contract lines added (4e539ac9). 4 games each against BARb hard, ours (BARb):

| | brj33 | brj36 | v0.5.28 |
|---|---|---|---|
| constructors and resurrection bots lost by 20, share of those made | 0.58 (0.38) | 0.58 (0.21) | 0.47 (0.30) |
| resurrection bots lost by 20, share of those made | 0.77 (0.84) | 0.77 (0.60) | 0.67 (0.95) |
| resurrection bots, share of plant metal by 20 | 0.16 (0.02) | 0.11 (0.04) | 0.14 (0.03) |

- A bot lives 135-167 s and reclaims 113-154 metal for its 130 (two logs, 218 bots); none of the 218 logged a
  repair. brj36 (merged) prices it at that and charges the medic half the bot; a third fewer are made.
- The share that dies did not move: the fault left is where they are sent. The bot's life is read off a
  180-second window of deaths, so a lull reads as 900 s again and the next batch is bought.
- Constructors (two logs): of 21 and 35 lost by minute 20, 12 and 9 were on extractor or tower jobs in the middle
  band or beyond, the rest at home under raids. Not changed yet.

## 12-27 later: trips priced, demand kept (brj39, merged)

8 games each against BARb hard, seeds 1-8, brj39 | brj33 (brain before the resurrection bot changes):

| | brj39 | brj33 |
|---|---|---|
| ahead on income at minute 24 | 3 of 8 | 2 of 8 |
| mean income at minute 24 | 498 | 383 |
| constructors and resurrection bots lost by 20, share of those made | 0.47 | 0.62 |
| resurrection bots lost by 20 / share of plant metal | 0.70 / 0.12 | 0.82 / 0.16 |
| their gun-minutes on our ground by 20 | 16 | 52.5 |
| enemy buildings on our half, minutes 5-20 | 0.89 | 2.54 |
| lost per killed | 3.3 | 5.8 |
| commander lost, share of seats | 0.00 | 0.19 |

- Kept: a wreck trip pays the bot at the odds the fleet's whole-game record gives it; a new bot is worth the share
  of elections the standing fleet finds work in; the medic half pays for the bot.
- Taken back: the bot's work rate at 0.10. With it (8 games) we were ahead in none; reclaimed metal was within
  a few thousand either way, the extractor count was not (22.5-24.5 at minute 8 against 33.8). Cause not found.
- Still short of v0.5.28: their basic towers killed 1.5 per 10 min (3.7), lost per killed 3.3 (2.2).

## 12-27 evening: brain 2aba0a81 against both, and where the losses turn

- 4 x 50 min against BARb hard (seeds 1-4): won 1 (35.9 min), ahead at the limit 1, lost 2 (33.4, 42.4 min).
  The same setting on c10f5366 (brj32) lost 4 of 4 at 25-38 min.
- 4 x 25 min against v0.5.28: ahead on income 2 of 4; the release holds more extractors from minute 12 in all
  four (35-42 against 27-35).
- Both 50-minute losses turned in minutes 8-12 on extractors (27 -> 17 and 23 -> 14 while BARb's rose).
- Three logs (brj33 s4, brj39 s4, s8): 66-76 of our extractors lost a game; from minute 8 about 17 every four
  minutes in our own third to light raiders (BARb 2-8); 44 of each game's losses had no gun of ours within 450.
  After a death the spot stood empty 226-259 s in our own third, 251-637 s in the middle; half never retaken.
  The price of an unguarded extractor assumed about 45 s. Branch `brain-exp-emptyspot` prices the measured wait.
- Late game, still failing: no gantry unit on 0.81 of seats in a 30+ minute game, 5.1 minutes at 200+ income
  with no gantry, commander lost on 0.44 of seats.

## 12-27 night: towers in the middle, three priced tries that did not move the count

The release against BARb hard (REL-s1..s4) beside ours, guns started by minute 20 over four games, middle band /
band in front of our base: v0.5.28 161 / 131; brj39 (brain) 86 / 71. The release loses 1-6 extractors per four
minutes in its own third from minute 8; we lose 11-17. Gun share of metal at minute 12: release 17-22%, ours 5-10%.

| branch | change | middle / forward guns | result (4 games vs BARb) |
|---|---|---|---|
| `brain-exp-emptyspot` (brj41) | a raided spot priced empty for the measured wait | gun metal fell 25.8k -> 20.0k a seat-sum | level, ahead, behind, behind |
| `brain-exp-lineparty` (brj42) | a slot's tower priced against the party reaching our extractors | 57 / 79 | level, level, ahead, behind |
| `brain-exp-slotback` (brj43) | + a slot inside their reach steps back | 57 / 55 | ahead, behind, behind, - |

None merged. What the logs showed:
- Sampled front-line tower offers, minutes 4-20 (238 and 284 samples): 35-38% road closed (the slot inside the
  enemy's reach), 10-26% unfed and worth less than the running work, 14-19% outscored, 10-19% top of the list.
  The party pricing moved top-of-list 10% -> 19% and the count of guns still did not rise.
- A third of our gun starts die as frames (20-24 of 60 by minute 20); finished guns die to Banishers, Wolverines
  and Levelers, not to the raiders.
- Nano turrets beside towers: 41 started by minute 20 (8k metal, to 19k of guns), 10-26 lost; the release 22-24
  and 0-4. They are offered in the defence row and booked to build power when they stand, so the defence row
  never sees them and build power reads 0.30-0.40 against a 0.16 target.
- On the Mac our side starts at high x in odd seeds and low x in even ones: mirror x before reading bands.

## 12-27: frames left to decay, hands bounced between extractors, and what a gun beside an extractor holds

Merged (f9be23ed): a started frame was weighed on a row share that counted its own cost as spent. A heavy tower
dropped the defence row from 3.64 to 0.63 the round it was framed, its hand left at 2%, the frame decayed and it
was started again. Projects ended by being left, four games against BARb hard, before -> after: heavy towers
19 -> 3, nano turrets 39 -> 21, advanced labs 7 -> 10 (those are left at 0-5% for an extractor that opened, a
different cause). Ahead at minute 24: 2 of 4 both; gun counts unchanged (270 / 70 / 81 against 278 / 86 / 71).

Not merged:
- `brain-exp-resend` (brj46). A hand pulled off an extractor site and answered with another extractor has that
  answer dropped by the DLL (IBuilderTask::Reevaluate keeps a new job only of another build type); two frames
  later the planner read its own send as a let-go and struck the extractor off the hand's list (57-81 a game).
  Giving the same job again fires 70-124 times a game; failed extractor jobs flat (519 against 515), extractors
  at minute 12 26.3 against 30.5, hot-site pulls up. The cause under it is the pull itself: of 137 pulled sends
  in one game, 68 were picked with under 300 elmos between the site and the enemy's reach and 28 inside it.
- `brain-exp-gunrecord` (brj47), one map-wide factor from the record below: pairs owed 7 -> 90, mostly
  tower-first on far forward spots, 51 of 81 light towers died in the fetched game, all four behind.
- `brain-exp-gunband` (brj48): the same record read per band of the map. Result pending when this was written.

The record (tools-free, from BARAI_BUILD / BARAI_DEATH; one of our guns within 450 of the extractor, counted from
45 s after its frame). Deaths per 1,000 extractor-seconds, bare | guarded:

| minutes | ours (5 games) | v0.5.28 (2 games) |
|---|---|---|
| 4-8 | 2.78 \| 0.24 | 6.64 \| 0.67 |
| 8-12 | 5.09 \| 1.00 | 5.06 \| 0.55 |
| 12-16 | 3.65 \| 0.64 | 9.20 \| 0.51 |
| 16-20 | 4.68 \| 0.76 | 5.62 \| 0.47 |

Bare share of extractor-minutes from minute 8: ours 24-40%, the release 5-10%. The planner credits a light tower
with stopping 0.34 of the loss. Also measured and ruled out as the difference: extractor frames killed while being
built (ours 54-76 a game, the release 107-108) and army metal lost per army metal killed (ours 2.0-2.3, the
release 1.5-2.4 against the same BARb).

## 12-27 later: what the release does differently against the same BARb, measured

Two more tries, neither merged:
- `brain-exp-gunband` at eb460e5d (brj48, the guarded record per band and per seat): 2 of 4 ahead as before; guns
  started by minute 20 345 / 78 middle / 132 forward against 270 / 70 / 81; extractor deaths 242 against 247;
  extractors at minute 12 28.0 against 30.5. One seat's record is 1-20 deaths and its factor read 0.00 in one band
  and 99 in the next. The pooled version (4ff66a7f, brj50, eight games) was running when this was written.
- `brain-exp-pullrate` (brj49): sends and call-backs counted by how fast the enemy must close on the site. Over 16
  seats: sent 305 / 2303 / 1316 / 669 / 255, called back 41 / 368 / 21 / 1 / 1. Call-backs are 13-16% of sends in the
  two nearest bands and nothing beyond. Pricing the road by that share: call-backs 612 against 637, extractor jobs
  done 310 against 370. Call-backs are not the lever.

Read from the fetched logs (two release games, five to six of ours, same Mac, same BARb, to minute 20 unless said):

| | ours | v0.5.28 | BARb opposite |
|---|---|---|---|
| finished extractors lost | 45-67 | 50-58 | 37-51 |
| share of extractor-minutes with no gun in 450 | 30-33% | 5-10% | |
| guns placed that covered a bare extractor | 13-27% | 33-36% | |
| guns placed with no extractor in 450 | 26-41% | 5-13% | |
| metal in ground defence by minute 12 | 2.9-6.7k | 13.6-16.3k | 8.4-12.7k |
| metal in labs by minute 12 | 10.2-16.0k | 6.4k | 4.8-7.9k |
| all metal built by minute 24, ours : BARb | 1.13, 0.70, 1.82, 0.77 | 0.93, 1.55 | |
| enemy metal killed per metal of army made | 0.24-0.46 | 0.32-0.40 | 0.60-1.14 |
| enemy metal killed per metal of guns placed | 0.09-0.30 | 0.41-0.59 | 0.15-0.49 |
| resurrection bots made / lost | 7.7-10.9k / 5.1-8.2k | 10.0-10.8k / 6.2-6.6k | 2.9-7.4k / 2.5-3.3k |
| bombers made / lost | 2.7-8.6k / 2.6-6.2k | 8.9-18.0k / 7.1-16.7k | |
| solar / advanced solar frames | 102-172 / 19-51 | 37-44 / 46-52 | 29-41 / 24-33 |

What it says: the release loses as many extractors as we do and builds no more than we do by minute 24; guarding
extractors is not what separates them. Both lose the army exchange to BARb by two to three times, with the same
unit types (our Grunt returns 0.37 of its cost, BARb's 1.10; Thud 0.17 against 2.31). Guns do not return more than
units per metal. The planner-side differences that remain are metal into labs before minute 12 (two to three times
the release's), ground defence at a third to a half of it, and basic solars bought four to one over advanced ones
while energy sits full (150 metal per 20 E against 370 per 80).

Frame time on the Mac, brj48 seed 4: 0.84 ms per AI per frame at the worst minute, 2.0x over the 16-AI share; the
planner's round is 69 s of 110 s (pn.mex 21 s, pn.scale 17 s, pn.ask 15 s, et.ladder 13 s, pn.prune 9 s with 204 ms
worst call). A per-line profile game is queued (brj51).

## 12-27 evening: the release's bar, the pooled gun record failed, and where the losing games are lost

The release on this Mac against this BARb (REL-s1..s6, same scripts): ahead at minute 24 in 6 of 6, income 634
against 392, extractors standing 32.8 at minute 12 (31-34 in every game) and 39.5 at minute 24; contract:
constructors and resurrection bots lost 0.49, lost per killed 2.20, their gun-minutes on our ground 5.7, enemy
buildings on our half 0.40. Brain (brj39 over eight seeds): ahead 3 of 8, income 498, 16.0 gun-minutes, 0.89
buildings. Brain is not at the release's level; most of the release's lead opens after minute 20.

`brain-exp-gunband` pooled over the seats (4ff66a7f, brj50, eight games): not merged. Ahead 2 of 8, income 454,
extractors at minute 12 25.0 against 30.5, light towers started 502 with 30% lost, their gun-minutes on our ground
47, lost per killed 4.09. The factor read 7 to 130 in every band, so a light tower was credited with stopping
nearly every raid. The record it was built on (guarded extractors die five to ten times slower than bare ones) is
true and is not what a tower adds: guns stand where it is safer and where the army is. Twice now (brj47, brj50)
more light towers by this route cost five extractors by minute 8 and the game. The four-game contract result of
brj48 did not hold over eight.

Seed 4, the release's game beside ours (brj48), by how far forward the extractor stood: in the home third (under
0.35 of the way across) the release lost 5 finished extractors to raiders in 24 minutes; we lost 24 by minute 14
(Grunt 12, Gator 12), 22 with no gun within 450, on eight spots hit two to four times each, the first at minute
2.3. brj39 seed 4: 12 by minute 16, 14 of the home losses on one seat. By minute 12 the release had put 12.8k into
ground defence there and we 2.9k; it built 72k to our 59k and from there the gap grew.

Tried next: `brain-exp-spotrec` (6c6f4a83, brj52): each spot keeps its own bare seconds and bare deaths and its
hazard is the band's times (1 + deaths) / (1 + bare seconds x band rate), so the raided spot stops reading as safe
as the ten behind it.

## 12-27 night: where the metal goes between minute 6 and 12, and the advanced labs

Read from the fetched Mac games (release REL-s1, s4; ours brj39-s4, brj48-s2, s4), our four seats summed, commanders
taken out of the army figure:

- The opening is level: metal built and extractors at minutes 2, 4 and 6 are the same as the release's (25-27k built
  and 30-39 extractors at minute 6, both builds). Our first lab finishes at 0.5-0.9 min to its 0.3, with no visible cost.
- By minute 12 the release has 12.8-16.3k in defence (19-25% of what is not labs) and 6.4k in labs; we have 2.9-6.7k
  in defence (6-12%) and 10.2-13.4k in labs. The defence row reads 0.06-0.13 against its own 0.15-0.21 target on every
  seat at minute 12, with tower offers scoring 2-3 on a row weight of 3-4.7, and still loses hands.
- Towers that are started mostly finish (27 done, 5 failed by minute 14 in brj48-s4): few are started. By minute 10
  the release has 48-57 guns, 26 of them covering an extractor with no gun; we have 28-38 and 10-13.
- Advanced labs: the team-lab discount is active in both builds (one tech seat, the others read their own lab's
  economy saving as zero). The release's other seats then wait until minute 14-18; ours start their own at minute
  4.6-10, two or three a team by minute 12. Cause: the plan scores a start by the ratio of arrival times, so a lab
  that brings the economy nothing still scored 0.83-1.0 of the best start, and its army worth on top put it first.
  Fix on `brain-exp-teamlab` (cffdfbc1): that term is multiplied by the uncovered share. Queued as brj55.
- Extractor projects still end failed more often than done (72-105 failed to 62-71 done by minute 14), 21-26 s each.
- The same ratio gives any economy start that brings nothing most of the best start's score; only the lab case is
  changed so far.

### brj52: a per-spot raid record (`brain-exp-spotrec`, 6c6f4a83), not merged

Four seeds: ahead 3 of 4 at minute 24 (income 480 to 523, one seed collapsed), extractors at minute 12 29.3 against
the 30.5 bar, guns started by minute 20 247 (brj44 270), finished extractor deaths 224/149 (brj44 247/200), their
gun-minutes on our ground 35.5. The record works as built (9-20 spots a seat, factors 0.39-2.03) and moves nothing
that was aimed at: on seed 4 raiders took 18 home-third extractors by minute 16 (brj48 26, brj39 12, release 5),
defence was 4.2k at minute 12, and the seats still started ten advanced labs.

### brj53: the beta against v0.5.29 directly, and brj55: the team-lab score (not merged)

- brj53, origin/brain x4 against v0.5.29 x4, Comet, both +50, four seeds: v0.5.29 ahead in 4 of 4 and won one
  outright at minute 24. Income at minute 24 118 to 901; extractors at minute 12 29.8 to 38.5, at minute 24 2-15 to
  53-69. Our commander lost 0.56 a seat, their gun-minutes on our ground 65 (ours on theirs 6), lost per killed 3.07
  to 0.73. Against v0.5.28 the same build was ahead in 2 of 4: v0.5.29 is far stronger than v0.5.28 here, and the
  beta is not near it.
- brj55 (`brain-exp-teamlab`, cffdfbc1): ahead 0 of 4, three games collapsed; extractors at minute 12 21.8 (brj44
  30.5). The other seats' labs came 1-3 minutes later or not at all, the tech seat gave no advanced constructors in
  any game (given 0), and the metal saved reached nothing: factories, defence, economy and army all fell by
  minute 16. The release's seats wait on the same discount and do not collapse, so what carries them through that
  wait is not the lab score; not found yet.

### 12-28: the head-to-head read, and the direction after it

Both sides in one log (brj53 s1, s4), our four seats against v0.5.29's four:

- Guns finished by minute 6 / 10: ours 16-17 / 28-31, theirs 30-32 / 50-51. Extractors finished are level (42-50 to
  48-51 by minute 10). Defence metal at minute 8 2.6k to 5.7-7.6k; factory metal at minute 6 3.6-4.4k to 1.9-2.4k.
  v0.5.29 builds about one gun an extractor, walking them forward into the middle from minute 2.
- One of our commanders dies at minute 3.7 / 5.4 in both games: from home his fight test reads a few raiders as a
  fight won, he walks 1,300 elmos out and stands under 482 dps of their light towers. Fix on `brain-exp-commeet`
  (0ba5ef76): the guns at the meeting point are in the fight. Queued as brj56 (12-minute games), then brj57.
- A lost extractor is priced as back after one build time. Measured, after minute 10 only 20-45% stand again within
  six minutes (against BARb, against v0.5.29, and for v0.5.28 alike); before minute 6, 80-100%. Not built: a
  measured time-to-restore in `PnBareKeep` (it can feed on itself: a spot valued less is rebuilt later).
- His reading (12-28): the beta loses because its balance is not the release's. Direction from here: judge the
  planner by each row's spend share against the release's (the `budgethold-stat` share/target per row, defence
  first), not by one tower's worth.
- Commander fight point (7b3b535f, merged): against v0.5.29, four seeds, 25 minutes, our commanders lost 10 -> 3
  and none by minute 6; income summed at minute 24 470 -> 1,246, extractors 28 -> 55. Still 0 of 4 ahead
  (v0.5.29 at minute 24: 517-1,040 against our 119-434). The three deaths in the 12-minute games all came while
  retreating, 1,580-2,795 from home, with the enemy guns priced the same at his position and at the meeting point.
- Nothing attacking (each build's four seats against a do-nothing side, one seed, 20 minutes): the beta opens
  slower (metal income at minute 5 95 against 129, 23 extractors against 34), is level at minute 10 and ahead by
  minute 20 (1,004 against 699, 54 advanced extractors against 24) with about half the constructors. So the loss
  to v0.5.29 is made in the first minutes and in what the fighting takes, not in how the economy scales.
- Why towers score low (read from the tower list, minutes 6-11): a tower that keeps a stream was ranked against
  the best value of ANY tower offered, and that was a wall slot 4,400-5,240 from home, priced by another rule and
  scoring 0.03-0.58 itself. The towers a hand could build read a fifth to a half of their row. Trial
  `brain-exp-keptscale` (8903f62c) ranks them against the best of their own kind; not yet measured.
- Tower scale, second step (a90de251, merged): ranked against the best tower not yet started. Against v0.5.29,
  guns finished by minute 10 132 -> 180 (theirs 209), defence metal 19.2k -> 22.1k (theirs 33.4k); against BARb
  hard level (2 of 4 ahead as before).
- Towers do not follow the enemy (open). With nothing attacking the beta finished 17 light towers and 7 nano
  turrets by minute 5 and 34 extractors; v0.5.29 finished 4 guns, 2 nano turrets and 44 extractors. Attacked,
  v0.5.29 has 12-18 guns by minute 4 and the beta 9-11: the release's count moves four-fold with the enemy and the
  beta's does not move. Two causes read from the unopposed log: (1) the defence row is weighed 1.2-4.7 from minute
  1 for standing under its share of spend, and the weight multiplies the whole time-to-target, which a tower that
  saves nothing shares; (2) a front or guard tower is credited with every building in its reach lost at the
  extractor's death rate (`bldG` in planner.as), which read one light tower as keeping 5.7-6.7 metal a second at
  minute 1-2 on an income of about 10. Not fixed: the buildings' loss per raid should be what the damage that takes
  an extractor takes from them (their metal per health), which needs health in the stake grid.
- The beta's first building is a solar (0.2 min), its lab 0.5-1.1 and first extractor 0.4-1.4; v0.5.29's lab 0.3,
  extractor 0.5, solar 0.7.

### 12-27 late: the tower stack merged (brj70, brain 35be8af4), and where the head-to-head is lost now

Merged: the row weight on the time a project saves or costs, a gun's kept stream counted only once their first units
can reach its site, a tower's kept buildings by a raid's damage. Measured on the Mac:

- Against NullAI (four seats, by minute 3/5/8/10): extractors 25/43/49/64 (v0.5.29 23/44/54/59, brain before
  17/31/43/53), guns 5/8/16/28 (0/5/20/30; 7/22/46/65), income at minute 10 271 (267; 224).
- x4 against BARb hard, 25 min: ahead 2 of 4, income at minute 24 2,494 to their 2,191 (before 2,157 to 2,314),
  economy metal at minute 20 260.6k (191.8k), extractors by minute 20 370 (328), extractor deaths 260 (222).
- x4 against v0.5.29, 25 min: ahead 0 of 4, income at minute 24 1,559 to 2,828 (brj56 1,246 to 2,952). Level to
  minute 12 (820 to 932), then our extractors standing fall from 30-32 a game to 15-18 while theirs rise to 46-52.

What the head-to-head logs show (brj70 s1, s3):

- Both sides lose extractors at the same rate after minute 12 (52-54 to 43-51); they rebuild (60-61 finished) and
  we do not (35-39; 27-37% of our lost spots rebuilt within 6 minutes). Our seats hold 47-96 open extractor projects
  each and refuse sites as unsafe thousands of times (unsafe= 259 at minute 15 to 4,501 at minute 22 on one seat).
- Their guns standing go 50 -> 119 between minute 12 and 24; ours stay at 26-39. Army metal alive is level until
  minute 20. Our armed units die at forward fraction 0.46-0.50 at minute 12 and 0.09-0.16 by minute 24.
- Under attack early we stand 19 guns to their 62 by minute 4: the release reacts to what it sees, our tower price
  to extractors already lost.
- Metal of buildings finished, minutes 0-10 (ours / theirs, share of the side's building metal): energy 45.5% in 81
  buildings / 32.9% in 48; plants 24.3% (11) / 14.3% (6); guns 11.6% / 25.8%; nano turrets 8.5% (12) / 17.0% (26);
  extractors 8.2% / 7.6%. Minutes 10-24: they finish 176.5k to our 97.6k; energy 136 buildings at 305 each / 56 at
  1,073 each; guns 13.0% / 20.9%.
- Plants: every seat of ours has a second basic plant by minute 4.6-8 and its own advanced lab by minute 8-11.8;
  theirs have one advanced lab at 7.5 and the others at 12.7-18.2, one seat with a second basic plant by minute 10.
  The handouts work on both sides from about minute 12-15.

Next, in this order: the second basic plant against nano turrets on the first (the army term pays the best plant the
whole army weight); a tower's kept stream read from the enemy seen near our ground, not only from what we lost;
energy in fewer, larger generators.

### 12-27 night: what kills us after minute 12, and two trials from it

brj70 against v0.5.29, seed 3, finished units lost by what killed them (ours / theirs):

- Minutes 0-12: army lost to guns 5.7k / 1.4k, army lost to units 3.8k / 7.7k, buildings lost to units 8.9k / 4.8k.
  Their 9.1k of guns killed 6.9k of ours; our 3.8k of guns killed 1.8k.
- Minutes 12-24: buildings lost to units 54.1k (269 buildings) / 17.3k; army lost to units 41.2k / 27.9k; army lost
  to guns 6.2k / 10.3k. We lost 114k in all to their 72k, and the gap is our buildings.
- Plants and nano turrets together are level (10.7k to 11.0k by minute 10: ours in 11 plants and 12 turrets, theirs
  in 6 and 26), so the second plant is not where the metal goes.
- The planner dropped any unstarted project whose site failed the executor's safe-reach test: 259 refusals on one
  seat by minute 15 and 4,501 by minute 22, towers that scored best among them (corllt sv 1.02-1.12 at minute
  1.5-2 with 0-1 enemy units within 900). The executor itself tests a defence or an extractor for reach alone.
- The release's early guns come from its sentry-per-extractor push, which fires on the measured arrival rate; our
  measured arrival rate at minutes 2-4 was no higher than the extractor death rate the planner already reads.

Trials queued on the Mac, each 4 games against v0.5.29, 25 minutes:

- `brain-exp-intothreat` (73da6d4f, brj73): guns, anti-air and extractor/geo projects are tested for reach alone.
  Watch constructors lost beside brj70.
  Result: lost 3 of 4 outright (minutes 17.4, 21.5, 23.7), the fourth behind. Constructors lost by minute 12 match
  brj70's (31-34 a game); extractors finished in minutes 12-24 fell to 44 over four games from 143, guns standing at
  minute 18 to 0-31 from 30-57. The refusal was keeping hands on work they could finish: with it lifted the best
  score went to sites on raided ground (4,292 such picks on one seat by minute 22) and little there was completed.
  Not merged; the refusals are not the cause of the missing guns.
- `brain-exp-bldlost` (7074d42c, brj72): the buildings a gun keeps are at least the share of them their units
  killed around its site over the loss window (zero until something of ours is killed).
  Result: ahead 0 of 4, minute-24 income 1,159 to 3,260 (brj70 1,559 to 2,828). Its counter read under 1 m/s until
  minute 15 and 15-27 m/s after minute 18: the buildings are already dying when it speaks. Not merged.
- `brain-exp-defshare` (836c5a8d, brj75): the defence row's target share is scaled by the attack rate measured (the
  factor `DefenceTarget` already uses), and a gun on the ladder carries its row's weight on its whole time, as an
  army plant does. Aim is the row shares below.

Metal built by row, four seats summed, brj70 s3 (ours | v0.5.29), share of all metal built:

| minute | plants | defence | economy | army | build power |
|---|---|---|---|---|---|
| 6 | 9.3 / 7.3 | 8.0 / 16.3 | 30.2 / 27.1 | 54.8 / 58.6 | 20.7 / 17.3 |
| 12 | 20.7 / 7.3 | 5.8 / 14.8 | 29.3 / 27.4 | 38.2 / 44.5 | 24.0 / 26.8 |
| 20 | 10.7 / 6.5 | 6.5 / 9.2 | 31.9 / 25.9 | 40.6 / 37.0 | 23.7 / 30.2 |

Total built is level to minute 12 (75.7k to 76.9k), then 230k to 367k by minute 24. Two rows are out: defence at
under half its share from minute 6, and plants at 15.7k to 5.6k by minute 12 (each of our other seats finishes its
own advanced lab at minute 10.9-11.8; the release's wait until 12.7-18.2). On both sides the tech seat's lab stands
from minute 8 and hands over its first constructor at minute 13-15. Discounting the lab by the handouts was tried
(brj55) and collapsed three games, on a base that collapsed against v0.5.29 either way.

- brj75 (`brain-exp-defshare`) result: guns' share of building metal 27% and 24% (minutes 0-10, 10-24) to v0.5.29's
  25% and 18%, guns standing at minute 12 53-90 to its 48-60, and none built with nothing attacking (NullAI: 75
  extractors and 309 m/s at minute 10, brj70 64 and 271). Ahead 0 of 4 all the same, minute-24 income 1,274 to
  3,159, 166k of buildings lost in minutes 12-24 to its 3k. The defence row is not what loses these games. Held.
- What does, from brj70 s3: income is level to minute 16 (341 to 313) and army losses to minute 14 (11.4k to
  12.1k); the plants' extra 10k is the army's missing 5-11k (28.9k to 34.3k at minute 12, 44.9k to 55.9k at 16),
  and in minutes 14-20 we lose 36.8k of buildings to their 10.7k. In minutes 8-14 they finish 25 nano turrets and
  6 advanced extractors to our 7 and 3; we finish 30 solars to their 11.
- `brain-exp-teamlab2` (2209bcf0, brj77 queued): a covered lab's plan time lies between its unlock's and its bill
  paid for no gain, by the share the handouts leave uncovered.
  Result (brj77): ahead 1 of 4, minute-24 income 1,594 to 2,764, none lost outright; the discount reads 0.00 kept
  and the labs still finish at minute 9.3-11.5, plants at minute 12 13.5k (brj70 11.9k, v0.5.29 6.5k). Not merged.
  The lab is not won on its economy: at the minute a seat starts it (s1 t3, 8.9) it scores 1.16 = 0.78 for a plan
  that arrives later than the best, plus 0.38 army worth, second among the starts open to a hand (a nano turret
  1.48, radars 1.11, solars 0.95). The army worth (`PnArmyGainAt`) moves the whole army share onto the new line at
  its quality over ours; that seat's lab then made five units in its 13.5 minutes (two of them constructors), the
  other two labs 23 and 29 in 15-16 minutes. Next: the share of the army's metal a new line really draws.
- `brain-exp-armyuse` (101a7366, brj79): a new line's army rate is its lathe times what the standing lines turn out
  per lathe, plus the metal spilling. Result: other seats' labs at minute 12.5-23 or never (s1, s3), plants at
  minute 12 9.7k (brj70 11.9k, v0.5.29 5.5k), buildings lost in minutes 12-24 109k (146k), none lost outright,
  NullAI income at minute 10 291 (271); ahead 0 of 4, minute-24 income 1,547 to 2,973. Held as a candidate.
- The income samples hid when the gap opens. Metal produced, four seats (brj70 s3, ours / theirs): minutes 0-8
  41.8k / 40.8k, 8-12 38.3k / 45.0k, 12-16 59.6k / 71.2k, 16-20 72.8k / 103.5k, 20-24 68.0k / 168.0k. Extractors
  standing at minute 8 are 24 to 35: in minutes 2-10 we finish 41 and lose 27, 22 of them with no gun of ours
  within 500; they finish 33 and lose 7. With brj75's guns the same window is 16 lost to their 19, but 43 finished
  to their 52. From minute 12 their T1 constructors go 86, 149, 202 (minutes 12, 16, 20) and ours stay at 69-82.
- `brain-exp-combo2` (78859437, brj80): brj75's and brj79's commits together. NullAI: 73 extractors, 5 guns and
  320 m/s at minute 10 (brj70 64, 28, 271; v0.5.29 59, 30, 267). Against v0.5.29: none lost outright, ahead 0 of
  4, minute-24 income 1,279 to 3,271. Defence at minute 12 9.4-13.6k to their 8.1-14.9k; extractors lost in
  minutes 2-10 46 to their 51 over four games (brj70 86 to 34). What is left: extractors finished in minutes
  10-24, 34 to their 138 (brj70 85 to 135), and T1 constructors at minute 20 49-99 to their 117-201.
- **Extractor projects fail after minute 8** (brj70 s3, our four seats, done / failed per four minutes): 27/2,
  20/10, 16/23, 5/40, 11/29, 4/47. A failed one ends about 30 s after its start. Traced: the planner gives a hand
  an extractor 2,600 away and in the same frame the job maker's hot-site let-go takes the hand off it (242 such
  removals in the game), the project is offered to the next hand, and with no hand left it ends failed and its
  site is marked failed. The pick's own test of the same site had passed. `brain-exp-hotinst` (0b9514c4, brj81,
  one game) logs which test lets go.
  Result (brj81 s3): every one of the 123 extractor removals is the planner's own test (`PnSitePulled`: any enemy
  can reach the spot now), at the median 9 s after the claim is given with 13-24% of a 1,900-2,600 walk done. The
  reach comes and goes as their units move, so the claim is given when it lapses and taken back when it returns.
  v0.5.29 has no such test for extractors: far expansion prices the heat on the road and the chance the spot is
  still open, and the walker's hold asks that price again. Extractors finished by depth from our own base line
  after minute 6 (ours / theirs): under a fifth 13 / 10, past it 10 / 51, 21 of theirs on our half after minute 18.
- `brain-exp-xfclaim` (a6976acb, brj82 queued, on brj80's build): an extractor claim under far expansion is never
  refused or dropped for reach; its hold is `ExpandFarHold`. Constructors lost is the figure to watch.
  Result (brj82): none lost outright, ahead 0 of 4, minute-24 income 1,692 to 3,317 (brj80 1,279 to 3,271);
  extractors finished in minutes 10-24 56 to their 122 (brj80 34); constructors lost by minute 24 533 (brj80 543).
  The claims were dropped all the same: 751 removals of extractor hands in four games, every one `ExpandFarHold`
  returning 1 (the claim's rate reads under the rate it was given at), 460 on spots neither hot nor in reach;
  projects 50 done to 360 failed after minute 12. In v0.5.29 a dropped claim is re-elected at the same price and
  usually taken again; in the planner the hand is barred for the frame and the project ends failed.
- `brain-exp-xfhold` (0412ce15, brj83 queued): the job maker keeps a planner hand on its extractor claim; the
  planner's leave test is what moves it.
  Result (brj83): none lost outright, ahead 0 of 4, minute-24 income 1,801 to 3,291 (brj82 1,692, brj80 1,279);
  extractors finished in minutes 10-24 67 to their 126 (brj82 56, brj80 34); hot-site removals of extractor hands
  0 (brj82 751); projects from minute 12 65 done, 222 failed (brj82 50, 360). Constructors lost by minute 12 130
  to their 85 (brj82 110 to 73), by minute 24 584 to their 713.
- **What still fails them** (brj83 s3, extractor task deaths in the DLL, whole game): 39 the frame was killed, 37
  with no reason noted (one caller, offset 11a994; 10 on spots that never held an extractor, 15 where a team-mate's
  once stood), 26 aborted by script, 6 the hand retreated hurt. Not one cause; the unnoted caller is being named.
  Named: `CBMexTask::Reevaluate` closing a claim whose spot lies in a team-mate's building zone. The spot table
  already leaves such spots out (`MexAllyBlocked`), so these are spots that became a team-mate's during the walk.
- `brain-exp-zoneally` (ec3570c5, brj84, C++): the zone close removed. Dropped: ahead 0 of 4, minute-24 income
  1,643 to 3,235, extractors finished in minutes 10-24 57 to their 119, and the same claims close one test later
  on a team-mate's extractor or frame in range (141 in four games; 155 zone closes in brj83).
- Standing after four extractor trials: brj83 (`brain-exp-xfhold`) is the best build, minute-24 income 1,279 ->
  1,801 against ~3,300, and the gap after minute 12 is not extractor jobs: we lose 130-155k of buildings in
  minutes 12-24 to their 5-22k, and in brj83 s3 15 constructors in minutes 8-12 to their 5, 12 of ours on
  extractor claims between a fifth and three fifths of the way across, to raiders and infantry.
  The learned army was never on in any Mac trial (that build loads its library on Windows only), so every result
  here is the scripted army on both sides.
- **Where brj83 falls behind** (four games summed, ours / theirs): income level to minute 16 (1,354 / 1,429), then
  1,801 / 3,291 by minute 24. Army built in minutes 8-16 97k / 136k, standing 57k / 83k at minute 16 and 77k /
  129k at minute 20; guns standing level (63k / 61k at minute 16). Buildings lost in minutes 16-24 181k / 38k,
  their bombers and heavy rocket bots the top two killers. s3: spending shares level with theirs by minute 12
  except plants (11-15% to 7-8%); advanced extractors standing 1 / 6 at minute 16; metal stall time 3,816 / 2,084.
- **Too many frames open at once**: each seat ran 13-21 projects through minutes 12-16 with 3,000-5,000 metal owed
  on 40 a second, and a new start still read fully fed (`PnFedBySize` gave it everything the smaller draws left).
  Starts in those four minutes: 89 converters, 55 advanced solars, 22 solars, 3 advanced extractors, 3 fusions.
- `brain-exp-fedshare` (64d2f74c, brj85 queued, on brj83): a start shares what the smaller draws leave with the
  running draws larger than its own.
  Result (brj85): NullAI 71 extractors and 332 m/s at minute 10, no seat stopped. Against v0.5.29 ahead 0 of 4,
  minute-24 income 1,252 to 3,134 (brj83 1,801); metal owed in minutes 12-16 down a quarter, metal stall at
  minute 12 6,870 to brj83's 8,674. Not merged: its own instrument moved, the result did not.
- **The tech seat** (brj83 and brj85, eight games, per seat): v0.5.29 has one seat with its advanced lab at
  7.0-7.9 min, 4-6 advanced constructors at minute 12, 9-13 at minute 16, first advanced extractor at 8.7-11.9;
  its other seats pay it (1,141 metal by minute 11, 4,582 by minute 15 from one seat) and take its constructors.
  Ours: labs at about 10 on every seat, 0-2 advanced constructors each, 40-356 paid. The one seat of ours at 7.5
  (brj85 s3) is the one near-level game (552 to 588). Advanced extractors at minute 16: 1-4 to their 7-12 in the
  other games. The plan priced the tech seat's lab on its own extractors only: 685 s with it, 679 without.
- `brain-exp-noarmyuse` (2113e2df, brj86): brj83 without the army-line feed commit. Ahead 0 of 4, minute-24
  income 1,286 to 2,733; labs still at 10-13 min. The commit stays.
- `brain-exp-teamup` (0f4b04aa, brj87, on brj83): the tech seat's lab path holds a rung for each team-mate's
  extractor the lab would upgrade, as the market's lab want counts them. Ahead 1 of 4 (s4 638 to 555), minute-24
  income 1,653 to 2,499; the earliest lab per game 8.1-10.0 min with 3-4 advanced constructors at minute 12
  (brj83 9.4-10.4 with 1-2 outside one game); advanced extractors at minute 16 5-6 to their 7-10, at minute 20
  11-23 to their 16-22. Army standing at minute 20 90k to their 130k. Three seats still build a lab. Its allyUp
  counter was reset by the standing pool's fill (9425cef9 fixes the counter).
- **The other seats cannot buy the tech seat's constructors**: a seat pays for one only when its bank holds the
  constructor's cost (`TeamTechTick`), and a planner seat's bank stands at 0 with 13-21 frames open. v0.5.29's
  seats had paid for 1-3 by minutes 11-15; ours none in any game read. The purchase is not a planner project.
- `brain-exp-teampay` (242aa5e0, brj88 = brj87 + feed-share + this): a seat's share of the tech seat's shortfall
  is taken out of the feed its own frames are priced on, so the bank holds it and it is sent. NullAI: labs at
  6.4, 6.4, 7.5 and 11.6 min, 6 / 6 / 4 advanced constructors at minute 12, first advanced extractor 8.9-10.0,
  the other seats' payments 308-1,987 by minute 10, tech seat inflow 29 m/s. Against v0.5.29: ahead 1 of 4 (s4
  1,084 to 650), minute-24 income 2,103 to 3,120 (ratio 0.67; brj87 0.66, brj83 0.55, brain 0.55); advanced
  extractors at minute 16 8 / 18 / 2 / 11 to their 10 / 6 / 8 / 8; army standing at minute 20 93k to 138k;
  buildings lost to the enemy in minutes 12-24 121k to 12k. Under pressure the tech seat's lab still stands at
  about 10 and three seats build one. Seeds 5-8 on the same build: ahead 1 of 4 (s7 694 to 513), 1,713 to 2,464
  (0.70); army standing at minute 20 77k to 113k; buildings lost to the enemy 106k to 25k. Merged to brain
  (3f829591) on the eight games. Open: the tech seat's lab at 8-10 min under pressure (in s6 it never built
  one) to their 7-8; army from minute 16; buildings lost after minute 12.
- **The payment can starve a poor seat** (in brain): it comes off the feed every start is priced on. brj88 s8, seat
  t0, minutes 10-11: income 23 then 10, feed for frames at the 0.5 floor, extractors priced unfed, 2,900 metal
  built in four minutes to 9-12k on v0.5.29's seats. Same game: the tech seat started its lab at 2.9 min on 24
  m/s and finished it at 8.0.
- `brain-exp-payrank` (5dbd2948, brj89, on brain): the payment ranked at the seat's own open lab, only starts under
  it priced on what it leaves. Not merged: the rank is 0 on 140 of 150 planner lines (no open lab in the list),
  payments fell back to 470 a seat, seeds 5-8 ahead 1 of 4 at 1,601 to 2,925 (0.55; brj88 same seeds 0.70). The
  starving seat was fixed (+5,120 built in minutes 8-12). Tech seat lab started / finished 4.1-8.0 / 6.1-10.2.
- Four-game batches of one build have read 0.67 and 0.70 (brj88); a 0.1 difference between two builds is inside
  what one batch can show.
- `brain-exp-paysv` (901b3d8e, brj98): the payment ranked at a worth the tech seat publishes (best of its lab and
  extractor-upgrade projects, held at the last seen). Not merged, clearly worse on eight games, seeds 1-8: one
  lost outright (s8, minute 23), ahead 0 of 7, minute-24 income 1,782 to 5,402 (0.33; brj88 same seeds 0.68),
  already 0.50 at minute 16. Tech seat lab finished 8.2-11.8 (v0.5.29 7.1-8.6). No seat starved before minute
  12. The rank applied on 9-29 of ~48 planner lines a seat, at a rate of 4-55 m/s, through minutes 19-24: the
  held worth kept the payment ranked long after the lab stood. Why income halves by minute 16 is not read yet.
  brj98 s3 (`matches/mac-brj98-0529-s3/` on the PC): the elected seat t2 had no lab for its first samples, t0
  and t1 built their own and the seat passed t2 -> t0 -> t1 -> t2; the seat owed 17-21 constructors and had made
  3 by minute 15 (brj88 s8, one steady seat: 7 by then, 14 at the end); inflow 0.1-12 m/s against a shortfall of
  6-17. Extractors standing 31 at minute 12, 16 at minute 20, 3 at minute 24: the game was lost on the ground.
