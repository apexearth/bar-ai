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
- [x] contract.py: buildings reclaimed and started again, basic ground constructors beside advanced air ones, basic
  solars after a fusion, metal overflowed by minute 20.

## Open

- [ ] Metal still overflows from minute 12, and by minute 22 over half of it. Only 8-13 frames are open at once and
  they finish in seconds (turret 3-4 s, fusion 25 s, advanced fusion 56 s). About 22 starts a minute for 115
  constructors at minute 22; most elections fall through to helping. What limits the starts is not found yet.
- [ ] A plan round takes 9-17 s late in these games (2.5-3 s in a 4v4): the ladder walk reads 258 us a call with 78
  extractors held, against 71.
- [ ] The opening flips between extractors first and lab first on the same code; lab first stalled metal and energy
  for a minute or more (lab done 0:27, first solar 1:53, first extractor 2:47).
- [ ] The advanced air plant waited a minute for its first constructor: the order was held by the energy floor, which
  compares against an average of the old auction's prices (inflated by one 2,436 reading).
- [ ] Ground has no price when the plan places a building, only when the reclaim removes one. His ruling: turrets
  belong where the basic solars stand; when something else on the same ground is worth more, the solar goes.
- [ ] The energy-tight rule still stops every generator reclaim while pull exceeds income (minute 4 to 16).
- [ ] Converters stop when the metal bank is full (none in minutes 22-24 with 25,000 energy a second and 82,000
  banked).
- [ ] Two advanced bot labs, the second bought while the first had spare time.
- [ ] Ground labs and ground constructors are kept once air constructors carry the building. His ruling: reclaim
  them, they stand in the way.
- [ ] Air constructors guard ground constructors; ground constructors start jobs an air constructor would reach
  sooner at no risk.
- [ ] Basic converters still started after the advanced one is buildable (60 failed starts in one game).
