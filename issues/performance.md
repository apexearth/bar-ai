# Performance: what is open

Budget: 0.417 ms per AI per frame at the worst minute (`ai-performance` skill).

## v0.5.01 fails the 16-AI budget; his online seats cost 2-3.5 ms a frame (2026-10-31)

Skill benchmark (Greenest Fields, 8 Apex v0.5.01 vs 8 BARb hard, +100, seed 1, uncapped): 0.718 ms/AI/frame
(min 25, Apex won at 33 min). The same code on the same seed: 0.386 PASS (lost at 30), 0.581, 0.874 (won at 43,
3,474 units). One run cannot carry the verdict: the outcome and the unit curve change run to run.
His 10-31 hosted game (3 seats on his machine, apex_perf off): 2.6 / 3.5 / 3.1 ms per seat per frame at the worst
minute, bldIdle 2-4 s a minute per seat; lag ladder up 19-20 of 33 minutes, up to 65-110 builder sets queued,
election wait median 1.3-9.6 s, worst 200-320 s. Builder AiMakeTask calls run 1,000-2,500 a minute a seat
there against ~170 in the benchmark: the benchmark does not load the AI the way his games do.
- Spikes: LatheSiteRaw is 99% of the >=30 ms AI frames in a won benchmark (gantry, T3 plants, converters, fusions
  in a packed base; ls.raw up to 37.7 ms, ls.find 13 ms, ls.room 21 ms) and the top tag of his spikes.
  PlotSearch did the same (up to 35 ms) and is sliced now. In C++, a failed FindBuildSite (apex: site-fail,
  r=1600) is searched twice (BuilderTask.cpp FindBuildSite, selfClear then 0) and coincides with a third of his
  >=40 ms frames.
- The benchmark runs work releases do not: up.facexit (apex_perf only, 4.7 s a game) and dec.nnrec (apex_nn_record).

## His +100 scav 8v8 fails 4x (2026-10-18)

Solo run (matches/perfsolo/base-s32; 8 Apex vs 8 BARb hard, Comet Catcher Remake, +100, income x2, scav units):
1.771 ms per AI per frame at min 20, 4,537 units; the engine is 75-85% of the late frame. Builder elections are
~55%: hk.maketask.builder 155 s, job:bldIdle 143 s, bld.decide 40,581 decisions at 2.6 ms; elec-slice asks 3-4 ms
a frame for 50-60 constructors a seat, oppFlips ~1,000 a minute on one seat. Fewer cons was tried (a third fewer,
eco not better; deleted 11-04).

Memo census (matches/memocensus-w4, 18 min): 30,293 hits against 41,366 misses -- ownership/position 25,336, empty
or evicted 11,896. A proposer's key carries the asker's cell and hands move between elections. Widening the rows
4 -> 16 gained nothing. The fix is structural: memo the asker-independent part of a proposal (candidate scan, site
search -- pw.cands, prot.loop, plant.lathesite, sense.*) and re-price only the walk per asker on a hit. Biggest
first: want.protect 17.6 s, want.plant 17.6 s, want.sense 13.2 s, want.nano 12.4 s of a 27-min game.

## Smaller open items (2026-10-01 .. 10-18)

- Every allied seat walks the same enemy registry in FoeMemStep (~0.45 ms a tick, 1,500 enemies); sharing it
  within an ally team is the next large cut.
- Benchmarks here read machine stalls as AI cost: read the C++ job rows before believing a FAIL.
- `sync_cpp.py pull` finds no merge base between barbarian-apex and apex/barbarian since the 10-16 restore, and
  0003-cumulative.patch is stale.
- The lag ladder starves builders when the sim trails the asked speed (10-03, `tournaments/cadence-fast2`): at
  --speed 5 the slice falls 8000 -> 417 us, worst builder wait 70-150 s. Benchmarks pass apex_lag_speed=0.
  His call: a watched game at 10-20x the machine cannot hold reads as host lag the same way.
- Judge memo changes on a 1v1 battery, not eco-only: a global memo refresh cap starved the nano proposer
  (10-01) and only a fight showed it.

## The planner's share on the beta (12-27, Mac, 4v4 Comet against BARb hard, 25 minutes)

Read from a batch game (brj48 seed 4, four games running at once, so the worst calls are the machine's as much as
ours): 0.84 ms per AI per frame at the worst minute, 2.0x over the 16-AI share; sections over the run: plannerpush
69 s of about 110 s, pn.mex 21 s (136 us a spot), pn.scale 17 s, pn.ask 15 s, et.ladder 13 s, pn.prune 9 s (5 ms a
call, unsliced). A planner round takes 2.3-5.3 s against its 2 s tick, so the 3 ms slice every 10 frames is always
full: the planner costs a flat ~0.3 ms a frame a seat by design.

Per-line profile, one game alone (brj51, apex_asprof=4, shares not milliseconds): PlannerPush 58% of AiFrame.
Inside it: pricing each project by a ladder walk (PnPriceOne -> PnEta -> EtaWithN) 15%, of which LadderRun 10%
(about 14 distinct walks a round a seat, already cached per snapshot); PnMex 15%; the asks (PnAskOne/PnAskItem ->
ProposeStep) 10%; ValueOf 9% over 250k calls; PnPick and PnBest 7% each; PnMexGuards 7% at ~4 ms a call;
PlannerAssign 7%. No single line is over 1.3%.

One game alone on the Mac, seed 4, per AI per frame at the worst minute (budget 0.417):

| build | ms | planner ms over the game | round |
|---|---|---|---|
| before (brj44) | 0.712 | | 2.7 s |
| phase-0 block in steps, the extractor-guard pass one extractor a step (fb7ae549, merged) | 0.587 | 56,366 | 3.2 s |
| + slice 1 ms for 3 ms (9a37b7ad, `brain-exp-slice1k`) | 0.474 | 22,832 | 9.8 s |

**The slice cannot be the lever.** With rounds at ~10 s the same build went 0 of 4 against BARb hard (extractors at
minute 12 20.3 against 30.5, income at minute 24 143): four games at once stretch a wall-clock slice further, and a
plan that old over-starts and leaves hands idle. Not merged; the lag-ladder thinning in the same commit would do the
same to a lagging host. The round has to stay near 3 s, so the cost has to come out of the work a round does: about
30 ms a seat (extractor spots 8.5, pricing by ladder 8.3, asks 6.1, prune 4.3, release 2.2).

Tried and inert: the ladder's tail memo in two stores (`brain-exp-perf2`), et.ladder 4,471 ms against 4,397.

The spending shares and the enemy's mean gun reach read once a frame (922d87dc, merged): script time in the profile
fell (TargetShare 2,812 -> 666 ms, PnFoeReach 3,372 -> 30, PnFrontBldStakeAt 3,743 -> 392), the lone game did not:
0.633 (brj63), rounds 2.7 s, plannerpush 56,419 ms. The slice is always full, so cheaper work only shortens the
round; the frame cost moves only when the slice shrinks, and the slice may shrink only as far as the round stays
near 3 s. A round is about 26 ms a seat: extractor spots 7.3 (72 visits at 101 us), pricing 7.2 (about 54 ladder
runs at 103 us), asks 5.3, the census block 3.7, release 1.9. Outside the planner the next block is a hand going
idle (PlannerAssign 1.2 ms a call, PnBest scoring nearly every project for it).

Target (his 12-27): the planner build beats the non-planner release on frame time. `brain-exp-perf5` (the guns'
share of a site's cover kept until the gun field is rebuilt, a factory's product drain read once, ladder runs by
kind on the pn-round line) is merged: the lone game read 0.573 (brj65) and 0.494 on brain 35be8af4 (brj71, worst
minute 20; plannerpush 51,407 ms, pn.mex 16,474, pn.scale 14,420, pn.ask 10,368, et.ladder 11,116, pn.prune 4,453).
The release's only figure is 0.533 from a 37-minute game on another seed; the same lone game for v0.5.29 is queued.
In trial, not measured: `brain-exp-perf6` (0046020e), an election skips a start whose score with nothing held back
cannot beat the best found (PnScoreRaw was 296k calls and a tenth of script time in the brj62 profile).

After the planner the next block is a builder going idle: PlannerAssign 1.2-1.6 ms a call, then the old election
for a hand the plan gave nothing (job:bldIdle 5-8 s a game, growing 7-9x with constructors).

**The learned army is a separate cost and the larger one in his games** (BAR Learned session, 12-28): each look
reads the whole 45 MB network, and seats thinking at once push the game's data out of the processor's cache: 2
threads 1.1x slower, 4 about 1.35x, 6 about 1.8x, 10 up to 12.6x. The library in the beta lane has no limit on seats
thinking at once. A library with the limit (3 at once on the PC) and a split network is staged in lane `unlock`
only; it has not run inside Apex, and none of the Mac figures above include the learned army (it does not run there).

**Trial `brain-exp-perf7` (3c65d9e2, on perf6, brj76 queued):** a planner round longer than its 2 s tick started the
frame the last one ended, so the planner took its whole 3 ms slice of every tenth frame all game (51 s of
plannerpush in brj71, 0.29 of the 0.49 ms). The next round now starts no sooner than twice the last round's length
after that round began. Prices are published half as often late in the game: strength is checked after frame time.

**Like for like against the release (12-28, Mac, alone, seed 4 against BARb hard, 25 minutes):** v0.5.29 0.306 ms
per AI per frame at its worst minute, PASS; brain 35be8af4 0.494 (brj71); `brain-exp-perf6` 0.508 (brj74). All AIs'
milliseconds per game-minute: v0.5.29 1,080 at minute 10 rising to 2,205 at minute 24; the planner build is flat at
3,000-3,500 from minute 10, the planner's always-full slice. Off the planner the beta is cheaper than the release
(builder elections 5.4 s to its 13.7 s, `bld.decide` 4.2 s to 10.9 s), so the whole gap is `up.plannerpush`, 53 s:
to match the release the planner has to fall from about 0.30 to about 0.10 ms a frame. perf6's skip fires on
61-76% of the starts asked and saved about 1 s of 100: not merged on its own.

**brj76 (`brain-exp-perf7`, 3c65d9e2):** 0.451 at the worst minute (25), FAIL 1.1x. `up.plannerpush` 30.4 s from
53.4 s, every planner section about halved; all AIs' milliseconds per game-minute 2,226 at minute 10 and 3,168 at
minute 24 (v0.5.29 1,080 and 2,205). Strength check against BARb hard, 25 minutes, four seeds: ahead 1 of 4,
minute-24 income 1,518 to 2,185 (brj70 2 of 4, 2,494 to 2,191; one seat-set fell to 59). Four games do not settle
it on this machine's spread, but with the 1 ms slice's losses it is the second reading that prices published less
often cost strength. Not merged: the planner's time has to come out of the work a round does, not its rate.
What a round's 30 s is made of (brj62 profile, inclusive): asking the proposers 6.5, pricing projects 6.3 (nearly
all ladder walks, already kept per round), extractor spots 5.6, the leave test's election per working hand 4.6,
extractor guards 2.9.

**Profile of brain (brj78, `matches/mac-asprof/asprof-brj78.txt` on the PC):** the planner's rounds are 28.2 s of
70.3 s (41 s of that total is the profiler's own callbacks, so self times per line are not usable). Inclusive:
extractor spots 6.9, asking the proposers 6.3, pricing 5.8, the leave test 3.3, extractor guards 2.1. No single
function holds the time; it is the number of script lines a round runs. Halving it needs a round that reprices only
what changed, which is a redesign of the round, not a cut.

**After the 12-28 merge (brj90 = brain 4115d24c, same lone game):** 0.588 ms at the worst minute (minute 24; the
time climbs steadily from 0.435 at minute 9, no spike), plannerpush 55.6 s. Sections, totalMs, brj71 / brj74 /
brj90: ladder 11,116 / 13,304 / 13,211; pricing 14,420 / 16,574 / 16,627; extractor spots 16,474 / 17,749 /
14,498; asking 10,368 / 10,710 / 11,499; prune 4,453 / 4,808 / 6,275. brj74 was one commit off brj71, so two lone
games of near-identical builds differ by as much as brj90 does from brj71 in every section but prune.
`brain-exp-allyrung` (9d7fd9f4, brj91 running) groups the tech pool's team rungs by yield. Against BARb hard x4 the
merged build is ahead 2 of 4, minute-24 income 2,333 to 1,858 (brj70 2 of 4, 2,494 to 2,191).

**The planner fills its slice (brj90-93):** plannerpush is 54-56 s over 174,687 calls in every lone game, which is
3 ms every tenth frame per AI. A round takes 2.4-3.1 s from minute 5 against the 2 s tick, so a cheaper section
buys more rounds, not less time, until a round fits the tick. Merged, no decision change: the tail memo's one-sum
compare (brj92, ladder 102 to 98 us a call) and the per-spot arrival cache (brj93, extractor spots 88 to 72 us a
call, 5-15% more rounds a seat). Not merged: team rungs grouped by yield (brj91, no section moved).
**A round resting as long as it worked, on eight games (brj94, `brain-exp-rest` 8b06acee): not merged.**
plannerpush 30.9 s, worst minute 0.511, rounds per seat 226-376 against 451-616, a round every 4.6 s at minute
5-10 and 8.2 s at minute 20-25. Against v0.5.29 x4, seeds 1-8: ahead 3 of 8, minute-24 income 3,054 to 5,850
(0.52; brj88 on the same seeds 3,816 to 5,584, 0.68), two games collapsing to 116 and 73. Fewer rounds cost
strength on eight games as they did on four; the time has to come out of what a round does.
**brj95 (guard stop share once a frame, merged):** extractor spots 72 to 56 us a call (88 before the arrival
cache), plannerpush level at 55.1 s. Worst minute 0.666, and not from the planner: the game ran bigger (1,206
units at minute 22 against 1,129) and the builder side grew with it, job:bldIdle 6.6 s (4.4), hk.maketask.builder
6.3 (4.4), bld.decide 4.7 (3.1). A lone seed-4 game does not resolve 0.05 ms between builds; judge a trim by its
section's time per call, and the verdict by ms per AI per unit. The builder sections are the other half of the gap.
**Profile of brain after the trims (brj96, `matches/mac-asprof/asprof-brj96.txt` on the PC):** 64.1 s sampled, 35.6
of it the profiler. Planner rounds 27.2 inclusive: ladder walks behind pricing and asking 7.3 (`EtaWithN`), asking
5.8, extractor spots 4.9 (6.9 in brj78), the leave test 3.2, cover reads 3.1. Builder elections 9.6 (12.4 in
brj78), of it scoring every project per hand 4.5 over 197k scores. Lines with real self time are engine calls:
the factory exit path check 0.85 s over 1,396 calls (0.6 ms each), the enemy anchor read 0.29, the reclaim scan
0.21, reach slack 0.20, the team army sum 0.25. No script line is worth a tenth of the gap; the ladder walk is
the largest single piece of a round.
**brj97 (the walk reads each rung's lathe record and buildability once, merged):** ladder 100 to 71 us a call,
pricing 88 to 66, plannerpush 52.0 s (55.1), the first game under the slice's 54-56: a round is 1.22 s in minutes
0-5 and 1.92 in 5-10, inside the tick, then 2.5-3.1. Rounds per seat 721/571/451/556. Worst minute 0.570 at
1,280 units (brj95 0.666 at 1,206).
