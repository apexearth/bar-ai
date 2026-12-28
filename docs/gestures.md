# One decision, one gesture (design, 12-21)

## Why

A player's click is one choice; the recordings hold it as many order rows. The order audit (G:/bar-ai-archive/
audits/2026-12-21-order-audit.md) and gesture_shape (40 whole games, chosen rows only) found:

- Gestures (one team, same frame, command and modifiers): 39.5% one row; 21.1% several units to the same point;
  30.4% several units each to its own point (moves, fights, patrols: the formation a player drags); 1.3% one
  builder given a line or grid of buildings; 1.9% several builders given builds at once.
- Formation moves: median 6 units (p90 21). Points on an evenly spaced straight segment within 32 elmos RMS in
  82% (median 6, p90 92 elmos).
- Today each row with different params is its own decision, and the AI gives one per decision every 10 frames:
  a 20-unit formation takes 7 s, and the model is trained to move one unit at a time.

## Change

1. **The example is the gesture.** Game.decisions groups rows by (frame, team, command, modifiers), not by
   params. sel = every unit in it (the group part already draws several units).
2. **A gesture's place is a segment.** P0 = the place part as now (cell -> fine -> finer), the slot of the
   first unit along the segment. New part **span**: P1 - P0 in 32 directions x 16 lengths (log-spaced, 16 to
   8192 elmos) + "none" (one point, or all at the same point): 513 classes, drawn after finer, given P0.
   Label: the principal axis of the points, its two ends (P0 the end nearer the units' centre... see open
   question 1), quantized.
3. **In play the writer lays the units along the segment**, evenly spaced, in the order of their projection on
   it (the nearest assignment that does not cross), each its own order with the drawn command and modifiers, in
   one step. That is what the player's formation tool does; it chooses nothing (who goes and where the line is
   are the model's).
4. **Builds:** a gesture of one builder with several builds keeps the segment (line: shift; grid: shift+alt);
   the writer fills it at the building's footprint spacing as BAR's line/grid build does. Several builders in one
   build gesture: the same build given to each (BAR splits the line among them). Footprint from unit stats.
5. **More than one gesture per step.** After a gesture, the model decides again on the updated history, up to 4
   per step. Training adds "again" examples: after each gesture, act = another gesture by the team within the
   same 10 frames. Players: 196k gestures, 59k in a window that already had one (audit).
6. History tokens become one per gesture (its first row, with its unit count), so one formation does not fill
   the 24 history slots.

## Checks

- Python: decode the labels back to rows and measure how close they are to the players' rows (place error per
  unit, share within 32 elmos) before training.
- C++: net_parity cases for span; the writer's placement checked against the Python decode on the same draw.
- Games: the player check's order counts become gesture counts on both sides.

## Open questions

1. Which end is P0 (the label must be a function of the rows): the end nearer the selected units' centre.
2. Curved drags (the 18% beyond 32 elmos): left as straight lines for now; measure what they are.

## After review (agent, 12-21)

- **P0 = the segment's centre** for formations (what a one-point move already labels); direction folded to 180
  degrees. For builds P0 = the first building in queue order (the queue runs from the press point).
- **The group (with) is drawn before the span**, and the span part sees the group's count and centre; one unit
  forces "none".
- **The segment is its extent, not its spacing** (some ordered units are outside the tokens).
- **Shapes that are not a segment** (curved drags, area-mex circles, blueprints with several building types,
  build-split subsets) are labelled span = -1 (no loss), never "none", and counted.
- **Gesture key**: (frame, team, command, modifiers, params form, inner command for inserts).
- **Placement copies BAR exactly**: customformations2 spaces nodes evenly along the line, ends included, and
  assigns units by minimum total distance (Hungarian) up to 20 units, above that by projection with crossing
  swaps; with shift, from each unit's last queued position. Line/grid builds follow the engine's
  GetBuildPositions (major-axis steps of footprint + 2 x spacing x 8); **build spacing is the player's own
  setting, so it is a model part** (labelled from the rows, 0..16). Several builders get the whole line unless
  the build-split modifier is used (a drawn bit).
- **Span head factored**: direction (16 folded bins for formations, 32 for builds), then length (log bins), given
  direction and count; measure per-unit spacing vs total length and angle vs the approach first.
- **"Again" examples** on the same 10-frame grid as the act moments; in C++ the next decision of a step adds the
  drawn gesture to history itself, with an explicit gesture id; the history token is the gesture's label.

Order: (1) shape measures with the fixed key, (2) Python decode with BAR's algorithms against recorded rows,
(3) C++ writer port with parity, (4) examples, (5) heads, (6) "again" + step loop, (7) duel smoke. Each step is
measured before the next.

## Step 1 measured (40 whole games, chosen rows, fixed key; scratchpad gesture_stats.py)

| gesture shape | share |
|---|---|
| one row | 39.5% |
| several units, each its own point, on an evenly spaced segment (RMS <= 32 elmos) | 24.9% |
| several units, one point | 23.2% |
| several units' points, not a segment | 5.6% |
| several rows, no points (targets, states) | 5.1% |
| one builder, builds on a segment / not a segment / several builders | 0.6% / 0.6% / 0.5% |

- Gestures per team per 10-frame window: 1 68.6%, 2 24.5%, 3 4.1%, 4 1.1%, more 1.7%. Four per step covers 98.3%.
- Formation direction: 3.97 bits absolute, 3.97 relative to the approach (16 bins; flat). **Absolute** (simpler).
- Length given unit count: total 3.60 bits, per unit 3.50 bits. **Per-unit spacing** (slightly lower).

## Step 2 measured (20 whole games, 15.7k formation gestures; scratchpad decode_check.py)

Coded as centre + direction (folded) + spacing per unit, decoded as customformations2 does:
- **The line**: the decoded spots match the player's spots (matched as a set) within 32 elmos for 97% of units,
  median 5 elmos (shift or not). Straight lines with even spacing reproduce the drags.
- **Which unit takes which spot** differs from the recording for most units (from where each unit stood when the
  order was given: 22% exact without shift, 45% with; the widget measures shifted orders from the queue's end,
  not done here). This does not change the gesture: same spots, units swapped.
- Bin cost, unit error median (no shift): exact 12.7, dir16 + 2 steps per doubling 21.0, dir32 + 4 per doubling
  17.1, **dir64 + 8 per doubling 15.2**. Chosen: 64 folded directions, spacing 4 to 4096 elmos at 8 steps per
  doubling (80 classes).

## Built (12-21 evening)

- Steps 2-5 done: examples group rows into gestures (examples.gesture_key) and label the line (gap, dir, sn); the
  history holds one token per gesture (examples.history_gestures; count and spread in the token's last two
  columns); the model draws gap, dir, sn after the group; tools/gesture.py and native/src/line.cpp lay the line out
  (writer.cpp sends each unit its spot, or the whole build line, the items after the first with shift).
- Checks: C++ tokens = Python on 480 whole-game cases; C++ decisions = Python on 60 cases with 51 lines laid out
  (an untrained test model). Decision time on one CPU thread: encode 24 ms + heads 31 ms (up to 3 more heads runs).
- **Deferred: several gestures per step.** The worker would have to rebuild the history between draws. With one
  gesture now moving a whole group, a second gesture in the same third of a second waits one step; 31% of players'
  busy windows have two or more. Revisit after a game shows whether it matters.

## Review of the build (agent, 12-21 16:05) and fixes

- **Build lines lost 38% of their buildings in the engine** (decoded spacing a little short of the player's; the
  engine drops a queued build overlapping one before it). Build lines are now coded as BAR lays them: whole
  16-elmo steps on the major axis (examples.build_gap_of), the other axis following the direction on the build
  grid (gesture.build_line, line.cpp). A build line is labelled only if that decode gives back every building
  within 16 elmos (snakes and two-wide blocks are not lines). Check (10 games, the reviewer's overlap simulation):
  369 of 427 build gestures labelled, 0 of 2,044 decoded items dropped (was 961 of 2,508).
- A formation's place is the centre of its fitted segment (was the middle of its points' box: off 2.7 elmos
  median, p90 17).
- Line labels only for moves, fights and patrols (what the AI can draw them for) and builds; non-build inserts no
  longer get a place (their params are a queue position); line losses only where a unit was selected.
- The writer's build-line rows carry the gesture's modifiers, so a line stays one gesture in the AI's history; the
  items after the first get shift and lose alt.
- Not changed: formations use least-distance assignment at every size (BAR switches to a faster method above 20
  units; this places units at least as well and chooses nothing); no gesture id yet (needed only with several
  gestures per step).
- C++ = Python on 120 decision cases (104 lines, 18 of them build lines).
