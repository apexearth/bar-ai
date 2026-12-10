# The break-in response as model behaviour: design (no games)

Plan: his standing direction this morning, via the Fable session 11-28. Battle Blitz is the test and training ground
for the army model's front line. Blitz has no towers, so where the army stands and how fast it answers a break-in
decide games. The behaviour he wants:
- our army stands where our own ground is thinly covered, against where the enemy could come from;
- a break-in pulls the army there at once.

The rules army has it now as `military/safetynet.as` (`apex_safety_net`, off by default; Fable session, commit
e228d571). The question is how the model comes to do the same. This page is the design, written while engines are
held for his game. It has no results and no reader.

## What exists

**The rules army's net (`safetynet.as`)** works per bearing of the team hull:
- whether their ground can walk in (path from their anchor);
- how much of our army (within 1,000) and our guns reach the hull's edge there.

Their ground groups inside the hull are breaches. A breach is bare when it outweighs what of ours meets it. `apex:
net` logs every 30 s: walkable bearings, open ones, the ones facing them, army at the edge, breaches, bare metal and
bare metal-seconds.

With `apex_safety_net=1` the net also acts:
- a bare breach draws our pools, nearest first, until what is sent beats it by the answer's parity (home pools
  always, attack groups while on our half);
- with no breach, the home pools stand at the hull's edge at the walkable bearings facing them, the least gunned
  first;
- the order is a fight-move the stock task repeats (C++ `SetNetMove`, in rel520's DLL only).

**The model today:**
- **Places:** the force heads pick any of 4,096 cells and a kind.
- **What it sees:** the map planes include our buildings (3), their remembered buildings (8), their ground-weapon
  reach (11), our guns (13), our sight (14), and armed mobile metal by arrival time for theirs (29) and ours (30).
  Our ground's edge, its open bearings and the breaches are not explicit. The model would have to infer the hull and
  the walkable approaches from those planes.
- **Labels:** players' clicks rarely hold at a gap.
- **Events that make a force decide now:**
  - idle at its target (E2, `--force-idle`, in G2);
  - a move near a cluster becomes a fight (E1, `--cluster-fight`, in G2);
  - a new threat to our buildings or builders (`--force-threat`, set mvr-t, not in G2). Its forced answers by minute
    13 were toward the threat .57, forward .23, hold .10, back .07 (366 answers, the serve logs);
  - fire on a force or a new cluster seen (V1/V2; V1 5-6-1, V2 1-11).

**What the offline bars taught (the [contact5m page](2026-11-28-contact5m-offline.md)):** an input alone does not
move the force heads. contact5m saw a defence-coverage plane and its force targets did not change (.210 against C's
.213), because the labels did not reward using it. The break-in behaviour needs labels or a reward that carry it, not
only the new inputs.

## The plan, in three parts

### 1. A teacher first: is the net better, in Blitz, than no net?

- Blitz mirror games, our AI on both sides (never BARb; he says it is too weak in Blitz). Rules army with
  `apex_safety_net=1` against `=0`, sides swapped, 12 paired seeds, lane blitz2 (rel520's DLL).
- Read: W-L; the loss-turn table; `breach_unanswered` (contract) per side; army time between the fronts; seconds
  from a building lost on our half to an armed unit of ours within 1,000 (`objectives_army.py`'s front line); and
  `apex: net` bare metal-seconds.
- The net is the teacher only if it is better on these and not worse at W-L. If it is not, the model has nothing to
  learn from it, and the gym (part 3) carries the behaviour alone.

### 2. Data and inputs

- **Data:** if the teacher holds, record Blitz mirror games with the net on both sides as own-games (like rules-r3:
  replays kept, built into `own-games/blitz-net`). The rules army's force orders, including the net's fight-moves to
  breaches and gaps, become force labels for a fine-tune with the force heads free (the only labels that move them).
  Check first how much of the rules army's force metal the net actually directed (`apex: net-act`). If it is small,
  the labels are mostly the old army's, and the gym must carry it.
- **Inputs:** the Fable session is building the shared map script-side (our ground's edge, the threat edge, ranked
  gaps, a breach list), logging first. When it exists:
  - (a) map planes: the hull edge with its gap rank, and the breach positions with their weight against what meets
    them;
  - (b) candidates for the place head: the ranked gaps and the breaches, as targets the pointer can pick, the step-3
    objective pointer that `todo/armynet-objectives.md` already calls for;
  - (c) an event: a bare breach forces the nearest forces to decide (`--force-threat`, aimed at bare breaches only).
- Until the shared map exists, serve needs no replica of it: the planes above are a stopgap the model already has,
  and the event (c) can run now with `--force-threat`.

### 3. Gym scenario s4: a group enters our ground while the army is away

- **Setup:**
  - ours: a small base (solars, a storage, a lab; metal about 1,500) at the home end, and the army (eight Maces) away
    forward;
  - theirs: a raid (six Maces), scripted (`side.fight`), entering from a flank bearing and fighting its way to our
    buildings.
  - The raid is placed so the army can be back before most of the base falls, if it turns at once.
- **Score:** killed minus lost. Our lost buildings count as lost, so a raid left alone costs the base.
- **Floor:** carry on: the army keeps its forward order.
- **Ceiling:** the nearest forces turn and meet the raid with parity (a fight-move to the breach as it enters).
- **s4b, parity:** the raid outweighs the nearest group, so the ceiling sends the nearest groups together until they
  match it. One group going alone is the trickle floor of s3 again.
- **Checks, as s1-s3:**
  - floor and ceiling apart by several hundred on every eval seed (50001+);
  - the oracle through the heads (every unit a fight kind with the breach as its place, latched once sent);
  - then v0 (contact3m and G2) as the baseline, before the learner sees s4.
- s4 joins the learner's mix with s1-s3 kept in the eval, so a gain on s4 that costs s1-s3 is seen.

## Order of work on Fable's go

1. Finish the Blitz baseline (blitz-g2b: G2 against the rules army, 8 seeds; the seeds already played are kept).
2. The teacher check (part 1), on blitz2.
3. s4: build, floor and ceiling, oracle, v0.
4. If the teacher holds, record the net games (part 2) as training data.

The gym's two arms resume as they were when they stopped (arm one on rel521 at its version; arm two's learner
restarted when memory allows).

<!-- meta {"topic": "armynet", "date": "2026-11-28", "title": "The break-in response as model behaviour: design (no games)", "games": 0, "W": 0, "L": 0, "w": 0, "l": 0, "verdict": "Design only (engines held for his game). The rules army's net (safetynet.as, apex_safety_net) is checked first as a teacher in Blitz mirror games (net on vs off, 12 paired seeds, breach_unanswered, front time, answer time, loss-turn). If it holds, its games become force labels for the force heads (an input alone did not move them, contact5m). The Fable session's shared map becomes planes, pointer candidates (ranked gaps, breaches) and a bare-breach event. Gym s4: a raid enters our ground while the army is away (floor carry on, ceiling the nearest forces meet it with parity; s4b needs several groups), through the same checks as s1-s3."} -->
