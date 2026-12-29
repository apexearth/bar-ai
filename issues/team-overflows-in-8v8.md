# Every seat overflows in an 8v8; too little build power; the back ground is unused

Reported 12-29 from an 8v8 on Baryon Tar Lake (+40). Read from that game's logs and stats rows.

By minute 42 the side lost 154.9k of 2.91M metal made (5.3%); in minutes 40-42 it lost 894 m/s of 3,730 made. Loss
starts at minute 37-38: before that a full bank spilled to teammates who spent it. Income minus spend at minute 42:
economy seat t1 248 (income 260, spends 12), second economy seat t4 423 (income 827), t2 113, t6 100, others ~0.
Energy is not the limit. Gantries on six seats from minute 26-30 (607k of T3 ordered); none on t1 or t4.

## Causes found

1. The economy seat in the back corner never built a plant (zero for 42 minutes; 204k made, 25k spent). `LandLocked`
   (want_plant.as:1566) read the seat as cut off as soon as one T1 land line could not reach the enemy (hovers could
   not leave the corner; bots could), and the first-plant choice then drops everything but a water plant or a hover
   lab. Fixed in this commit: cut off means no walking line reaches. Unproven until a seat on such a start is run.
2. Half the construction turrets decided are never built: the batch opens its extra requests with no builder
   (execute.as:1401, :1452), they are netted off the next batch as if bought (:1340) and expire (`latency <nano>
   dropped=300 workers=0`): expired/built t0 107/98, t3 145/72, t4 85/69, t6 121/98, t7 116/187. To do: the winning
   hand keeps the batch as its own queue, as the reclaim chain does.
3. Planner projects stand without a crew (t4 at minute 41: running 108, crewless 93) and their bills are taken off
   the bank, which is why the planner reads bank 0 with thousands stored. Cause not traced.
4. Under lag the unit-upkeep price makes labs order nothing (`facqueue idle ... unit-upkeep` 17-45 times a seat
   after minute 36) and drops constructor candidates, while metal spills. This is the frame-time protection working
   against the spend; at a full bank the skipped order saves no metal. Needs a ruling.
5. The second economy seat stopped being one at minute 24 (its target is a third of the first's) and built no
   gantry; `lathe-site` returns no room in 44-95% of its lines. Not traced.

Contract: `side metal spilled, whole game`; `seat with no factory at minute 5`. Drafted, not added: bank full while
pulling under income; turret requests expired with no builder.

Wind turbines still standing at minute 60 (reported 12-29): all on the economy seat without a plant. It placed 30
and lost 2; its reclaim pass priced 37 old generators every minute (`reclobs gen=48/37/37/37 best=corsolar:2.56`)
with no hands to send (`handBP=0`). The other seven seats had cleared theirs (placed = gone on each). Same cause as 1.

Turret batches (cause 2), changed: the hand that opens a batch takes its unmanned requests in turn while the bank
pays for the next (`NbNext`, `apex: nano-chain`). One PC game (4v4 Comet s2, 26 min) against the same seed before:
turrets finished 81 vs 38, requests expired unmanned 2 vs 7 (contract 0.03 vs 0.12). To measure on an 8v8: metal
spilled, turrets, frame time.

## Reading, a live 8v8 with the turret chain (beta lane, minute 30-45)

- Turrets standing by seat at minute 42: 98, 35, 16, 60, 126, 106, 108, 188, against 23 on a seat at minute 60 of
  the 8v8 before the chain. Mac 8v8 Isthmus (2 games): 85.6 a seat at minute 40 against 40-49, ahead 2/2 against
  0/2. Pull is close to income on five of eight seats now; banks still sit at storage.
- The seat still wasting most (income 553, pull 20-74): 57 advanced air constructors, one basic one, and the plan's
  top rows are a radar, light guns and construction turrets, which an advanced air constructor cannot build
  (`pn-topskip ... by=armaca can=0`, 12-13 times each). 44 of the 53 advanced hands assist the lab (`job22`) to
  make more of themselves (`advGap=154`), and the basic air plant drops its constructor as `conidle`.
- Cause 6: `ConStandsIdle` asked for the basic pool counted idle advanced hands of the same kind (air or ground),
  so one idle advanced constructor stopped every basic one, on every seat (`:conidle` 24-49 times a seat). An idle
  hand answers the need for another only if it can build what the other would. Changed: each pool counts its own
  tier. Not yet run.
- Cause 4 seen again: at lag 0.23-0.55 (sim speed 0.92-0.99) every factory ask is charged, and 3 to 8 of 9 to 13
  asks a minute end in no order.
