# Maps, delivery (1): do power, security and the gap mean something on recorded games? (150 public games)

Plan: the Fable session 11-28 (his direction: the unbuilt maps are the main job; todo/armynet-objectives.md 9a-9c, 10).
Code: `tools/armynet/maps.py` (md5 84a2d94e) and `tools/armynet/maps_check.py` (1b918fbe). No engine.
**Reader memory setting: fix ON, `BARAI_ABSENT=1`.** Loss-turn table: not applicable (public player games, not games
our AI played).

Run: `BARAI_ABSENT=1 python tools/armynet/maps_check.py G:/bar-ai-archive/public-replays/recordings --n 150`.
That's 150 two-team public games of 8 minutes or more, with a winner, drawn at random (seed 1), none skipped. It samples
every 30 s from minute 3, and builds each side's maps from that side's own view. Output:
`runtime/armynet/maps/check-public-150-absent.json`.

## What was built

- **Power:** per 64 x 64 cell, the standing ground dps that can hit it, in metal units (over the game's median dps per
  metal). It counts each armed unit over its weapon range around where it can walk in 5 s on ground its movement class
  can cross, plus remembered enemy buildings until seen gone. Standing dps comes from the weapon list. D-gun shots,
  bomb detonators and footstep weapons are left out: the recorded defs table counted the commander's D-gun as 111,000
  dps.
- **Security of a building cluster:** P / (P + R). P is the least of our power on their easiest ground path from their
  side: the path whose strongest cell is weakest, the cluster's own cells included. R is the army metal they can field:
  the most we saw or remembered in the last 3 minutes, and at least our own.
- **Threat:** their power where seen or remembered, plus their unseen army (believed minus seen). That unseen army is
  spread over ground they could have reached unseen: filled at their speed from their side and from ground unseen
  since, emptied by our sight and radar, and weighed by travel time from their side.
- **Safety and gap:** safety is our power on our ground. The gap is where threat exceeds safety.

## Results

| Check | The maps | Comparison measure (shows the test can see a signal) |
|---|---|---|
| (i) winner scores higher, per game | security: **56%** of 150 | own army metal: 77% |
| (ii) a building of ours in the area killed in the next 60 s | after security fell over 60 s **7.6%** (13,831), flat 6.2%, rose 6.5% | enemy seen within 1,500 now: 21.8%; none seen: 2.8% |
| (ii) same, within distance-to-their-start thirds | security at or below median vs above: front 11.9% vs 11.1%, middle 4.9% vs 4.7%, back 3.2% vs 2.3% | |
| (iii) where the break-in area ranks among our areas (1 = predicted first; chance 0.50) | gap: **0.52**; lowest security 0.44; lowest power 0.39 | nearest their start: 0.66 |

A kill is a building gone before the end with a hit from the other side in its last 30 s. A break-in is a true
enemy armed unit within 600 of our buildings in an area with none there in the two samples before. True positions are
used as the label only: labelled from seen units, every break-in lands where our sight, and so our power, already is.

## Read

1. **The comparison measures work, so the test can see a signal. These maps add little to it.**
   - Security picks the winner 56% of the time (p ~ .16), against army metal's 77%.
   - A fall in security comes before slightly more kills (7.6% vs 6.2%). Within the same distance from their start,
     low security means only slightly more kills (the back third most: 3.2% vs 2.3%).
2. **The gap does not predict where the next break-in lands (0.52).** Break-ins land where our power is high (lowest
   power ranks 0.39, below chance): the front, where both armies are. The unseen-army prior spreads their believed
   army over all unseen reachable ground, so the gap mostly marks ground we cannot see.
3. Not yet run: Blitz games (we have no Blitz recordings; the Mac's Blitz demos can be recorded), and 1v1 apart from
   team games.

## The three variants on the same 150 games (Fable, 11-28)

Code: `maps.py` c23e437a, `maps_check.py` 6704f93c; output `runtime/armynet/maps/check-public-150-variants.json`.
Fix ON, `BARAI_ABSENT=1`. Every area measure is judged within the thirds of our areas by distance to their start.

- **(a) Security as exposure:** the least damage a raid takes on its way to the cluster: our dps times its time in
  each cell at their army's median speed, summed along the cheapest path. Measured against the raid's health (their
  army metal times their mix's health per metal), as D / (D + H).
- **(b) Threat from what we last saw:** each remembered armed enemy unit out of sight, moved along its heading for up
  to 10 s, may be anywhere its speed reaches in the time since (to 3,000), minus what we see now. Units in sight
  count where they stand; remembered buildings stay. Never-seen army is not guessed at.
- **(c) Gap from (b):** threat (b) minus our power, on our ground, summed over each area.
- **(iv) Thinness:** our armed mobile metal that could reach the area within 20 s (straight line at each unit's
  speed).

| Check | Result |
|---|---|
| (i) winner higher | exposure (a) **60.7%**; bottleneck 54.7%; own army metal 76.7% |
| (ii) killed in 60 s, gap (c) above / below its median, front / middle / back third | **15.4 / 7.5%, 7.0 / 3.1%, 3.9 / 1.6%** (the spread-prior gap about the same) |
| (ii) same, exposure (a) low / high | 10.8 / 12.2%, 4.6 / 5.1%, 3.2 / 2.2% |
| (ii) same, our power low / high | 7.6 / 15.4%, 3.2 / 6.4%, 2.5 / 2.9% |
| (ii) baseline, all thirds: enemy seen within 1,500 / none | 21.8 / 2.8% |
| (iii) break-in area's percentile within its third (chance .50) | gap (c) .52, exposure .50, bottleneck .47, our power .44, nearest their start .57 |
| (iv) army metal within 20 s, all area-samples, gap (c) > 0 / = 0 | front 6.8k / 7.6k, middle 3.6k / 4.6k, back 2.4k / 3.6k |
| (iv) same at break-ins, area in the top / bottom third by gap (c) | front 7.3k / 7.6k, middle 4.5k / 3.9k, back 2.9k / 2.2k |

Read:
1. **Exposure is the better security:** it picks the winner 61% of the time against the bottleneck's 55%, still far
   from army metal's 77%. Within thirds, low exposure security does not mean more kills, except slightly at the back.
2. **The gap marks where buildings die within the minute, twice as often above its median in every third.** But a
   plain enemy-seen-within-1,500 does better (8x). Most of that is an enemy already there.
3. **The gap does say where we are thin:** where gap (c) is above zero, 11% (front) to 32% (back) less of our army
   can arrive within 20 s.
4. **No measure says where the next break-in lands.** Within thirds every ranking is near chance; the best is nearest
   their start, at .57.

## Gap (b'): their army counted at the clusters of ours it could have reached (Fable, 11-28)

Code: `maps.py` 791a16a0, `maps_check.py` e423f1f8; output `runtime/armynet/maps/check-public-150-bprime.json`. Fix
ON. Each remembered armed enemy unit (from its last place along its heading for up to 10 s) gives its power to our
clusters it could have reached in the time unseen, split by inverse travel time over its passable ground. Before it
can reach any, it goes to the nearest, scaled by time unseen over the time to get there. Before any enemy army is
seen, an army of our own power is presumed at their start. An area's gap (b') is its clusters' largest threat minus
our power at its buildings. (Model (b) spread each unit evenly over everywhere it could be: the expected threat at a
cell, which in the hold's self-test thinned to no held unit within minutes.)

| Check | Gap (b') | Gap (c), for comparison |
|---|---|---|
| (ii) killed in 60 s above / below its median, front / middle / back | 14.1 / 11.0%, 4.8 / 4.8%, 2.8 / 2.7% | 15.4 / 7.5%, 7.0 / 3.1%, 3.9 / 1.6% |
| (iii) break-in area's percentile within its third | .52 | .52 |
| (iv) army metal within 20 s, all area-samples, gap > 0 / = 0 | **front 6.1k / 7.4k, middle 2.9k / 4.4k, back 1.9k / 3.3k** (gap > 0 in 8-10k of ~57k per third) | 6.8k / 7.6k, 3.6k / 4.6k, 2.4k / 3.6k |

Read: (b') marks thin ground more sharply. Where it is above zero, 17% (front) to 42% (back) less of our army can
arrive within 20 s (gap c: 11-32%), and it is above zero in about a sixth of area-samples, not half. It is no
better at kills (the front only) and no forecast of where they come. That is what the hold needs from it: where we
are thin against what could be coming.

## Our own Battle Blitz games (70, the Mac, 11-29)

The same checks (`maps.py` 791a16a0, `maps_check.py` e423f1f8, `--undecided`, `ARMYNET_DEFS=defs-blitz.json`, fix ON,
`BARAI_ABSENT=1`). They ran on the Mac's own-games recordings of sets 4a, 4b, 5a, 5b, 6, 7, 8 and 9a: 70 games, 58
with a winner; list in `runtime/armynet/maps/check-blitz-70-games.txt`. Both seats are our AI (the model or the
rules army), both on Comet Catcher. Output: `runtime/armynet/maps/check-blitz-70.json`.

| Check | Result |
|---|---|
| (i) winner higher | exposure (a) **60%**, bottleneck 52%; own army metal 95% |
| (ii) killed in 60 s, trouble side / other, front / middle / back | exposure (a) **22.1 / 14.2, 10.3 / 5.6, 3.7 / 2.4%**; gap (c) 20.3 / 15.9, **11.6 / 4.3, 5.6 / 0.5%**; gap (b') 14.0 / 19.0, 8.7 / 7.8, 6.1 / 2.5%; our power low / high 21.8 / 14.5, 9.1 / 6.8, 3.4 / 2.7% |
| (iii) break-in area's percentile within its third | all slightly above chance: gap (c) .56, exposure .56, bottleneck .55, gap (b') .53, nearest their start .57 |
| (iv) army metal within 20 s, gap (c) > 0 / = 0 | 2.6k / 4.7k, 2.6k / 4.4k, 3.5k / 5.4k (but gap (c) > 0 in 45k of 48k front samples) |
| (iv) same, gap (b') > 0 / = 0 | 2.4k / 2.7k, 2.6k / 2.7k, **2.5k / 4.2k** (b' > 0 in 6-9k of ~45k per third) |

Read:
1. **In Blitz the maps carry more than in public games.** Low exposure security means about 1.5x the kills in every
   third. Gap (c) above its median means 2.7x the kills in the middle third and 11x at the back, and it picks the
   winner 60% of the time. No towers, so power is the army, and the army is where the fights are.
2. **Gap (b') is weaker here:** it marks thin ground only in the back third (2.5k vs 4.2k), and at the front it runs
   backwards for kills. Gap (c) is above zero almost everywhere in Blitz (many remembered units nearby), so it ranks
   but does not select.
3. Still no forecast of the break-in area (.53-.57, nearest-start .57).

## Next (proposed, not built)

- **Security as exposure:** the power-time a raid takes on its easiest path (power over the time spent in each cell),
  against the raid's health, rather than the single strongest cell.
- **Threat from where their army was last seen and where it was heading,** rather than spread over all unseen
  ground.
- **Every predictor judged within distance-to-their-start strata,** so the front alone does not pass the test.
