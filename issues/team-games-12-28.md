# Team games on the planner branch, 12-28

Branch `brain-exp-plansync`. What the team games show, with the evidence, and what was changed.

## Standing

Mac, all at +0, learned army off. No win in 81 games across four builds; three games ended at the cap ahead.
Plant kinds a seat by minute 10 in the 8v8: p33 2.44, p34 1.78, p35 2.22 (BARb 1.0-1.1). In the 8v8 two of the four
worst seats of p35 fell under 15 metal/s at minute 7 having lost 130-155 metal: they never grew, they were not killed.
The one-seat Isthmus economy game on the PC (+50) is unsettled: 13 to 487 metal/s at minute 20 across builds and
seeds, first plant from 3.2 to 7.8 min; p34 built no plant in it. The Mac runs it on four seeds a build.

| Build | 4v4 Comet vs BARb hard | 4v4 Comet vs v0.5.29 | 8v8 Isthmus vs BARb hard |
|---|---|---|---|
| plansync32 (d70fd36f) | 0 W 8 L; income m10 556/717, m20 597/1476 | 0 W 7 L 1 cap; m10 716/978, m20 857/1911 | 1 game, lost at 39 min |
| plansync33 (d78fdad4) | 0 W 5 L 3 cap behind; m10 576/671, m20 544/1317, m30 735/2155; lost 1.17M/0.44M | 0 W 7 L 1 cap ahead; m10 735/801, m20 1080/1616, m30 868/2583; lost 1.49M/0.73M | lanes off 0 W of 4 (cap, behind): m10 515/556, m20 1050/1089, m30 1312/2270, lost 645k/286k; lanes on 0 W of 4: m10 552/580, m20 899/999, m30 1245/2264, lost 771k/242k |
| plansync34 (b08f06c0) | 0 W 6 L 2 cap behind; m10 566/746, m20 1011/1295, m30 883/3195; lost 1.55M/0.46M | 0 W 6 L 2 cap (1 ahead); m10 763/867, m20 1145/1699, m30 1001/2919; lost 1.73M/0.89M | lanes off 0 W of 4 (cap, 1 ahead): m10 559/585, m20 991/956, m30 1927/2361, lost 577k/315k; seats under 15 metal/s at m30 11 of 32 |
| plansync35 (208212ab) | 0 W 7 L 1 cap; m10 650/714, m20 632/1395, m30 568/2684; lost 1.23M/0.40M | 0 W 8 L; m10 841/882, m20 954/1704, m30 411/3743; lost 1.59M/0.71M | 0 W of 4 (cap, behind): m10 749/585, m20 1039/1033, m30 1480/2007, lost 577k/304k; under 15 at m30 10 of 32 |
| plansync36 (28e4bd16) | 0 W 7 L 1 cap; m10 517/751, m20 931/1358, m30 450/2353; lost 1.01M/0.41M | 0 W 7 L 1 cap; m10 645/942, m20 797/1796, m30 1055/3766 | 0 W of 4 (cap, behind): m10 779/542, m20 1046/998, m30 1444/2265, lost 709k/235k; under 15 at m30 14 of 32; kinds of plant by m10 2.06; bombers built 175 (p35 203, p34 230), fighters 372 (531, 343) |
| plansync37 (567e7339) | 0 W 5 L 3 cap behind, the losses early (minute 21.8-25.1 in four); m10 497/796, m20 597/1523 | 0 W 4 L 4 cap behind; m10 746/955, m20 1009/1696 | 0 W of 4 (cap, 1 ahead): m10 552/601, m20 1075/1026, m30 2112/2213; standing value at the cap 859k/1092k (p36 405k/1175k, p34 747k/759k); under 15 at m30 7 of 32 (p36 14); first plant a hover platform 0 of 32 seats; kinds of plant by m10 2.19; bombers built/lost 212/145, fighters 589/494 |
| plansync38 (3bba1e49) | 0 W 6 L 2 cap behind, losses at 22.1-35.2 min; m10 809/765, m20 1039/1860; finished units lost/killed before m10 51.2k/26.0k, before m20 247k/123k (p37 53.5k/31.2k, 257k/122k); towers at m4 mean 6.1 (p37 4.9) | not run | 0 W of 4 (cap, 1 ahead): m10 534/575, m20 1146/883, m30 1921/1857; standing value 669k/1011k; under 15 at m30 10 of 32; plants placed a team by m10/m20/m30 16-18/21-23/29-33 (p37 16-20/21-23/26-30); finished lost/killed before m20 177k/97k (p37 165k/107k) |
| plansync39 (9ecf9100) | 0 W 8 L, losses at 25.7-39.1 min (none before 25); m10 500/705, m20 999/1587; finished lost/killed before m10 52.1k/21.2k, before m20 247k/126k; towers at m4 mean 9.3; commanders lost before m10 0 (p38 1, p37 3) | 0 W 7 L 1 cap behind, losses at 28.5-38.9 min; m10 1026/849 (ahead), m20 890/1811; finished lost/killed before m20 272k/198k | 0 W of 4 (cap, none ahead): m10 535/568, m20 903/1022, m30 2012/2276; standing value 656k/1197k; under 15 at m30 9 of 32; finished lost/killed before m20 181k/100k; plants placed 16-18/23-26/25-33; bombers built/lost 107/91 |

Reports: Mac `matches/brain-real/report-plansync32.txt`, `report-plansync33.txt`.

Lanes do not help in the 8v8 at +0: better in one seed of four, 20% more metal lost. Frame time 0.42-0.75 ms per AI
per frame at the worst minute (budget 0.417).

## Calibration, 16 games an arm (4v4 Comet vs BARb hard, +0, cut at 26 min, Mac, 12-28): read this first

| arm | lost by m26 | finished lost/killed before m20, per-game mean (SD) | share of standing at m26, mean (SD) | ahead |
|---|---|---|---|---|
| v0.5.29 (rc0529c) | 1 | 1.57 (0.54) | 0.30 (0.18) | 3 of 16 |
| branch, planner on (plansync40) | 4 | 2.28 (0.58) | 0.07 (0.11) | 0 of 16 |
| branch, planner off | 11 | 3.01 (0.95) | 0.02 (0.05) | 0 of 16 |

- The release is not even with BARb at +0 (the four-game read below was a lucky draw); it holds 30% of standing.
- Release to branch: 0.71 in trade (3.6 standard errors), 0.23 in share (4.3). Real.
- Planner on to off: 0.73 in trade (2.6 standard errors), 4 lost to 11. The planner helps; the gap is under it.
- Eight games do not split arms this close; use 16 and these two numbers.

Metal by class at minute 16, four seats summed, mean a game (k): built / economy / army / defence / build power / lost,
then standing advanced solars, basic solars, converters, nano turrets, resurrection bots:

| arm | built | eco | army | def | bp | lost | adv sol | solar | conv | nano | rez |
|---|---|---|---|---|---|---|---|---|---|---|---|
| v0.5.29 | 54.9 | 19.1 | 26.5 | 7.0 | 12.1 | 21.6 | 19.4 | 46.2 | 22.1 | 8.1 | 13.2 |
| planner on | 50.2 | 13.0 | 26.2 | 7.5 | 12.3 | 29.1 | 7.7 | 50.8 | 20.8 | 14.1 | 27.0 |
| planner off | 48.5 | 15.4 | 23.6 | 3.3 | 11.5 | 29.5 | 20.3 | 28.9 | 8.4 | 8.4 | 15.5 |

Army, defence and build power are the release's; the economy is 6.1k short, and it is the advanced solars: 7.7 to
19.4, short from minute 8 (0.6 to 6.2), about 900 E/s by minute 16. With the planner off the same branch stands 20.3.
At minute 20: built 62.3k to 76.0k, economy 15.8k to 26.9k, lost 45.7k to 35.6k.

**The cost the plan misses (open, the next fix):** an advanced solar's row is charged the 5,000 energy it takes and
is not credited with the energy-starved rows it would feed. Seen on a Comet seat at minute 7.4: the row stood 21st,
`fM=0.00 fE=0.06`, score 0.006, with 10,900 energy owed to running frames on 313 E/s; the rows that outrank it are
towers, converters (valued 31-37 to its 19-28 while their own energy is 41-58% fed) and basic solars, which cost
no energy and so take every energy row until minute 9-10. His named issue, too many basic solars and too few
advanced ones, in the plan's own numbers.

## The bar: the release against BARb hard at +0 (4v4 Comet, four games to minute 25, Mac)

v0.5.29 is about even with BARb: ahead on standing value in 2 of 4, team income at minute 20 609 to BARb's 542
summed, finished units lost/killed before minute 20 105k/92k (1.14 to 1). Plansync39 in the same seeds: ahead in 0 of
4, income 393 to 767 (one spike left out), lost/killed 134k/65k (2.07 to 1). Against the release itself (eight
games) plansync39 is ahead on income at minute 10 (1026/849) and at half by minute 20 (890/1811).

Bucket by bucket (`story.py --bucket 120`, two games each), our side:

| minute | release: income, extractors (middle), standing army, front | plansync39: the same |
|---|---|---|
| 8 | 65-89, 28-32 (3-6), 2.5-3.6k, 0.39-0.46 | 56-100, 21-26 (1-2), 2.6-2.9k, 0.34-0.38 |
| 12 | 80-157, 35-41 (4-9), 4.3-6.6k, 0.36-0.55 | 53-71, 19-25 (0-3), 2.7-4.2k, 0.27-0.36 |
| 16 | 96-184, 33-46 (2-10), 6.7-12.0k, 0.37-0.55 | 59-60, 20-22 (0-1), 4.5-4.8k, 0.25-0.31 |
| 20 | 119-240, 34-45 (3-8), 12.2-14.2k, 0.36-0.54 | 43-73, 13-21 (0), 4.0-5.3k, 0.25-0.29 |

Metal spent on army each two minutes is alike (1.0-3.5k to minute 14 in both). The release's army accumulates to
12-14k by minute 20; ours stays at 4-5k: it is killed as it is made, further back (front 0.22-0.38 to the
release's 0.31-0.56). Our extractors stop at 20-26 from minute 8 and the middle is gone by minute 14; the release
holds 2-10 in the middle. BARb's standing army was 0.65-1.0 times the release's at minute 8 and 1.9-2.7 times ours.

So the gap to the release is not the building plan's first ten minutes alone: it is that the army does not
survive. The military script differs from v0.5.29 by 5,700 lines removed and 1,000 added (withdraw, gather,
flank guard, the hunt and raid decisions removed 12-17; `StockFight.inl` +370); the bisect below says which
of it matters. A larger army holding (`apex_army_eco_s` 66 -> 100, four PC games) changed nothing in metal
built as army: the holding is not what sizes the plan's army.

Not a feed, by the numbers: resurrection bots. Two PC games to minute 22: 31 and 48 built (4.0k, 6.2k), 28 and 36
died, and they took in 13.4k and 19.0k of metal, three times their price. Bombers returned 0.46 and 1.16 of their
price in damage and lived 52-56 s; fighters 0.7, 38-45 s. Our constructors: 27 of 51 and 15 of 61 died, at home, to
the army in our base; BARb lost 0 of 24 and 0 of 12.

### Bisect: where the gap to the release is (plansync39, 4v4 Comet vs BARb hard +0, eight Mac games each, cut at 26 min)

| arm | lost by m26 | income m10, m20 (ours/theirs) | finished lost/killed before m10, m20 | standing at m26, ahead |
|---|---|---|---|---|
| plansync39 | 0 | 500/705, 999/1587 | 52.1k/21.2k (2.46), 247k/126k (1.96) | 167k/1208k, 0 of 8 |
| planner off (`apex_planner=0`) | 6 (from 17.7 min) | 497/823, 418/1436 over the six still alive | 64.4k/25.1k (2.57), 283k/102k (2.79) | -125k/1170k, 0 of 8 |
| `apex_worth_cost=1` (the release's) | 1 | 620/721, 654/1261 | 46.8k/33.8k (1.38), 234k/153k (1.53) | 236k/983k, 0 of 8 |
| v0.5.29, four games, for scale | - | 394/317, 609/542 | m20 105k/92k (1.14) | 326k/390k, 2 of 4 |

- The planner is not the gap: with it off the branch loses sooner and trades worse (the PC agrees, four games to
  minute 22: income at 22 15/321, 195/176, 21/240, dead; planner on 37/206, 196/169, 64/177, 76/188; the release
  131/138, 45/202, 166/111, 121/167).
- `TUNE_WORTH_COST` 2 was unmeasured and is back at 1 (ebd2c04a): raiders built by minute 20 698 -> 452.
  **It did not repeat.** The committed build (plansync40, the same seeds, 40 min): 0 W 6 L 2 cap, losses from 24.4
  min, income m20 444/1728, finished lost/killed before m10 53.1k/27.6k (1.92), before m20 259k/133k (1.94),
  standing at m26 55k/1250k. Two batches of one value differ by 1.38 to 1.92, and plansync39 to plansync40 differ
  by five losses before minute 29, as much as planner on to off. Eight games do not split these arms; a
  16-game calibration of the release, the branch and the branch with the planner off is running (12-28).
- Both builds run the stock fight code (the release's withdraw, hunt, gather and flank layers stand down under
  `apex_stock_army`), so the removed script layers are not the difference. What differs under the planner: the C++
  defend pool waits at the seat's stretch of the middle line and takes anything on our side of it (12-21), the
  guard task's leash, `TUNE_COM_BOLD` 1 (the release plays 0; not published to the gadget, so untested), and the
  fight census: the release grows its defend pools to 4.9-7.5k by minute 12-20 and fields raid tasks of 0.4-2.0k in
  4-7 parties; ours stay at 1.2-2.9k with raid 54-189.
- Skipping the middle-line post (script side only, a temporary edit, four PC games): finished lost/killed before
  minute 22 25.8k/16.9k, 22.5k/14.7k, 36.2k/20.7k, 29.6k/17.6k against 32.8k/23.2k, 26.4k/22.1k, 32.9k/15.3k,
  36.6k/24.3k; income the same. Flat at four games; not kept. The C++ half of the posting was still in.

### Against the release itself, and the air plant on every seat (12-28)

- plansync40 vs rc0529c (4v4 Comet +0, eight games, Mac): 0 W 6 L 2 cap, losses at 28.9-37.3 min. Finished lost/killed
  before minute 10 39.1k/33.9k and before minute 20 248k/216k (1.15 to 1 both): the fights are about even. Standing
  at minute 26 384k/933k, income m20 1122/1702, constructors at minute 10 37-48 to its 51-75. Against the release the
  gap is growth, and hands first.
- The plan reads its hands as about enough while the release holds half again as many: `cons=13.7/15.2` on an
  Isthmus seat at minute 7.7, 6.8/4.7 on a Comet seat at minute 5 (the `13/40` in the lab's ranking line is the
  constructor fleet over the resurrection-fleet limit, not a need). Open: what the release's extra hands do.
- Every seat places an air plant by minute 10 in an 8v8 (8 of 8, twice; PC, Isthmus seed 2 +50). Two of its
  prices were the team's, counted on every seat: the fighter shortfall and the one best strike cell. Both are now
  net of what team mates' air plants make (8be0ed6c) and read 0 on a seat whose mate has a plant. The count moved
  8 -> 7 -> 6 (one game each, not resolved): the plants left are bought for the army line's unserved spend
  (`plantdup armap lineNeed=18.9 con=1.3`), an air plant chosen over a turret at the lab or a second lab. Open: what
  the air plant costs the army line against a turret on the lab that stands.
- Planes: bombers built/lost 226/226 and 239/217, fighters 232/232 and 110/97 over eight 4v4 games.

### Where the metal goes: the branch against the release (PC, 4v4 Comet vs BARb hard +0, 12-28)

Cumulative metal built by class, our four seats summed, mean a game (`BARAI_STATS`; 8 branch games on 9ecf9100 and
ebd2c04a, 4 of v0.5.29). Lost is the gadget's figure, frames included (S69), so read it as a difference only.

| minute | build | built | economy | army | defence | build power | lost | adv solars | converters | rez bots |
|---|---|---|---|---|---|---|---|---|---|---|
| 8 | release | 22.7k | 6.9k | 14.5k | 1.3k | 3.1k | 2.1k | 4.5 | 5 | 0.2 |
| 8 | branch | 23.5k | 6.6k | 16.0k | 2.6k | 3.9k | 3.4k | 0.4 | 8 | 4.4 |
| 12 | release | 32.9k | 11.2k | 18.2k | 3.6k | 6.0k | 8.3k | 10 | 11.5 | 1.2 |
| 12 | branch | 36.6k | 10.8k | 21.1k | 5.3k | 7.6k | 11.4k | 4.4 | 14.8 | 16.8 |
| 16 | release | 48.9k | 16.1k | 23.6k | 6.0k | 9.7k | 17.0k | 18.2 | 19 | 4.8 |
| 16 | branch | 53.4k | 15.1k | 27.5k | 8.8k | 11.8k | 27.2k | 12.2 | 24.9 | 26.8 |

The branch out-builds the release (53k to 49k by minute 16) and still ends behind it: less of it is economy, 3.9k
more is army, 2.9k more defence, 2.1k more build power, and 10k more is lost. Standing extractors (`story.py`): the
branch is ahead to minute 8 (22-25 to 13-21) and then stands at 23-28 to minute 12 while the release goes on to 31-35
and its income doubles (45 -> 86, 69 -> 115); ours is flat (62 -> 66, 64 -> 63). Early fights: BARb stands 12/28/65
light towers at minute 4/6/10 against the branch and 2/9/44 against the release; finished units lost/killed before
minute 10 are 3.7-5.1k/2.4-5.6k for the branch and 2.3-3.8k/1.2-3.3k for the release. The release spends less on the
first ten minutes of fighting and defence and has the advanced solars the converters need (18 to 12 at minute 16).

The budget's own targets differ the same way though the code is the same: army 0.29 of spend against the release's
0.20 at minute 8-12, economy 0.44 against 0.52. The army target rises with what is lost, so the losses feed it.

Not yet known: which of the extra army, the extra defence and the resurrection bots (27 to 5, 3.5k metal; wreck
metal taken in 3.5k to 1.0k) the loss hangs on. The Mac calibration is asked for the same table.

## The first ten minutes at +0 (4v4 Comet vs BARb hard; v0.5.29 as the yardstick, four games each, Mac)

**Instrument trap found here.** The stats gadget's lost and killed metal (`mLostReal`, `mKillReal`, what
`spendsplit.py` and every "lost a/b" figure on this page print) count an unfinished frame at its full price, and
count our own reclaims. On a PC 4v4 our side read 13.1k lost by minute 10; finished units lost to an enemy were
6.7k, and the 42 frames that ended held 638 metal. Every lost figure above this section is inflated on our side by
frames placed and dropped. Read finished deaths from `BARAI_DEATH built=1` (scratch scripts `deaths10.py`,
`frames10.py`; not yet a tool).

Finished units lost to the enemy before minute 10, commanders left out: the release 3.2, 7.1, 5.0, 7.7k; plansync37
4.8, 8.7, 6.2, 8.1k. Killed: the release 5.0, 4.6, 7.0, 4.5k; plansync37 4.1, 4.2, 5.2, 2.9k. So the release trades
about even with BARb and we trade 1.7 to 1. Almost nothing of either dies in BARb's third of the map.

Where the two builds differ, same total spend (20-25k a team by minute 10):

| | v0.5.29 | plansync37 |
|---|---|---|
| light towers standing, minute 4 / 6 / 10 | 10-19 / 18-28 / 30-48 | 2-5 / 7-20 / 18-38 |
| constructors standing, minute 6 / 10 | 20-29 / 34-58 | 16-22 / 18-35 |
| extractors standing, minute 10 | 45-50 | 34-44 |
| metal income, minute 10 | 89-121 | 64-90 |
| energy income, minute 10 | 1,400-2,500 | 1,000-1,600 |
| metal banked, minute 6 | 600-1,100 (one game 2,300) | 1,200-2,000 |
| resurrection bots built by minute 10 | 0.1-0.9k | 1.4-2.3k (0.5-1.2k of them lost) |
| army metal built by minute 10 | 4.7-6.1k | 5.4-7.3k |
| frames ended unfinished | 23-31, 8-13 with no attacker | 27-47, 16-33 with no attacker |

Only the planner leaves frames standing unbuilt for 1.5-5 minutes (converters 105-271 s, solars 83-314 s) and drops
resurrection bots six seconds into their build.

What the plan's own lines say (plansync37, two games): from minute 3-4 three of four seats have light towers as
every one of their ten best rows and the defence weight at its upper bound of 2, yet 2-5 towers stand at minute 4;
the plan reads its hands as enough (6.9 held for 3.9 needed) while those rows wait and metal banks. Before the
first enemy arrives (minute 2-3) the measured attack rate is zero, the defence target is zero and the weight sits at
its lower bound of 0.35; after it, the defence held is 340-785 metal against a target of 3,600-9,600 and one tower a
minute is started of 40-50 offered.

Costs the plan does not see, in the order found:
0. **Closed on the PC (9ecf9100), Mac pending as plansync39:** the measured attack rate read an unwatched window as
   a quiet one, so the defence target was zero until the first raid landed. With the unwatched share read at the
   prior: towers at minute 4 2-4 -> 7-9, finished losses before minute 10 5.6-7.2k -> 3.7-4.3k, kills 3.2k -> 4.0k,
   income at minute 10 unchanged (four games each, no overlap in towers or losses). Page:
   `results/early-game/2026-12-28-4v4-comet-0-vs-barb-hard-the-first-eleven-minutes-towers-bef.md`.
1. The hands a list needs are sized on the rate metal arrives; metal already banked is not counted. Tried and not
   kept: the list's clock is its longest single job (a far extractor's walk, 165 s; an advanced lab at one hand,
   200 s), so the bank changed the count of hands by nothing and four games moved inside the noise. Still open:
   700-3,400 metal banked at minute 6-10 with 31-36 constructors to the release's 34-58 and 44-48 extractor rows
   open a seat.
2. The defence weight is bounded at 2 while the defence held is a tenth of its target: the plan weighs defence as a
   share of spending, the target is a holding. Same question as problem 4 below; his to decide.
3. A tower's row counts the extractor stream it keeps; it leaves out the raid it kills (the release's towers and
   army killed 1.2k more of BARb by minute 10) and the constructors and army that die beside an unguarded spot.

## What is wrong

1. **The front collapses.** In most 8v8s three to five of our eight seats fall under 10 metal/s by minute 20-30 and
   never stand an advanced plant; BARb's seats rarely fall under 11. We lose 2-3 times the metal BARb does. PC 8v8
   (b08f06c0, ours +50): 61k of the 93k metal of finished units lost by minute 20 died on their half of the map.
   Whole game: 674 scout bots, 360 pawns and 108 rovers died, most to their T2 (Sumo, Thud, Grunt). Aircraft: 261
   bombers and 170 fighters lost in the next game (208212ab), 140 and 131 with the bomber's worth bounded by what
   its bombs destroy (7369c7df, one game each); the model still reads 250-520 metal of damage a bomber after
   waves of which none came home. Two more feeds are known and not changed:
   - the scout line on the eco seats' first lab (a named play of his, 10-24): 440 of the 675 scout bots came from
     the two eco seats, about 9k metal, for 0-260 metal killed by minute 20. A question for him, not changed.
   - pawns are ordered for the raid pack's gap after the army target is met (`prodrank ... gap=0 ... armpw ...
     G702`): the gap is the pack wanted less the raiders alive, so it reopens as they die, at their cost, with
     nothing for what the raid takes. The stored record does not condemn pawns (0.69 damage dealt over own health
     in 8,571 deaths, bar 0.53; 0.43 in this game, 0.29 against T2). Not changed.
2. **Plants of many kinds.** 8v8 watch (b469aa20, ours +50): plants took 19-37% of our seats' metal by minute 10,
   BARb's 4-10%; 3.25 kinds a seat against 1.25. b08f06c0, same seed: 15% and 2.00 kinds (BARb 17% and 1.5).
   Unproven until the Mac's +0 games. Mac p33 4v4s: an air plant by minute 15 on 37 of 64 seats.
3. **Rez bots walk to the enemy.** 4v4 Comet against BARb (plansync32 s1): 11 rez bots lost by minute 10 at forward
   fraction 0.47-0.78, 29% of the mobile metal lost; PC 8v8: 57 lost by minute 20 (7.4k metal). Their price counts
   repair of the army at the army gap (`rezlife-stat medic=18912` for a 130-metal bot at minute 6) and a life of
   900 s until the first one dies; the medic rule stations them at the army's front (`ffFront=0.8`). Not changed.
4. **A seat overrun never grows again.** Mac plansync24 against BARb s7, seat 1: held spots 26 -> 0 from minute 6;
   army's share of spending rose 0.28 -> 0.70 and economy's fell to 0.12-0.16 on 5-13 metal/s. Not changed.
   PC 8v8 (7369c7df, seed 2) seat 0: 18 metal/s at minute 10, 44 at 20, energy 565-589 the whole time, no
   construction turret, 23 light towers, 78% of its metal in army. `budget army=0.34/0.61 ... eco=0.16/0.15` on
   17 metal/s while `prodrank ... gap=0 aT=751 aV=938`: the spending share asks for 61% army while the holding
   already stands over its target, and the army it buys dies at the rate it is built (`armyM/min=420`, 4,325
   lost by minute 10). The two readings of the army (a share of spending in `Brain::RawTarget`, a holding in
   `Market::ArmyTarget`) are not reconciled; the multipliers on the share (loss, stance, protect, territory) never
   see the holding. A design question for him before it is changed.
5. **Eco seat.** One eco seat a game in the Mac 8v8s (two in the PC games); none in a 4v4. At +0 it makes 40-87
   metal/s at minute 30, usually among our top two and level with BARb's best seat. PC watch: 51% of its metal in
   build power by minute 20; after a389c498 34%.
6. **No anti-nuke.** 8v8 watch at minute 26: 2 of our 8 seats had one, 6 of BARb's 8. After a389c498: 5 to 7 of 8
   by minute 25 in three PC games.
7. **Unfinished frames removed.** 41 frames across four seats by minute 10 in the 4v4 (`frame-orphan ... done=0.00`).
   Most hold no metal; the stats line counts them at full cost. Not looked into.
8. **The early stall in the one-seat Isthmus economy game is one fault with one signature.** PC seed 2 (208212ab,
   13 metal/s at minute 20) and the Mac's drill (p33 three seeds of four, p36 one of four, 3.8-6.5 metal/s): from
   minute 2-3 the plan holds `tech=armfhp ... running=1 unframed=1 ... crew=0/300`, `open mex=1` never done,
   `plan-price ... RUSH:armlab/armpw=unreachable RUSH:armvp/armflash=unreachable`, and the commander stands at one
   point switching between an extractor 970 away and a wind turbine 650 away (`stuck-com`, `com-job from=` fixed).
   Every land plant reads unreachable, the floating hover platform is the one plant left, no hand frames it, and
   it is released and restarted every tick (`released=1-3`, `starts=2-4`). Where the platform does get framed
   (9.7-12.3 min on the Mac, 5.1-7.8 on the PC) income grows after it. The good games (395-487 at minute 20) stand a
   vehicle plant at 3.2-3.8 min. The Mac's drill also pens the seat with allied extractors (`penned=1`), the PC
   game does not (`penned=0`). This is what makes single economy games unreadable.
   **Cause found (PC, `pn-basechk` now prints the ladder's walk):** with no plant standing the tech proposal's
   ceiling read 0, so every basic lab counted as a tech lab, the cheapest was offered, and with a water unlock the
   floating hover platform stayed on offer after that was closed. A tech row is walked with the whole advanced pool
   behind it, so the plan read `lab@78 armmohox1@91` (an advanced extractor 91 s in, on 21 metal/s) and reached its
   target in 1,000-3,200 s with the platform against 7,500-10,700 without. Every row is scored against that base,
   which flips between the two readings as the platform's task starts and dies, and a vehicle plant 10% built was
   left at `sv=0.32` in one of them. Three more faults sat under it: the pen watch's 48-elmo stillness missed a
   commander pacing a 56-elmo pocket of its own wind turbines; the wall a penned unit names was offered only to
   the old election, never to the plan's hands; and a wall once spared a second after the verdict is never asked
   again. The ladder still has no rung for ground only one lab's constructor reaches (offshore extractors).
   **After 567e7339** (PC, +50, seeds 1-4 twice): 191, 710, 165, 338, 418, 348, 361, 357 metal/s at minute 20
   against 142, 59, 142, 151 before; a land or air plant first in all eight, no hover platform. The second four
   ran with the cut-off seat's first-plant rule removed, which changed no candidate (the naval lead's rule below
   drops the same plants), so they are the same build; the removal is not kept. Page:
   `results/eco-drill/2026-12-28-one-seat-isthmus-economy-game-the-plant-chain-in-the-ladder-.md`.
   **Open, his to decide:** a lone seat on a water map is both cut off from the enemy and the naval lead, and two
   standing rules in `ProposePlant` then offer it only plants that cross water (vehicles for the amphibious
   constructor, hover, air, yard): the bot lab is never a candidate after the first 20 seconds. The one game where
   the commander took the bot lab before the rules applied made 710. Both are orders, not prices.
   **Measured, both rules lifted** (experiment, not kept; four games): 298, 365, 149, 179, bots first in three
   and the floating hover platform back in the fourth. No better than with the rules, so the first plant's kind is
   not what spreads these games; its minute is (0.7 to 4.0).
   The Mac's drill is not this game: its idle allies' extractors pen the start (`penned=1` in every run), which
   no change of ours can open; it is dropped from the Mac queue.
9. **Lanes library on the Mac.** `cpp/src/circuit/SquadNet.inc` includes `<windows.h>` unguarded; the Mac carries
   its own patch.

## Instruments

`tools/seatcounts.py`, `tools/spendsplit.py` (both sides, per seat); `tools/record.py <match>` (deaths by type and
killer); contract checks: share of metal in plants by minute 10, kinds of plant by minute 10, share of metal in
build power by minute 20, no anti-nuke by minute 25.
