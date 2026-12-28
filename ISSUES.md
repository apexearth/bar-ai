# Issues: what is wrong now

Rebuilt 2026-12-26 from a watched online game on v0.5.29 (All That Glitters, our five seats, read to minute 28).
Work goes top to bottom. Each issue has four steps: **cause** (read in the log and the code), **check** (a test in
`tools/contract.py` that fails on the bad behaviour), **fix**, **measured** (12-16 games against v0.5.29). Tick a step
when it is done. Once an issue is measured, delete it here and put the numbers in the commit message.

Fixes go on branch `fixes-0530`, cut from v0.5.29.

## The late economy (v0.5.29)

### 1. Old solars and advanced solars are never reclaimed
- [x] cause  - [x] check  - [x] fix  - [ ] measured

72% of the scans for obsolete generators (99 of 138) refused every one because energy read short. That test wants 1.75x
the energy being asked for, and asked-for energy is far above what is used when metal is the limit. One seat had 36
obsolete generators at minute 24 and could take none. When energy does not read short, a second test counts the
converters' draw as need, so spare energy reads about zero. One seat also ordered 87 more advanced solars from minute
16 to 24 with a fusion standing and the energy bank full.

12-26, 12 games on Supreme Isthmus against v0.5.29: metal income at minute 20 was 568 against 459, and ours was ahead
at minute 28 in 10 of 12. 9.1 old generators stand per seat after a fusion against 14.8. In the two 40-minute games
with the fix, 0-11 stood at minute 30 and 0-2 at minute 38.

### 2. Too few energy converters when energy is spare
- [x] cause  - [x] check  - [x] fix  - [ ] measured

Same wrong reading of spare energy as issue 1. At minute 19.5 one seat had its energy bank 97% full and used 12.2k of
the 15.2k it made, but its spare energy read -2,300. About half of all converter requests were refused for no surplus.

### 3. Nano turrets stand idle while more are ordered
- [x] cause  - [x] check  - [x] fix  - [ ] measured

At the last count 377 of 773 turrets (49%) had been idle for over a minute. Each factory is owed a set number of
turrets whether or not it is working, and that order jumps the queue whatever it is worth: 491 decisions after
minute 20.

### 4. No nano turrets near the old economy, so reclaiming it is slow
- [ ] cause  - [ ] check  - [ ] fix  - [ ] measured

Turrets clear obsolete converters in reach by themselves; generators waited for a constructor (turrets now take those
too, with the fix for issue 1). Reclaim work does not count as work a turret is needed for. Still to measure: how many old generators stand out of
turret reach.

### 5. The economy does not scale: old fusions stay, advanced fusions come late
- [ ] cause  - [ ] check  - [ ] fix  - [ ] measured

Wanted: old fusions and advanced solars replaced by advanced fusions far back in the base, built quickly by flying T2
constructors and the idle turrets. A generator counts as obsolete only below a quarter of the best one's energy per
ground square. A fusion makes 32-44 against an advanced fusion's 108, so it never counts. Still to find: what holds
back the advanced fusion orders and the flying T2 constructors.

### 6. Full metal banks are not spent
- [ ] cause  - [ ] check  - [ ] fix  - [ ] measured

Found while reading the others. At minute 28 every seat's metal and energy banks were full; one made 806 metal/s and
asked for 16. Late factories mostly idle on "no candidate" or on the charge for unit upkeep, which is high even
though the game runs at full speed.

### 7. T1 bombers are still built when T2 is within reach
- [ ] cause  - [ ] check  - [ ] fix  - [ ] measured

Seats with no T2 air plant kept building T1 bombers past minute 20. The plant is refused until the ground is judged
safe, and the exception for upgrading an air plant did not apply even with 15k metal banked; which condition fails is
still to find. A seat with both plants still ordered a few T1 bombers, because a full metal bank lifts the discount on
outdated units. Older entry: [adv-air-plant-never-built](issues/adv-air-plant-never-built.md).

### 8. Hovercraft on maps with no water
- [ ] cause  - [ ] check  - [ ] fix  - [ ] measured

11 of the 39 recent v0.5.29 seat logs ordered a hover plant (map not checked for each), and one seat ordered 28. In the
watched game one seat built it at minute 5, valued mostly for its constructors, still ordered those at minutes 20-24
and never retired the plant. Likely cause: a hovercraft reaches more ground than a bot or vehicle, so ours never count
as already doing its job.

### 9. Nuke silos are spread out
- [x] cause  - [x] check  - [x] fix  - [ ] measured

Silos may already stand edge to edge. Each one picks its own spot in the base without looking for a silo we have, so
one seat's were scattered across thousands of units.

### 10. Far too many constructors
- [x] cause  - [x] check  - [x] fix  - [ ] measured

Three of the five seats ended with 182-204 constructors, the other two with 66 and 16; about ten is typical for a player.
Allies gave at most 8. Two causes. The minimum number of constructors is multiplied by about 6 by the trained
constructor network, whatever build power already stands (one seat had 3x what its income could feed). And a new
constructor was priced at an equal share of the open extractor spots, which never falls to nothing, instead of at what
one more would add.

v0.5.29 has 58 a seat from minute 20 in those 12 games, and 68 with only the fixes for 1 and 2.

The first fix, one 40-minute game: fewer from minute 10 to 20, but extractors at minute 10 fell from 43 to 36 for the
side, and seats still ended with 27-143. Once the army target is met a basic lab is offered nothing but a constructor,
and it was built whatever it was worth: 52 from one lab in five minutes, 16 of the 37 orders logged across the team then
returning less than they cost. Second fix: a constructor pays its own cost, claims spots at the rate our constructors
really do, and the minimum counts unclaimed ground as well as build power. One 40-minute game: 44 extractors at minute
10, and 39-69 constructors a seat at the end (192 for the side against 316), still well over ten. Resurrection bots are
not in these counts; the side had 136 at minute 30 against 91. Not touched yet: the spare
constructors already standing, the extractor-spot count that can still ask for 20-48 on a rich map, and the minimum of
advanced constructors, which asked for up to 22.

How busy they are, from three of these games: the constructors use 24-35% of their build power from minute 10 to 30 and
17-24% after it. 3-8% have no orders; the rest of the loss is walking, 70-79% of ground constructors at any moment from
minute 20. The work done from minute 30 to 40 is what about 12 a seat would do at full use, where 48-70 stand. Turrets
do half or more of all building by then.

Players, 60 recorded games on the same map (2,784 readings): the median player has 4 constructors at minute 10, 6 at 20,
8 at 30 and 11 at 40, or 10 at 100-200 metal/s, with 26% of the ground ones walking. Flying ones are 4% of them at
minute 10, 22% at 30 and 57% at 40; at 400 metal/s and more, 73%.

Next: the price takes a constructor to deliver 60% of its build power, about twice what is measured, and charges nothing
for the traffic a ground one adds. Then why ours walk so much. Flying ones: in the one game with many of them they built
64 metal a minute each against 161 for ground ones, so what they are sent to do needs looking at too.

Measured, 12 games of c2d8fbf2 against v0.5.29 (same map, 40 minutes): the smaller crew costs economy. Constructors ever
built (resurrection bots included) are 37 a seat at minute 20 against 53, and income there is 0.92 of v0.5.29's (90%
range 0.84-1.00), where 812c33f9, the build before the turret, silo and constructor changes, had 1.21. Batch against
batch that is x0.76 (0.64-0.91). By minute 38 it is 1.11 (0.85-1.47), so not told apart from even. More metal lies
unspent at minute 24. Turrets, factories and extractors differ far less than constructors, which points at the crew, but
the three changes were not tested apart. Not proven, not to be released as it stands: the walking comes first.

Why they walk: 29-34% of all constructor time in three games went on jobs the constructor never reached. In the latest,
137 of 746 extractor jobs got a constructor to the spot. Walks were called off for danger 1,394, 1,443 and 1,621 times
in those games; the rest end when the job dies on the way or another job is taken. The danger test was yes or no: any
rise in an extractor road's risk, or live danger at any other site, dropped the job however much of the walk was done.
Now a walk is dropped only when the danger its road has gained costs more than the walk already made (`WalkLetGo`,
`expandfar.as`). Check: "constructor time lost on walks never finished".

Measured, 12 games of 30d51f36 against v0.5.29: no use. Time lost on unfinished walks 0.35 (v0.5.29 0.37), against 0.36
(0.38) in the batch before it; walks called off for danger halved in the one game that was counted, and the time went
elsewhere. Extractors at minute 10 are 37 a side where the batch before had 43. Income at minute 20 is 0.92 of
v0.5.29's again. The smaller crew and this walk rule are both off this branch, kept on `crew-walk-1226`. Open: the
constructor count is as v0.5.29's again until what ends the walks is found.

What holds back the advanced fusion (issue 5), found 12-26: the price asks for it and a second estimate, which plan
reaches the target soonest, turns it down: 171 of 183 disagreements in one game, from the first fusion to past the
fourth. That estimate builds every reactor at one average build power. A fusion is finished before its crew has gathered
(400-900), an advanced one is not (1,200-2,900). Finished reactors of three games, after minute 20: one advanced fusion
196 s, the four fusions of the same energy 248 s; the estimate read the advanced one 45% slower and could not read it
quicker. Now the time is gathering plus work, both learned from the reactors the seat has finished: replayed on those
games it calls the advanced one quicker in about two cases of three. Check: "fusions standing before the first advanced
one". Not yet played.

Second half of issue 5, 12-26: build power is not a fact of the site, it can be bought beside it. Turrets pack tightly,
build the reactor and stay for the next; fusions spread out for less. The estimate never priced an advanced fusion with
the turrets that would build it. In three games a reactor is ordered with a median of 3-10 turrets in reach while the
seat owns 14-31. Tried 10-22 and dropped because fusion still won 51 of 51, but that build capped the reactor at the
learned pace of past fusions after adding the turrets, so they counted for nothing. Turrets near the site were also
added in metal a second (17.5) to build power (200 each). Now each big reactor is priced with the turret count that
finishes it soonest, on top of the learned pace, and turrets a reactor was priced with are not charged twice when
ordered. Log: `apex: ebig` shows seconds, bare seconds and the count (k). Not yet played. Layout still open: a turret
block that grows in one direction with converters on one side and advanced fusions on the other is one good shape.

## 11. The opening army is a few heavy bots instead of many light ones

- [x] Cause. The lab does not build the unit it values most: it draws by value, one ticket a unit whatever the unit
  costs, so a riot bot's ticket spends five fast bots' metal. In 35 opening auctions (minutes 2.5-9, three games) the
  fast bot averages 0.94 of the best value, wins 18, and holds 31% of the tickets. Second: the unit-mix shares pay up to
  2.5 times for the first tank while the few units we have are still spread over separate extractors.
- [x] Check: "opening army bodies per 1000 metal" (24 games before the fix: 7.4-7.8; nine fast bots for 486 is 18.5).
- [x] Fix: the lab builds its best-valued unit (`TUNE_LAB_BEST`); the mix bonus is paid only on the share of the fleet
  not still owed to unguarded sites.
- [ ] Measured.

For comparison, 60 player games on Supreme Isthmus: by minute 5 players who open with bots spend 20% of bot metal on
fast bots (median 8%), half on Thugs and rocket bots, 12% on Centurions. Ours: 33% and 24%. BARb hard: 41% and 15%.

## From the watch game of 12-26 (efb2169f vs v0.5.29, Isthmus 4v4, both +50, Armada; read at minute 30)

Advanced fusions at minute 30: ours 2, 3, 1, 2 a seat, the release none; ours stood 0-1 plain fusions before the first. The
second estimate overruled the price 3 times in 67. One game.

### 12. Our own hands take down working anti-nukes and reactors

- [x] Cause. The rule that clears a ground plant's way out took anything on the lane cheaper than the plant, whether or
  not a unit was held up. It took a seat's only anti-nuke at minute 28, and a teammate's fusion 15 seconds after it was
  finished. It is in v0.5.29.
- [x] Check: "anti-nukes and new reactors we took down ourselves".
- [x] Fix. A building goes only when what is lost (its metal, its output until rebuilt, and for an anti-nuke facing a
  silo all that it alone covers) is under the production the lane is expected to hold up: all of it when the plant is
  jammed, 7% otherwise (13 of 180 door checks found a plant shut).
- [ ] Measured.

### 13. Constructors walk when they should fly

- [ ] At minute 30: 60, 96, 46 and 58 ground constructors a seat, 3 flying ones in all, though every seat has an air
  plant. The need is one count for both kinds and the ground labs fill it first; nothing charges a walker for the time
  it takes to arrive or for the traffic it makes. Same root as issue 10.
- [ ] With enough flying ones, ground ones are worth more as metal. Follows from the same price.

- [x] A cause for 13, 14 and too few transports. In an air plant bombers, fighters and gunships bid in metal a second;
  constructors and transports bid that divided by their own cost, a hundredth and less (a transport 0.02 against a
  bomber's 43). v0.5.29's four seats built 132 bombers, 12 air constructors and no transport. Only an air constructor can
  build the advanced air plant. The best-pick rule of issue 11 made it worse (289 bombers), so it now holds for ground
  plants only. All bids of an air plant are rates now.
- [ ] Measured.

### 14. The advanced air plant comes late, and second advanced ground labs come first

- [ ] One of four seats had one by minute 30. Second advanced bot and vehicle labs were bought for the constructor or
  tank they would make next; the air plant is not credited with constructors that arrive sooner. Perhaps also: once a
  gantry stands, an advanced ground lab is worth more as metal.

### 15. Too few fighters

- [ ] 9-33 basic fighters a seat in 31 minutes, no advanced ones. The fighter want reads their air seen now, which was
  none, so it asked for none.

### 9, again. Silos still stand apart

- [x] The constructor that finished one silo stands on the next one's ground, and the library moves the silo (asked
  edge to edge, placed 80 off) where the constructor could step aside. Needs a library build.
- [x] The library compares the step aside (its share of the build time) with the strip that moving would leave beside a
  neighbour (its share of the footprint), and stays when the step is cheaper. A step is about a second and a silo takes
  minutes. A move of whole slots leaves no strip, so a commander's row of small buildings still goes around it.
  Log line `apex: site-underfoot`. Needs the new DLL.
- [ ] Seen in a game.

### 16. An advanced lab with nothing to build is not sold

Seen on the economy player: the T2 bot lab finished its constructors and stood idle, while its 2,600 metal would nearly
pay for the advanced air plant. Only plants in a lane, walled in with a twin, or in a gantry's way were ever sold.

- [x] An idle plant is priced: its metal, against the energy and build work to raise it again, weighed by the chance it is
  needed again, which falls as its idle time grows. A T2 lab becomes worth selling after about five idle minutes. A plant
  that is our only way to one we do not have yet (the basic air plant, before the advanced one) is kept.
  Log line `apex: plant-idle-sale`. Check: `idle_adv_lab_share`.
- [ ] Measured, and not bought back.

### 17. Four T2 bot labs before a gantry

Watch game 12-26 (1v1, Legion): bot labs at minutes 8, 11, 16 and 19, no gantry by 25 at 550 m/s. The gantry was priced
every time and lost, 4-7 against 10-19. Three faults in the comparison:

- [x] A copy's army output was doubled by the bonus for constructors that build better extractors, with no constructors in
  its price.
- [x] An army metal counted twice for a lab (`TUNE_PLANT_PIPE`) and once for the gantry.
- [x] The gantry's stronger units were compared with the best of every plant, aircraft included: when the advanced air
  plant finished, that part of its worth fell from 106 to 7. Now against ground plants only.
- [ ] Measured: `adv_copies_before_gantry`, `gantry_order_minute`.

### 18. An advanced fusion before any fusion, on a short energy income

Watch game 12-26 (1v1, Carrot Mountains, Legion): the first reactor was an advanced fusion ordered at 13.0 and finished
at 20.1. v0.5.29 finished a fusion at 14.2. Metal was full and energy short for those minutes, the gantry waited on
energy, and at 20 we had 15,600 metal of economy to its 30,900. Caused by the turret pricing of issue 12 (efb2169f): it
timed the reactor with 32 turrets raised first (2,700 s down to 280), but in a stall the hands go to energy before
turrets, and none was ordered from 14 to 19.

- [x] In a stall a reactor is timed with the turrets that stand. The same readings then put the fusion 1,100-1,400 s ahead.
- [ ] Measured: `fusions_before_advanced`, and the first reactor's minute against v0.5.29's.

### 19. Minutes without a new reactor: one builder that cannot walk there ends the build for all

Watch game 12-26 (1v1, 61f55e16, Cortex against Legion, 23 minutes): fusions finished at 14.7 and 21.0 and at no time
between, with metal full and energy short; at 20.5 we made 3,450 energy to 9,280. Reactors were ordered, and six orders
were ended by one builder's failed walk, three with the frame begun and others building it. The spot was then marked
blocked for everyone. Over the game 23 orders ended that way for us (8 with other builders on them) and 16 for v0.5.29.

- [x] A builder whose walk fails leaves the job; the others and the frame keep it (as on a dangerous road, already so).
  It does not join that job again for the minute its failed walk is remembered.
- [x] Why the walk failed: a road of one or two path cells was read as no road. The cells are 128 wide on this map, and
  249 of the game's 254 failed walks (both sides) were one or two cells long. A short road now counts as one.
- [ ] Measured: `shared_builds_dropped`.

### 20. The game freezes when a building finds no site

Online game 12-27 (six of our seats on b5387175, Backstab Basin, tweaked unit stats): five freezes of 0.42-0.70 s and
three of 0.19 s by minute 26, seven of the eight an advanced air plant that found no site; over the game 576 slow frames
ended in a failed site search, 37 s in all, 30 s of it ordinary buildings (two thirds nano turrets). Of 974 failed
searches 664 repeated one by the same seat, for the same building, within 600 elmos and a minute.

A search that fails tests every cell within 1,600. The plant search asked the engine for all friendly units near every
cell, and the whole search ran a second time for the ground under the builder's feet.

- [x] Buildings are read once a search, the task's own tests come before the engine's, the second attempt looks only
  under the builder, and a plant's four facings share the answers they have in common. Old and new were run side by side
  in ten games: one site in about 7,900 differed (a gantry; the old lane test missed buildings at the corners of its circle).
- [x] Forced failures in crowded bases, median and worst: ordinary buildings the builder cannot reach 78 and 217 ms, now
  7 and 17; refused by the engine 67 and 232, now 35 and 112; plants up to 1,046, now up to 101 and 195.
- [ ] Measured in an online game: `frame_freezes`.
- [ ] Why so many searches fail. Of those matched to a builder, flying constructors made 65% on 16% of the orders. They
  are held to the danger from anti-air at the site, so wide anti-air cover may close a whole base to them. `site-fail`
  now says which test refused the cells and who asked.
- [ ] The same failed search is asked again within a minute.
- [ ] A plant tries one site per facing: when that one lies on an exit path, the facing is given up.
- [ ] The lag cut is deep for a small slowdown: at 97-100% game speed all six seats cut their thinking to a half or a
  quarter at times, and builders of the richest seat waited up to 64 s for a job (minutes 34-42).

### 21. A builder orders the same big project again and again where it cannot go

One seat on Supreme Isthmus (24-game batch of b5387175, seed 6) sent an advanced construction sub to an underwater
gantry 281 times in nine minutes, 1,358 elmos from a site it could not reach, and never built it. Each order died at
once (`unreach-safe`, danger 0) and was chosen again 10-30 frames later: no path to a site costs the choice nothing,
and when every nearby site is refused the site probe answers with the refused one. The seat alone lifts "supers
before 4 moho" from about 3.2 to 7.7 a seat, against 1.9 for v0.5.29.

- [ ] A site this builder cannot reach, or that just refused it, is priced at what it returns: nothing until that changes.
- [ ] The remaining gap (3.2 against 1.9): long-range guns make up most of the next two seats' counts, up to 21 orders at one site.
- [ ] Hands sent off frames over 90% done (0.46 against 0.20 per 10k metal): measure whether those frames finish later.

## From the economy watch games of 12-27 (v0.5.30, 1v1 vs an idle opponent, Comet Catcher, Armada)

Runs: `matches/eco/watch-v0530-20261227-140801` (+0: 556 metal/s at minute 20, target 750) and `watch-v0530-b50-*` (+50).

### 22. The advanced lab is started on a tiny income, by one builder, and then dropped

- [ ] +0: chosen at 1:35 on about 10 metal/s. Labs took 3,750 of the 7,275 metal spent on buildings by 7:30; the first
  advanced extractor stood at 11:00.
- [ ] +50: chosen at 1:47 and built by one constructor until 4:36. Offers to help lost to other work. The metal bank was
  full from about 4:00, so the missing resource was build power.
- [ ] At 4:36 the energy-shortage interrupt (`STALL interrupt`, `army.as`) took that one builder off the frame at 49%.
  The lab was finished at about 5:55, after many builders chose it at once.
- [ ] The energy emergency choice (`why=estall`) takes a fusion over a better-valued extractor and does not count how
  long the fusion takes to arrive.
- [ ] The old aircraft plant is never reclaimed after the advanced one stands; the old bot lab goes about 4 minutes late.

### 24. No converters while the metal bank is full, yet reactors keep coming

Run: `matches/eco/watch-v0530-b50-20261227-141126` (+50: 1,151 metal/s and 62,572 energy/s at minute 20).

- [ ] Fixed, not tested: `ProposeConvert` multiplied the yield by `1 - MFullW()`, so a full metal bank priced every converter
  at 0. `MRealizeShare` a few lines below already charges it, so the factor (812c33f9, not in v0.5.29) is gone. The bank
  was full from about 14:00; the last converter finished in minute 14 (capacity 4,870 E/s) and none came after.
- [ ] Reactors were still bought: 9 advanced, 3 cloaked and 6 ordinary fusions finished from minute 15 on, with
  47,000 E/s spare at the end. 47% of all energy made was wasted (5.9M of 12.5M), and 15% of the metal.
- [ ] Behind both: metal was not spent (664 of 1,151 metal/s at minute 20, 45,600 banked). The test builds no army, so a
  real game may fill the bank less. Check there too.

### 25. Fusions ahead of extractor upgrades in team games (v0.5.30 withdrawn for it)

- [ ] The energy emergency choice (`decide.as`, `why=estall`) skips the prices and takes the generator with the most gain per
  second of walking and building. Gain is in the numerator, so a large slow reactor can beat a quick solar, and the metal
  the build waits for is not in its seconds. It made 97 of the candidates' 210 fusion orders before minute 15 and 71 of
  v0.5.29's 177 (Mac Comet 4v4, `tools/fusfirst.py`). The rest come from ordinary pricing: find those too.
- [ ] Built, not tested: in an energy stall the generator is taken only when it is the best-priced want. An extractor's price
  now carries the energy its metal would wait for, so it drops in a real energy shortage and is whole when metal is the
  tighter feed. The soonest-generator pick counts the wait for its metal. The stall interrupt weighs upgrades too.
  Watch for: longer energy stalls in the opening, where extractors are priced far above a solar.
- Ruled out: the turret saving of efb2169f (`RingSave`). Switched off (`trial-noring`, 91380c61), Comet 4v4 +50, 16 games:
  1-4 and 3 at the cap vs v0.5.29, 2-4 and 2 at the cap vs v0.5.30; first fusion about 2 minutes earlier, not later.
- Not explained yet: income at minute 20 is about level with v0.5.29 in these games. The map and team size of the game
  that showed the regression are unknown.

### 23. Repeat this economy test on Beta Lane

- [ ] Once Beta Lane holds all the fixes from this list, run the same test there (+0 and +50) and compare: its planner may
  match build power to the lab better.

## From the code review of the v0.5.30 candidate (b5387175; read, not seen in a game)

None blocks the release. The code stays frozen for its batch; these are for the version after.

- [ ] A failed walk to something we are reclaiming no longer marks the ground, so a builder may pick it again for a minute.
- [ ] An idle gantry can be the best thing to sell and is then refused, so constructors are offered no other sale.
- [ ] The idle sale can take the last ground lab, or one just built. Count `plant-idle-sale` and labs bought back.
- [ ] A lab takes its single best option, so "order nothing" also stops its constructors.
- [ ] A shut-in plant is freed only if all its blockers together are worth less than it; one cheap blocker may be enough.
- [ ] The turret saving of a reactor is held 5 s and applied to another builder's time. Hold the turret count instead.
- [ ] A failed walk marks the ground for every builder of that kind, so others still walking there leave too.
- [ ] `JoinAny` does not ask whether this builder's walk there just failed.
- [ ] Spare energy may read high in a metal shortage, and old generators look disposable.
- [ ] The freeze fix (395f93ed): when a plant finds nothing within 1,600, the second look under the builder covers too
  little ground, or none, for most land plants (a wide footprint is searched in 128-elmo blocks). Round its radius up.
- [ ] Same place: the site first asked for is no longer retried with the plant turned sideways.

## Fixes waiting for proof

[`issues/validation.md`](issues/validation.md) lists earlier fixes no game has proven yet.
`python tools/trial_report.py` reads the online games for the trials.
