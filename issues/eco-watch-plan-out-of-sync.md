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

Game 6 (`watch-plansync5-b0`, converter energy change in) opened lab first: 18 metal a second at minute 6, 492 at
minute 20; 295-327 of 850 spent at minutes 22-24, 724 constructor elections with no project in one stretch, whole
plan rounds with no new ask. The Mac runs seeds 1-3 of the build with the fold change (plansync6).

- [ ] Metal overflow: confirm on the Mac games that starts now open side by side; if not, the next suspect is the
  plan asking one site per builder type per kind per round for everything but generators.
- [ ] A plan round takes 9-17 s late in these games (2.5-3 s in a 4v4).
- [ ] The opening flips between extractors first and lab first on the same code; lab first leaves the commander with
  no order from 0:24 to 3:06 and no extractor income. Needs its contract check and the missing cost (the lab's
  constructors draw metal and energy before anything earns).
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
