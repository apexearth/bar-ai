# Economy watch games of 12-27: the plan and the older auction disagree, and metal overflows

Five +0 games on Comet Catcher against an idle opponent (economy only, Armada, seed 1), watched live. Logs under
`matches/eco/watch-brain-b0`, `watch-plansync-b0`, `watch-plansync2-b0`, `watch-plansync3-b0`, `watch-plansync4-b0`.
Branch `brain-exp-plansync`. One game each: none of the figures below is a measured strength.

| | brain d7d2ce4c | game 2 | game 3 | game 4 | game 5 |
|---|---|---|---|---|---|
| metal income, minute 20 | 528 | 683 | 483 | 577 | 527 |
| metal income, minute 24 | ~700 | 931 | 781 | 912 | 897 |
| basic solars started after minute 16 | 24 | 61 | 0 | 0 | 0 |
| nano turrets by minute 24 | ~48 | ~88 | ~150 | ~170 | ~170 |
| advanced fusions by minute 24 | 0 | 1 | 7 | 5 | 7 |
| metal wasted a second, minute 22 | most | ~300 | 320 | 545 | 492 |

Mac, brain d7d2ce4c against v0.5.29 in the same seat (one game each): Comet +0 763 to 495 at minute 20 and 952 to 983
at 25; Comet +50 1,316 to 1,898 at minute 20; Carrot Mountains minute 25 872 to 1,617 (+0) and 2,286 to 4,512 (+50),
the advanced lab 3-4 minutes later than v0.5.29's.

## Found and changed on the branch

- [x] The reclaim removed what the plan was buying: 130 basic solars, 40 advanced solars and 14 converters sent for
  reclaim in one game while the plan started the same types. Now the plan is not offered a generator that a standing
  one dwarfs per cell (the reclaim's own test); the energy-stall exception is kept.
- [x] The labs priced constructors on their own: 211 made when the plan's need read 0 (the upgrade term alone read
  up to 277,947 for one constructor). The spare-metal, claim and upgrade terms are now scaled by the share of the
  plan's need still unmet; a flying constructor keeps the spare-metal term.
- [x] Nothing was reclaimed in its first ten minutes. Removed on his ruling; reclaims moved from minute 17 to 9-12.
- [x] One build was billed once per plan entry pointing at it: 8 and 12 entries for one advanced fusion, owed energy
  1.06M. Billed once now (`pn-owed`, `shared=`).
- [x] Converter energy whose metal overflows counts as spendable (`ConvKeptE`): the plan read 3,016 energy a second
  free of 22,027 and held advanced fusions to two at a time. A lab order with no energy bill is no longer held.
- [x] The request layer folded a start the plan chose onto a nearby open frame (`join-near`: 9 of 23 fusion starts,
  13 of 18 turret starts), so the ladder's batch became one frame under twelve hands. Not folded now. Unplayed.
- [x] A trip is priced at what trips of that constructor type have taken (`gTrOff`): air hands arrived in 11-13 s
  where 4-6 was expected, ground 18 for 18; 55 of 211 air helps found the project ended. Unplayed.
- [x] The ban on generator reclaim while energy is tight is replaced by the lost energy priced by how short we are
  (`RetireEShort`): 41 dwarfed generators stood from minute 10 to 21 under it. Unplayed.
- [x] contract.py: buildings reclaimed and started again, basic ground constructors beside advanced air ones, basic
  solars after a fusion, metal overflowed by minute 20.

## Open

Mac, plansync6 (c3597d86: everything above through the fold change), +0, seeds 1-3, against brj97 seed 1 (brain
d7d2ce4c) in brackets: metal a second at minute 20 651 / 700 / 553 (763), at 25 1,189 / 955 / 913 (952); energy at
25 41,257 / 23,320 / 29,708 (20,996); advanced lab 9.8 / 9.6 / 9.7 (8.5); fusions at 20 19 / 15 / 15 (6). Metal
wasted 0 in minutes 14-18 (60-200 before); from minute 20 it returns, 396-781 of 1,170 a second. Seed 1 opened lab
first (11 metal a second at minute 4).

- [ ] Chain of starts: 9 of 29 fusion starts and 19 of 40 turret starts left no next site on offer, because the ask
  after a start named the site just started. Changed in 5e6b8fee (next free cell, every new offer priced); the Mac
  plays it as plansync7.
- [ ] The advanced lab is started and then left: seed 2 started it at 5.6 min, both hands left it at 0% for an
  advanced solar and the frame was dropped; started again at 7.1, hands left it six times for basic converters,
  stood at 9.6 (150 s for a 22 s job at its planned crew); a second advanced lab started at 11.6. 304-390 leaves a
  game, 236 of them in seed 1 for an advanced converter. Each hand prices its own leave as a small delay to the
  frame because the others are counted as staying.
  plansync7 seed 1, same pattern: started at 5.5, 6.2 and 6.9, left each time, stood at 9.9. Its plan reads twice
  as slow as the best (654 s against 317 at minute 6.2), so its economy worth is ~0.5; it is started when its army
  worth swings up (0.13 at minute 5.3, 0.87 at 6.2, in a game with no army) and left when that swings back. The army
  worth of a plant should not move sixfold in a minute; find what moves it before touching the leave price.
  The same game stood six plants: lab, vehicle plant, air plant, advanced lab, advanced vehicle plant, advanced air.
- [ ] **The plan's worth scale does not tell a useful build from a useless one.** An economy project's worth is the
  best plan's time over its own plan's time (`PnRowTime`, `PnScaleOne`). One build moves a plan of 500-1,500 s by a
  few seconds, so nearly everything reads 0.9-1.0: in plansync6 seed 2, 62-86% of economy starts stood at 0.9 or
  more; basic converters the market priced at 0.00-0.02 (metal bank full) had a median of 0.98, basic solars 0.97.
  With worth that flat, the walk decides, and hands leave a lab for whatever is nearer. A build that does not bring
  the target nearer than standing idle for the same seconds is worth nothing; the scale should read the seconds a
  build saves against that, relative to the best. Tried twice (below) and reverted; an earlier
  attempt to gate on beating the no-start plan (12-12) starved the base because that plan pays no walk.
  Needs a full Mac check before brain. 65a19702 stops crediting a converter with metal the bank cannot hold.
  plansync8 (8eabf336, seconds saved on the hand's score too) starved: metal at minute 20 314/269/305 against
  plansync7's 560/521/484, the hand's walk and wait outweighing every start. 91809649 (plansync9) keeps the seconds
  saved for ranking only and starved too (minute 20 300-403); reverted in 6fae20c4. The plan with no start is not a fair reference: it pays no walk, queue or hold.
- [ ] **The road factor read the old market's gain.** plansync7 seed 1, minutes 22-24: 43 advanced air constructors,
  20+ fusion sites open, 14-16 starts a window, 150-200 hands given nothing, 620-800 of ~1,000 metal a second
  overflowing. A fusion start scored 0.9 before the road factor and 0.02 after: the factor is the build's market
  value after trip and exposure charges over its value before, and the market prices a generator near nothing with
  energy to spare. aa99707a sets the loss against the build's plan power (plansync10, line `pn-roade`).
- [ ] After the last extractor upgrade (minute 21) the plan lists 23-27 builds worth 10-20 s of income, and its
  constructor need reads 3-40 hands against 230-250 held; the T1 air plant keeps making constructors that can start
  none of it (83 basic air to 43 advanced at minute 23).
- [ ] A plan round takes 9-17 s late in these games (2.5-3 s in a 4v4).
- [ ] The opening is decided on unsettled readings. Game 6, first nine seconds: the commander is sent to a solar 796
  elmos away (frame 80), an extractor 654 away (140), another solar 819 away (181), then the lab 153 away (260),
  leaving a solar 18% built. In those rounds income read 0.4 metal and 0-30 energy a second and the lab's plan time
  read 135, 255, 1,342 and 800 s (best 112, 97, 1,278, 800); the lab won when every plan read ~1,300 s and the ratio
  scale put it at 0.95. Lab first then left him without an order from 0:24 to 3:06 (11-18 metal a second at minute
  4-6 against 30-38). Seed 1 opens this way on the PC and the Mac. Needs its contract check; candidates for the
  missing cost: the plan's first rounds should read the income the starting units are known to make, and the worth
  scale above.
- [ ] The lab's energy floor still compares against an average of the old auction's prices; under the plan that
  average is of reclaim and assist prices.
- [ ] Ground has no price when the plan places a building, only when the reclaim removes one. His ruling: turrets
  belong where the basic solars stand; when something else on the same ground is worth more, the solar goes.
- [ ] Converters are priced at nothing while the metal bank is full, which is right only while nothing can spend it.
- [ ] An advanced ground lab and an advanced air plant started together, the ground one idle for minutes; two
  advanced bot labs in an earlier game. His ruling: ground constructors to start with (cheaper, more build power),
  then air; the ground labs and ground constructors are reclaimed once air carries the building.
- [ ] Air constructors with no project fall to the old auction's assist (255 of 356 air decisions in game 5) and
  guard whoever is working; ground constructors take starts a flier would reach sooner (94 starts for ~15 ground
  hands against 43 for ~110 fliers in game 5).
- [ ] Basic converters still started after the advanced one is buildable (60 failed starts in game 3).

## The advanced fusion is sited on the old solar field and refused (12-27, plansync11 s2)

Minutes 20-23: metal bank 96-100% full, five to six advanced fusions open at worth 1.00, none started. The site named
for them (784,5424) has fourteen basic solars within 260; the ground is refused for the def (`liveban-stat
marks(armafus=1) refused(def=22)`), the batch offers the same cells again (`pn-batch ... new=0 open=5`), and 40-97
hands stand by it (`standby ... by armafus`). The advanced plants then refuse constructors because advanced hands
stand idle (`armaca:conidle`), while the basic air plant keeps buying on the wasting-metal path (209 -> 361 basic
fliers, minutes 20-24). 32 basic solars still stand at minute 25. The plan's ask list (`PN_STEPS`) has no
obsolete-reclaim step, and `reclobs` last logged at minute 10.

Missing cost: a cell under a basic solar is priced as unavailable, when its price is the solar's remaining worth
and the time to reclaim it. Drill: `tools/scenarios/eco_fusion_on_solars.json`.

Turrets ahead of the frame (2ded4782, unplayed): a big frame had 12-26 of the 57-156 standing turrets in reach
when it was put down; the turret want priced a frame only once it had a crew.

## Drill: the advanced fusion is started, then left by its whole crew (12-27, eco_fusion_on_solars, plansync15)

Late base, full bank, no enemy, four minutes: one advanced fusion started at 0.1 min out of every turret's reach
(`ring=0`), eight hands on it. Each hand's stay is the frame's worth times the share of its time that hand's leaving
adds (0.873 x 14% = 0.125); the alternative is a fresh fusion it would start alone, credited whole (0.44). All eight
leave one after another (`pn-leave ... to=armfus`), the frame stands at 29% with `expOff=1842`, and seventeen fusion
starts follow. No advanced fusion stands at the end.

Two costs are missing. A start is credited the whole new frame while a stay is credited one hand's share, so a
crewed frame always loses to an empty one. And the worth is a ratio of times (0.87 against 0.98), so an advanced
fusion's three times the output does not show.

The drill's `have:` and `lost:` counts disagree for solars (16 standing, 6 lost, none started): one of the two
counters is wrong and the solar half of the verdict is not to be trusted yet.

Every economy drill run before 12-27 evening had the scenario refill on (20,000 metal and 100,000 energy every second): no
figure from them compares economies, and the fusion finding above was made with unlimited resources and is to be
rechecked. Economy drills (enemy none) now run without the refill.

## Why the seconds-saved worth starved (plansync8 log, read 12-27)

On seconds saved, every generator read 0.00 (`~energy:armsolar=0.00`, `~energy:armadvsol=0.00`) from minute 3 to
12, a turret 1.9-2.9 and an extractor 0.07-2.1: the ladder's time to the target does not get shorter when a solar
is added, even with the plan's frames waiting on energy. On the ratio scale the same items read 0.95 and the walk
and the feed decided, which hid it; that scale also gives a building that adds nothing 0.96 (a converter at minute
1.0 on 4 metal a second, plansync15 s2). The worth scale cannot be changed until the ladder charges the energy
the open frames are waiting for.

plansync14-16 (5 seeds each, metal a second at minute 20): 511, 382, 325 against plansync11's 550. 15 and 16 carry
the test-mode zero on a plant's army worth and their advanced lab is 2-4 min late; 17 removes it.

## Converters burn the energy the fusions need while metal overflows (12-27, plansync18 s4)

Minutes 16-20: metal bank 100% full, about 280 metal a second overflowing, energy income 4,700. Three advanced
converters draw 1,800 E/s (39% of income, `eUseTop=armmmkr:1800`) for 31 metal a second that overflows. A fusion
costs 21,000 E and stands in 28 s once started (`pn-end armfus took=28`), and two were started in four minutes;
income sat at 334-370 from minute 16 to 20. The game runs converters whenever the energy bank is over its
conversion level (0.75) and the script has no command to switch a unit off (no on/off binding in InitScript.cpp).
A player lowers conversion when metal overflows. Needs a C++ binding; not built.

Opening, plansync18 against 17: 12 six-minute games each, stall 30% against 40%, lab at 0.15 gone; 5 long games
each, minute 20 443 against 523 with 4 of 5 stalled 54-59%. Not resolved; 24 more short games running.
