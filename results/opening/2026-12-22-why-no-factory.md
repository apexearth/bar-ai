# Why our sides build no factory (12-22, 01:00)

Reported: 13 minutes into a watch game, no factory on either side. v10's one test game (20261221-233937, Comet
Catcher, 20 min) the same: no factory, one mobile unit, 3-4 extractors a side.

New tool: tools/self_check.py (a test game's recording read as a replay; the model run at its own situations and at
players' situations in held-out 1v1s). Scratchpad act_check.py / act_hist.py for the act part. Model v11 snap-0005823.

What the model gets right, at players' situations:
- Which building: of players' commander builds in the first 3 minutes 7.8% are a factory; the model gives a
  factory 4.9% there, and the real choice 36% (321 builds, 10 games).
- When to act (an order in the next 10 frames), with players' own order history: 0.13 / 0.30 / 0.29 at minutes
  0-1 / 1-3 / 3-5, players really 0.09 / 0.34 / 0.32.

What goes wrong in its own games:
- It acts far less: 12-31 actions a minute in minutes 0-5 against players' 47; orders by minute 5: 67 and 134
  against a player median of 1,216.
- The act chance at its own situations is 0.10 / 0.14 / 0.11. Without the order history, at players' situations,
  it is 0.08 / 0.17 / 0.17: the model reads a player's pace from his recent orders. Ours are few, so it expects a
  slow player and stays slow (a loop: few orders -> sparse history -> few orders).
- With few commander builds, the factory (about 1 build in 13) often never comes up; type 240 refused 145 times is
  the wind turbine, which the game blocks on Comet Catcher (not a factory).
- Not fixed by more steps: v9 at 4,800 steps paced the same; the act loss went 0.62 -> 0.53 over three runs.

Mistake on the way: the first act check built moments without their order history (nprev 0) and read the model as
under-calibrated (0.17 vs 0.33); with the history, as training builds them, it is calibrated.

Next: train with thinned histories (part of a moment's earlier orders left out, label kept), so the pace it learns
does not lean on how dense the history is; self_check on every test game to see its own pace move.

## v11's first test game, and what runs now (12-22, 00:55)

v11 snap-0005823 (20261222-004051, Comet Catcher, 20 min): both sides built a factory; 16 and 45 mobile units;
contact (side 0 killed 24, lost 2); actions a minute in minutes 0-5: 9 and 45 (players 47). Far better than
v10's game, one game only.
Then: v11b continues v11's save-0007661 with thinned histories (half the training moments; each earlier order frame
kept with a chance of 0.15-0.7). Still deployed as BARLearned v11. train_watch now runs self_check on every test
game (pace at its own moments and players', first factory, commander builds) into games.jsonl "self_check".

## Correction (12-22, 01:20): two bugs in the check (review)

- self_check read our games through a builders-only view (a timed game_view drops orders of units that build
  nothing), so our army's orders were missing from our history, our "real" pace and our order counts. Now a
  whole-game view, as the training views are.
- The pace bands used 3600 frames a minute (it is 1800): "0-1 / 1-3 / 3-5" were minutes 0-2 / 2-6 / 6-10, in
  self_check and the scratchpad act checks alike. Players and ours were measured the same way, so the comparison
  held; the labels did not.
- first_factory missed factories inserted at a queue's front (cmd 1).
Corrected, v11 snap-0005823 on its own game 20261222-004051:
  players really 0.04 / 0.20 / 0.39 (minutes 0-1 / 1-3 / 3-5), the model at their moments 0.06 / 0.23 / 0.37;
  side 1 really 0.17 / 0.08 / 0.50, the model at its moments 0.16 / 0.11 / 0.43: a player's pace;
  side 0 really 0 / 0 / 0 (APM 9 in minutes 0-5), the model at its moments 0.05 / 0.09 / 0.10: the slow loop.
So "a third of players' pace" above was partly the bug: one side kept a player's pace, the other fell into the
slow loop. The model's own reliance on history (act halves without it, at players' moments) stands; the thinning
stays. Also fixed in the same review: held-out eval no longer thins (opening_eval's Stream), thinning comes before
the 2048-row cut (as the AI keeps its own last 2048), and the watcher's check has a 30-minute timeout.
v11b restarted with these from v11's save-0007661 (no save of the first v11b start was lost).

## v11b's first test game: the thinning hurt the factory (12-22, 02:15)

v11b snap-0005999 (20261222-013823, Comet Catcher, 20 min): side 0 in the slow loop (APM 4, no factory, no mobile
unit); side 1 a factory at 2.2 min, 62 mobile units; no contact.
self_check: of players' commander builds in the first 3 min 8.4% are a factory; v11's save-0007661 (v11b's start)
gives a factory 9.2% there, v11b after 6,000 steps 1.0%. The real choice rose 0.37 -> 0.56 meanwhile.
Thinning every moment hid the player's own earlier factory order from builds that came after it, so training
taught "no factory in the history, and still no factory". The act head is trained only on act-only moments (a
random frame, no order), so those alone need the thinned history.
v11c: from v11's save-0007661 again, thinning only act-only moments. BARLearned v11 put back on save-0007661.
v11b stopped (its saves stay in G:/bar-ai-archive/models/v11b).

## v11c's first test game: the factory sits in a full queue (12-22, 03:30)

v11c snap-0006257 (20261222-023049, Comet Catcher; flags to minute 15): pace near players' (actions a minute
27 / 57 / 75 and 25 / 21 / 51 in minutes 0-5 / 5-10 / 10-20; players 47 / 76 / 67); the model at its own moments
0.13 / 0.20 / 0.14 and 0.10 / 0.18 / 0.14. Both commanders ordered a factory (minutes 3.7 and 0.7, queued), neither
was finished; no mobile units; little contact (3 and 2 killed).
Why (scratchpad com_queue.py, build_dist.py, cell_check.py; held-out 1v1 players):
- The commander's queue: ours 10-40 builds at minutes 1-6, players' median 2 (90th pct 2.5-10).
- Commander builds by minute 6: ours 146 a side, players 30. Median distance from the commander: ours 1,190
  elmos (from the start 2,632), players 146 (148). The commander walks a map-wide queue; a queued factory waits.
- The cell head (which 512-elmo square), at players' commander builds: chance within one cell of the commander
  v9 snap-0004768 0.12 (near random over the map), v11 save-0007661 0.64, v11c snap-0006257 0.78-0.85; at our
  own moments 0.44. Each far draw moves the commander, and the next builds are placed from there.
- The factory's share at players' commander builds moves between saves: 0.092 (v11 save-0007661), 0.017 / 0.014
  (v11c snap-0006257), players 0.063-0.084. The learning rate is constant 3e-4 after warm-up.
So: mostly placement still being learned (improving with every run), the pace loop (thinning act-only moments),
and a factory share that swings from save to save. self_check now reports the queue, build count and distance,
and the cell head's calibration, on every test game.
Next to try: an averaged copy of the weights (EMA) for saves and deploys, which steadies rare choices like the
factory; and a slower learning rate as training goes.
v11d (12-22, ~03:00): from v11c's save-0008291 with an averaged copy of the weights (EMA, decay 0.9995 a step,
about ten minutes) for checks, saves and deploys; training moves the raw weights. Held-out loss at start 29.03,
commander under fire 26.91 (v11c started at 30.02 / 30.16).

## v11d's first test game: factories at once (12-22, 03:40)

v11d snap-0006250 (EMA weights), check 30 min: held-out 27.57 (start 29.03), commander under fire 26.59, first 10
minutes 25.69: the best of every run. Its game 20261222-032544 (Comet Catcher, 20 min):
- First factory orders at 0.15 and 0.27 min (players' median 0.49); factories by minute 5: 2 and 1, by 20: 4 and 1.
- Commander queue at minutes 1-6: 5,5,5,4,4,4 and 2,1,1,2,3,4 (players' median 2). Builds by minute 6: 18 and 39
  (players 30); median distance from the commander 495 and 1,011 elmos (players 145): nearer, still far.
- At players' commander builds: factory 0.070 of the model's chance (players 0.084; v11c's save 0.017); placement
  within one cell of the commander 0.86.
- Contact: side 0 killed 14, lost none. Mobile units 18 and 15 by 20 min (players' 5th percentile 90).
Still off: the early pace (actions a minute in minutes 0-5: 7 and 17, players 47; the model at its own moments
0.04-0.13), buildings left to decay (29 and 35 by 20 min, players' 95th percentile 11), and few units.

## v11d at 60 and 90 minutes (12-22, 04:40)

Checks: 60 min held-out 27.28, commander under fire 25.24, first 10 minutes 25.11 (best); 90 min 27.41 (no
progress, step size halved).
- snap-0012395 (20261222-035432): first factory orders 1.5 and 0.9 min, finished by min 20 one each (side 1's
  by min 10); extractors 2 and 7; mobile units 7 and 29; side 0 killed 9, lost 2. Queue 1-23 and 1-8.
- snap-0017721 (20261222-042433): first factory orders 1.0 and 5.2 min; side 0 two factories, 27 mobile units,
  8 extractors by min 20; side 1 no factory finished, 4 extractors, 1 mobile unit; kills 11 / 6. Left to decay
  14 and 13 (first game 29 and 35; players' 95th pct 11). Queue 0-6.
At players' commander builds: factory 0.076 / 0.056 of the model's chance (players 0.084); near the commander 0.85.
What holds it back now: the commander orders the factory early, then wanders (builds 350-650 elmos away, players
145) so the factory takes minutes to finish or never does; few extractors; one side still slow in minutes 0-5.
Why the factory comes late (scratchpad factory_dropped.py, shift_check.py; snap-0017721, game 20261222-042433):
- From the commander's first factory order to the factory appearing, players (24 commanders, held-out 1v1s) give
  a median of 0 queue-replacing commander orders (8% give any) and the factory appears 0.41 min later. Ours: 96
  replacing orders, the factory after 9.9 min on one side and never on the other.
- The queue-or-replace choice itself is calibrated: shift on commander builds with a non-empty queue, real 0.84 /
  model 0.83 at players' moments, 0.86 / 0.86 at ours; other orders 0.32 / 0.27 and 0.43 / 0.21.
So the commander gives far too many orders while one is pending (guard, move, a wind turbine Comet Catcher
refuses), and the factory, queued behind other builds, is wiped before it is reached. Next: the act chance for a
commander with a queued, unstarted factory, at players' moments and at ours.

## v11d at 150 minutes; extractors (12-22, 05:50)

Checks: 120 min 27.79 (no progress, step x0.25); 150 min 26.90 (best), commander under fire 25.24, first 10
minutes 24.77.
- snap-0022892 (20261222-045346, Canis River): factories 1 each by min 5; extractors 2 and 4 by 20 min (7 and 4
  finished in the flags); mobile units 20 and 4; no contact.
- snap-0027861 (20261222-052524, Comet Catcher): side 0's first factory order at 0.47 min (players' median
  0.49); mobile units 17 and 3 by min 10; side 0 killed 2. Side 1 slow in minutes 0-5 (6 actions a minute).
Extractors (scratchpad mex_fate.py, self_check now reports it): at players' commander builds in the first 3 min
an extractor is 13.3% of them, the model gives 16.0%, so the choice is right. In our games few extractor orders
become extractors by minute 10: 4 -> 1, 17 -> 3, 6 -> 2, 3 -> 1, 39 -> 1, 6 -> 4 (orders -> finished). The
same churn as the factory: orders wiped by later queue-replacing commander orders before they are reached.

## v11d at 210 minutes; who gets the orders (12-22, 06:50)

Checks: 180 min 26.92 (no progress, step x0.125); 210 min 26.48 (best), commander under fire 25.01, first 10
minutes 24.10.
- snap-0032939 (20261222-055350): first factory orders 0.34 and 0.92 min; 2 factories each by min 10; mobile
  units 22 and 7 by min 10; extractors 4 and 0; no contact by min 10.
- snap-0038251 (20261222-062541): 2 and 1 factories; mobile units 67 and 11 by min 20; kills 21 / 11; extractors
  8 and 8. The best game so far.
Orders given while the commander has a build queue, first 6 min (scratchpad busy_com.py, snap-0038251):
players (4,964 such orders): 7.9% go to the commander (model 9.3%), 2.9% to it replacing the queue. Ours (98):
80.6% to the commander (model 83.0%), 24.5% replacing. The model is calibrated at both; ours differ because the
commander is nearly the only unit (players' early orders go to the factory and its constructors). So the churn is
the state, not a wrong choice: no factory yet -> every order goes to the commander -> some replace its queue ->
the factory waits. Each game it gets the factory sooner the loop breaks earlier (snap-0038251).

## v11d at 270 minutes (12-22, 07:40)

Checks: 240 min 26.48 (no progress, step x0.0625); 270 min 26.20 (best), first 10 minutes 23.97.
- snap-0043406 (20261222-065540): first factory orders 0.38 and 3.5 min; mobile units 76 and 32 by min 20; kills
  21 / 4; extractors 2 and 11. Side 0's builds now a median 237 elmos from the commander (players 145).
- snap-0048551 (20261222-072448): first factory orders 0.38 and 0.83 min; factories 2 and 4 by min 20; extractors
  9 and 13; mobile units 9 and 26; kills 10 / 11.
Both sides now order a factory in the first minute in most games; extractors 9-13 (players' 5th pct 15.6).

## v11d at 330 minutes (12-22, 08:40)

Checks: 300 min 26.17, 330 min 26.06 (both best, but under the 1% gain: no progress 2 of 3, step x0.0156). One
more such check ends the run.
- snap-0054016 (to min 15): mobile units 22 and 29, extractors 6 and 9, kills 7 / 9; side 0 no factory by min 5.
- snap-0059663 (20261222-082526, to min 15): side 0 one factory, 15 mobile units; side 1 no factory, its
  commander queue 13-25 builds at minutes 1-4 and 122 builds by min 6 (players 30): the full-queue loop again on
  one side. Kills 8 / 12; extractors 4 and 8.

## v11d's end; v12 starts with the known enemy pooled (12-22, 09:20)

v11d check 360 min: held-out 25.81 (best; v8, BARLearned 0.1, is 25.78), commander under fire 24.55, first 10
minutes 23.89. Stopped there for v12: v11d's model.pt plus the pooled enemy read (results/opening/
2026-12-21-scouting-reaction.md), zero at first. Reviewed (no bugs); torch vs ONNX 5.7e-05 and C++ net_parity
60/60 identical with the part given random weights. v12 at start: held-out 25.87, commander under fire 24.73
(the held-out set was rebuilt, since its cache key follows opening_net.py). BARLearned v11 follows v12's saves.
