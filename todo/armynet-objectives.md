# Army model: objectives, a floor, and a fast instrument (11-27)

Approved by him 11-27. Replaces the self-play rounds in `todo/armynet-self-play.md` as the current
army-model plan. Led by the session named Fable; built by the army-model session.

## TOP PRIORITY (11-29, his): the model reads the economy

The bridge's economy line alone does nothing for the model; the model is retrained with the economy as inputs.
Ahead of the rule arms, the override read and the s5 write-ups.

1. **Inputs**, per side each second, as 10-s means (the bridge's B line): metal income, pull, stored, storage; energy
   income, pull, stored; army spend per second; and our large builds in flight (every factory plus the 6 costliest
   other builds; kind lab / gantry / energy / other, position, cost, share built). Everything is scaled by metal
   income (pull/income, stored/storage, army spend/income, energy per metal of income, a build's remaining cost over
   income), with log income as the one size term, so the inputs carry across game sizes. Model side: scalars widened
   (economy terms, per-kind build totals), plus two map layers (a build's remaining cost over income at its cell,
   and its share built).
   - First version drops energy storage and metal/energy expense: the bridge does not send them (the next needed
     DLL build adds them). Pull is used on both sides.
   - Ordered-not-started builds are dropped too (replay side needs the build orders matched to nanoframes); serve
     reads only L lines with built > 0.
2. **Data:** the demo files hold only end-of-game team stats, so the economy comes from playing each replay back.
   The recorder widget writes an `R` line per team per second (`GetTeamResources`: current, storage, pull, income,
   expense, for metal and energy) into an eco sidecar beside the existing recording. Builds in flight come from the
   unit samples already recorded (build progress, def, position), so the existing .npz files stay as they are. The
   set is G2's: 1338 public + 96 replay-orders games. Validated first on `matches/mvr-econ-smoke-s1` (its demo plus
   the bridge's B/L lines in the serve log): error per field, replay-derived vs bridge.
3. **Model:** G2's architecture plus the new inputs, loaded from G2 (enemy1-absent, 2c0819b4) with the new weights
   zero (`load_widened`), shown to give byte-identical orders on fed decisions, then trained (G2's recipe: 10k
   steps, `BARAI_ABSENT=1`, same game split).
4. **Judge:** head-to-head vs plain G2, 16 seeds on both seatings, against the mirror's same seat; plus a probe: the
   same state with and without a lab under construction, and whether the order distribution moves toward home.

## History inputs (11-30, Fable's order; plan before any training)

His 11-30 direction: the model needs to know how the game has been going, short and long, and not only what it
can see now. Today it sees health 5 s back, losses and hits 10 s back, enemy sightings for 5 minutes and a 10-s
economy mean. Three blocks are added, each computed by ONE function from a per-second series, used by both the
replay builder and serve. parity.py proves both sides give the same numbers.

**The per-second series** (one row per side per second; live from serve's own parse of each state, replay from
the recording's 1-s samples):

| # | quantity | live source | replay source |
|---|---|---|---|
| 1 | our mobile army metal lost | K line (below) | recording deaths, our team |
| 2 | our building metal lost | K line | recording deaths |
| 3 | enemy mobile metal killed, seen | K line (EnemyDestroyed while in our sight) | deaths whose last row has our side's sight bit |
| 4 | enemy building metal killed, seen | K line | same |
| 5 | damage taken by our units | X lines (already sent) | health drops of our units between samples |
| 6 | our armed mobile metal standing | U rows | U rows |
| 7 | their army metal, seen or remembered within MEMORY_S | U rows + fold_history memory | Game._memory |
| 8-10 | our army centre and front (90th pct) on the base axis; their army centre | U rows + base_axis | same |
| 11 | share of our army metal in their half | U rows | same |
| 12 | share of our army in contact (enemy armed unit within 600) | U rows | same |
| 13-17 | metal income, pull/income, stored share, army spend/income, energy income/metal income | B line | eco sidecar R lines (1,586 games; zero plus a 'known' flag elsewhere, as now) |
| 18 | seen income ratio, ours over theirs as last seen (log) | U rows + memory | same |
| 19 | enemy armed mobile metal, seen or remembered, within 1,500 of our costly buildings (at_risk.py: a finished building costing 60 s of our income and 300 metal or more) | U rows + memory, income from the B line | same, income from R lines or our economy buildings |
| 20 | our armed mobile metal within 1,000 of those buildings | U rows | same |

19 and 20 are Fable's addition (11-30): through the window ladder they show buildings coming under more threat
over time while the army is elsewhere, which is what he watches for.

**(a) Battle history.** From the series: killed (3+4), lost (1+2) and their log ratio log1p(k) - log1p(l); army
value change (6) and army ratio log(6/7); ground (8-11); contact (12); damage taken (5).
**The last attacks and retreats.** An attack begins when our metal in their half or within 1,500 of their
buildings rises by 20%+ of our army within 60 s, and ends when it falls below half its peak. A retreat is 20%+ of
our army metal moving homeward by 0.1 axis or more within 30 s, counted from the units' own moves (units present at
both times), so reinforcements arriving at home are not a retreat. It ends when under 5% still moves homeward over
10 s. For each of the last 3 attacks and the last 3 retreats: seconds since it ended, how long it lasted, metal
killed, metal lost, building metal killed, the peak share of the army committed, and (Fable 11-30) the army ratio at
its start, ours over theirs as seen. That way an attack that failed at even odds differs from one launched
outnumbered. A slot with no episode is zero, with a flag.

**(b) Windows.** Every series quantity at 5, 10, 20, 40, 60, 120, 180, 240, 300 and 600 s. Flows (1-5) are
summed over the window and levels (6-20) averaged. Each window also gets its change against the window before it
of the same length. That is 20 quantities x 10 windows x 2 = 400 scalars. Flows are scaled by our army metal,
metal levels go through log1p, and the economy terms are scaled by income, as the economy inputs are now.

**(c) Game so far:**
- minute; totals killed and lost and their ratio;
- peak army ratio and the seconds since it;
- seconds since our army was last ahead, and the share of the game it was ahead;
- seen income ratio and its slope over 5 minutes;
- building metal lost and killed;
- attacks launched, and their mean net;
- our highest factory cost and seconds since it finished; the same for theirs, as seen.

About 20 scalars.

**Memory and compute in serve.** Serve keeps raw rows for only 20 s (RECENT_S) plus the folded memory. It does
not need raw history: it keeps the per-second series, 20 numbers per second. 1,200 s are kept so the 600-s window
has its previous window: 1,200 x 20 x 8 bytes = 192 KB per bot, plus 6 episode records and 30 s of our units'
axis places (for retreats). The windows come from
prefix sums, about 700 operations per decision, which is nothing beside the forward pass.

**What the bridge must send: one new line, the K line.** It carries running totals since the game started:
- metal lost: mobile and buildings;
- enemy metal killed while in our sight: mobile and buildings;
- the ids of enemy units seen to die in the last 60 s, so that serve's memory drops them from their army (quantity
  7), as the replay side does. Listing the last 60 s, not each event once, keeps them through skipped states.

It is filled from UnitDestroyed and EnemyDestroyed (only when the unit is in our LOS: what a player sees die). It
needs a DLL build. Running totals, not events, because serve skips states when it is late (late-order lines), and a
difference of totals loses nothing. The rest is already sent: U rows every 10 frames, X hit lines, the B line. Old
serves ignore a line type they do not know (serve reads by prefix), so the online copy is unaffected.
- **Kills are in the first training run (Fable 11-30):** recent trading is his central example. The K line is
  built before step 4, in its own lane ('hist') that no running batch loads, and deployed only between batches.
  Inferring kills from vanishing units is not done.
- **A serve restart mid-game** loses the windows (they refill within 10 minutes). The K line's totals keep the
  game-so-far block whole.

**Order of work:**
1. history.py (series + blocks), replay side first (written 11-30). Check: a GBM probe like eco_ceiling2 on the
   risk targets, with the battle history added to set C. A gain over B is direction, not a gate.
2. Serve side, plus a parity.py check on 3 recorded games.
3. The K line in the bridge, built in lane 'hist' when his game is not running; before step 4.
4. Train from G2 with the new inputs zero-initialised (load_widened; byte-identical orders first), G2's recipe.
   Arms H (history) and H+E5 (outcome weighting), same steps and seeds. They are separate because E5's outcome
   weighting was shown to be selection on the answer question (at-risk page). If it moved the combined model, the
   effect could not be split.
5. Judge head-to-head vs plain G2, 16 seeds, both seatings, against the mirror's same seats; H+E5 against H on the
   same seeds. The page carries loss turns, contract rows and the reader memory setting, and beside the win count:
   the exchange ratio by game minute, and the share of attacks with a negative net, against plain G2. Those are
   what the inputs are meant to move.

Everywhere (the probe and the judge): split and resample by game. With 600-s windows, neighbouring states from one
game are near-duplicates.

**Context audit (Fable 11-30, after his principle that the model should discover its rules in training, which
needs the proper context).** Short, and it does not delay step 1.
- Every hand-written piece that shapes the played orders (serve flags --rally, --arc, --fbias, --cluster-fight,
  --force-idle, the guards, any clamps): what the model would need to see or be trained on to learn it itself, and
  whether the history inputs cover it.
- What a player knows when choosing an army move that the model still does not see after the history inputs: what
  our factories are making and when reinforcements arrive, ally armies in team games, chokepoints, known enemy
  defences, and whatever else the list turns up.
- The list sets the input work after this training run. Over time the hand-written pieces are removed one by one,
  each judged head-to-head.
- The defend rule is parked (his 11-30: model improvements matter far more than rules on top). Defending buildings
  is the model's job, through the threat-to-buildings series and the defend scenarios as training material.

**Feature audit before training (Fable 11-30, from his question whether each input is checked for adding value
and not stuck at 0 or 1).** One reusable script, table on the page.
- On the history cache (a few hundred games), all 462 inputs plus the existing scalars: mean, sd, 1st/50th/99th
  percentile, share exactly zero, share at the clip; each for game minutes 0-5, 5-15 and 15+.
- Flag: constant; over 95% zero outside its natural empty state; over 5% at the clip; sd under 0.02 or over 3;
  pairs correlated above 0.98. Fix the scaling of a flagged input (log, ratio to army or income, wider clip); drop
  only what is truly dead.
- From the probe's fit: gain share per input group (quantity x window), to see which windows carry signal.
- After training: permute each group across states and report the change in held-out loss, per arm.

**Fable's calls on the steps 1-4 status (11-30 afternoon; queue was full).**
- The feature audit above runs now on the games already cached. If arm H has not started, wait for its flags and
  fix scaling first. If H is training, let it run; if the audit flags more than a few inputs as dead or saturated,
  fix them and retrain H before H+E5. No judge of a model trained on inputs known to be broken.
- Parity is close enough to train. Before the judge: settle the remembered-enemy difference (349 vs 403, find
  which side is right) and the episode-boundary sensitivity; if a boundary flips on small differences, soften it
  in both paths (for example a decay on age in place of a hard slot change).
- Say on the page why economy inputs are off in arm H (clean arms is a fine reason).
- Report when the audit and probe tables exist.

**Next input round (one cache rebuild for all of it; arm H trains without these):**
- Metal expense on the B line: a DLL field, and one series level.
- The costliest build in flight: its age and its cost over 3 minutes of income. Serve takes them from the L lines;
  replays from the N lines.
- Whatever the context audit adds.
- A second episode kind, the push (Fable 11-30: the attack kind is on 55-63% of the time after minute 5, so it
  marks being forward). Measured in `runtime/armynet/episode-share.txt` (`tools/armynet/episode_share.py`):
  - Rejected: a 90th-percentile front push (twitchy, 16-33 starts per 10 min).
  - Rejected: a unit-move push (61-69% on; it counts reinforcements walking to the front).
  - Kept: a range push, our metal near their buildings up by 20% of our army within 30 s, running while it rises.
    On 20-27% of the time after minute 5, with about 10 starts per 10 min.
  - The proper version counts metal inside their buildings' reach (the largest weapon range among their remembered
    buildings there, at least 1,500): one more series level. It gets the attack kind's soft weight, decay bands and
    in-progress block, and a label for the attack-commitment head.

Done 11-30, for the record:
- Parity settled. The 349 vs 403 gap was the simulation feeding movers once a second; fed every 10 frames, the series
  matches at all checkpoints. The building residue is the recordings' 10-s building samples.
- Episodes softened as asked: a ramped weight and decay bands, worst parity 0.28 in one game, exact in two.
- Feature audit run and flows rescaled (`tools/armynet/history_audit.py`).
- Attack-commitment head added to both arms: label only, input detached, not used in play.

**TRAINING MOVES TO THE MAC TONIGHT (Fable 11-30 18:55, his instruction; your queue was full).**
- He is playing. He allowed the dataset processing to keep running; still no engines, GPU trainer or DLL builds
  on the PC during his game.
- Both arms train on the Mac (Workhorse 4b1cadd2: free, all 1,652 recordings, G2 present, 2.65 steps/s on MPS, so
  10k steps is about 63 min). Change hist_queue.sh so the PC does not also train H and H+E5. Keep the probe on the
  PC and start it now on the cached games.
- Given to the Mac: `G:/bar-ai-archive/mac-bundle/armynet-code.tar.gz` (all tools/armynet/*.py, e5-table.json,
  def_kinds.json, mp_archive.py) and `eco-sidecars.tar` (1,629 files) by henry_fetch_file; the history cache over a
  read-only share on port 8768 (`/list`, `/hist/./<name>.npz`); the two training commands from hist_queue.sh.
- You own the details with the Mac: recording roots, any env or flag missed, the widened-G2 identity check on MPS,
  fetching checkpoints back. The PC's part is the judge in lane hist with wait on, once his game is over.

**Judge order (Fable 12-01, revised 03:40), never while he plays:**
1. The probe (400 games), read before any judge. Done.
2. H 9k (c8e7f1da) vs G2. Its page says plainly that it measures one reseed of G2.
3. H0 9k vs H0s2 9k, seeds 21-36 both seatings: the game-level noise floor. Every later judge is read against it.
   H vs H0 games are dropped (an effect a fifth of seed noise, and H's history path is faulty).
4. H+E5 9k vs H 9k (queued in hist_judge3.sh after the floor; Fable 04:30).
5. HT vs H0 at the same step, when HT lands (~06:00). H+E5 (the rerun, un-shelved) was trained on the Mac after H0s2, live 03:08, with the fix below,
   ECO off, so it differs from H in one variable. Before step 1, the sidecar count (expect 1,586 of 1,652; 66 have
   none, runtime/armynet/no-sidecar.txt, and keep weight 1) and w_e5_sd > 0.
- The first H+E5 was INVALID: the Mac ran it with BARAI_ECO off; Game._eco_load returned before loading
  the sidecar, so every E5 weight was 1 and it reproduced H. The fix: load the sidecar when E5 is set
  (`if not ECO and not E5_PATH: return`); the PC's data.py takes it after his game, by atomic replace. For the Mac
  the sidecars are on the 8768 share, roots eco-rec (1,575) and eco-ro (54).
- Every page says H vs G2 mixes retraining with history. It gives the anchor: on 20 held-out states, cell
  distribution total variation H vs G2 0.18; H with history shuffled between games 0.05; base scalars shuffled 0.04.
- H's reading so far (10k): the attack heads' gain over base survives a history shuffle (logloss 0.6312 vs 0.6318),
  so it comes from the snapshot. History reaches play only through cells.

**Probe 12-01: the history block holds signal H does not use** (runtime/armynet/history-probe.txt; 82,964 states, 399
games, 5 folds by game; gradient boosting). Snapshot here = 21 scalars (levels now, last 10 s of the totals, minute):
- attack_60 logloss: base 0.600, snapshot 0.518, history only 0.474, both 0.473 (-0.045, fold sd 0.003).
- attack_120 logloss: base 0.687, snapshot 0.588, both 0.551 (-0.036).
- contact_120 R2: snapshot 0.366, both 0.440 (+0.074).
- lost_120 R2: snapshot 0.348, both 0.395 (+0.048).
- forward_120 R2: snapshot 0.277, both 0.317 (+0.040).
- By part: for attacks, the episode block carries most of it (-0.037 of -0.045), and the short windows (5-40 s) beat the
  long ones. For contact, losses and forward, the 60-300 s windows carry it and episodes little. No single part
  matches the whole block.
- Caveat: the probe's snapshot is far poorer than the model's (grid, unit and enemy tokens), so part of this gain may
  already be in H's trunk. Against that, H's own attack head reached only 0.631 vs base 0.664 on its set and lost
  nothing when history was shuffled, while the probe's history-informed fit cuts the base logloss by 21%.

**Proposal, not a build: two cheapest ways to make history bind.** Today 465 scalars are projected and added to the
scalar projection, beside the unit tokens.
1. Snapshot dropout during training. With some probability per example (start 0.3), zero the snapshot inputs history
   duplicates: the 10 base scalars and the grid's recent-loss / fire layers. The trunk then has to recover the
   battle's state from the history block when they are missing. Training-only, nothing changes in play. The cost is
   one flag in collate and one retrain against H at the same seed.
2. History as tokens. Each window becomes one token (its 40 quantity values and changes -> d), plus one per episode
   kind and one for so-far: 13 tokens. They join the unit transformer's sequence, so every unit's head attends to
   them, instead of one projection that the pooled state carries. The cost is model.py only (the cache is
   unchanged), and the per-unit heads read history directly. Judge it as H-tok vs H at the same seed.
- Order: 2 first, because it changes where history enters and not only how often the model is pushed to use it; add 1
  if 2 binds but weakly. Read either one the same way: the shuffle check (cell TV, act, att logloss real vs shuffled)
  before any judge.

**HT built 12-01 (Fable approved as built).** It differs from H in two things together: standardised inputs (H's spread
0.02-2.2 unscaled; hist_norm.py -> runtime/armynet/hist-norm.json, kept in the checkpoint as buffers) and 13 history
tokens that units attend to after the map (cross_h, zero-init output, so step 0 is G2). hist_scal is gone. The page says
both. The detached att head adds contact_120 and lost_120 from the cached rows. Diagnostic on H that led here:
runtime/armynet/hist-diag.txt. Pooled + raw history beats pooled alone by -0.05 on attack_60, so H's trunk did not carry
it.
- Read: tools/armynet/hist_shuffle_check.py with BARAI_HIST_TOK=1 at 5k, 9k and 10k (more if the Mac sends them). The
  att, contact and lost heads with real vs shuffled history are the direct test of whether the unit path carries
  history, because they are detached (they measure, they do not teach). Target: a shuffle gap near the probe's (-0.045
  attack_60, +0.07 contact R2); H showed about 0. Also act and cell TV under the shuffle, against H's 0.004 / 0.053
  and the seed floor 0.026 / 0.192.
- HT read 12-01 (all ten steps, md5s match, 9k export parity act diff 6e-7, argmax 372/372; per-step files
  runtime/armynet/hist-ht/shuffle-<step>.txt). The attack heads gain nothing from history at any step: shuffled logloss
  equals or beats real (9k att60 0.6324 real vs 0.6317 shuffled, base 0.6640). Contact and losses do read it from 4k
  on: contact R2 real vs shuffled 0.274/0.217 (4k), 0.358/0.250 (8k), 0.335/0.278 (9k); lost R2 0.316/0.207 (8k),
  0.295/0.179 (9k), gaps at or above the probe's. Play does not: under the shuffle, act 0.007 and cell TV 0.040 at 9k
  (H 0.005/0.055, seed floor 0.026/0.192), and HT 9k vs H0 9k is act 0.006, cell TV 0.029 (vs H 9k 0.004/0.041). So history now reaches
  the pooled state but the orders ignore it. Held-out (Mac): act_logloss best 0.2976 at 8k vs H 0.2979; att60 0.6264
  at 9k, worse than H's 0.6194.
- HT vs H0 games dropped (Fable 12-01): with the anchor above they would measure a reseed. hist_judge4.sh.dropped
  kept (both seats BARAI_HIST_TOK=1; H0 loaded so is identical, max diff 0.0).
- HT 9k's history cross-attention output is 0.046 of the unit embedding it is added to (map cross-attention 0.092);
  its history-dependent part (real minus shuffled) 0.074. The term varies with the game; the heads do not read it.
- HTA (HT + contact/lost losses into the trunk at 0.1; Mac, done 07:01; runtime/armynet/hist-hta/): the trunk carries
  more history for those targets (9k shuffle cost lost R2 0.238 vs HT 0.116, contact 0.077 vs 0.056), attack heads
  still none, play unchanged (act 0.009 / cell TV 0.040 under the shuffle; HTA vs HT 0.005 / 0.019, vs H0 0.007 /
  0.035). No HTA games queued.
- Action probe (Fable 12-01; runs on the Mac, Workhorse): G2 frozen, does adding history to a unit's final embedding
  help predict its act and cell? Decides between "imitation does not need history" and "the action heads do not reach
  it". A PC version is tools/armynet/action_probe.py (stopped before its corrected run). Its first run leaked on
  cells (the true cell was always among the raisable candidates: 4.73 -> 2.22 with no history), and the raw block
  overfit a small head; the file has both fixes (G2's own top K; history as 32 training-fold components).
- Follow-up arm if HT's shuffle gap on act and cells is still near zero (NOT built): let the att, contact and lost losses
  flow into the trunk at a small weight (no detach on pooled; weight about 0.1 of the order losses, as E2's heads
  needed less). E2's heads trained through the trunk hurt the orders, so judge it against HT and watch act_logloss and
  place error.
- Seed noise floor (20 held-out states, 9k): H0 vs H0s2 act 0.026 / cell TV 0.192; H vs H0 0.005 / 0.040; H0 vs G2
  0.036 / 0.180. A G2 gap is a reseed. History at a fixed seed moved cells a fifth of seed noise.

## Economy experiments (11-29 evening, his go: think of several ideas and try them)

HE IS PLAYING AND LAGGED (22:35): Fable killed e5_table.py, at_risk.py and the playback batch; CPU was 74%.
NOTHING heavy runs on the PC until his bot logs have been quiet 5 minutes: no engines, no multi-worker scripts, no
GPU. Everything goes to the Mac meanwhile. Do not restart these on the PC before then.

LATEST CALLS (Fable, 11-29 22:20; the message queue was full, so they are here). E1 was stopped by Fable and is
closed: flat at 1,000, and E0 says why; do not restart it. While he plays online (until his bot logs are quiet 5
minutes): no GPU work on the PC, no gym, no DLL builds, playback at 1 worker. E5 runs first, on the Mac, both arms
(weight on / off, mirror on, same seed); its penalty is every building of ours killed in the 180 s, by metal; its
held-out measure is the share of our army ordered toward a costly building that enemy army is closing on, against
players and G2, split by whether the building later died (issues/army-ignores-buildings-at-risk.md). That measure
on G2 alone runs first (CPU, low priority). E2 heads (act rate, army spend share, next start; plus the 180/300 s
spend check without the carried-forward input) go on the PC card after his game. E1b and E4 are dropped for orders.

State: eco1 (all weights, peak 3e-4 one-cycle, 10k steps) level with G2 over 16 games; eco2 (economy inputs
only, 3e-3) flat on train and held-out, reaction to doubled income 0.002 axis against the players' 0.022. The
model predicts player orders from army and map alone, so copying gives the economy inputs no gradient. No dropout
anywhere; weight decay 0.01, clip 1.0; the one-cycle rate reaches zero at the last step.

Every run: from G2, probes (eco_probe2) each 1,000 steps, held-out scores, checkpoints each 1,000. A run earns
games only when its probe reaches 0.01 axis OR a held-out score beats eco1's; games are the three-opponent judge
(G2 mirror both seatings, BARb hard, WRDistilled). One GPU run at a time on the PC; the Mac takes the next in the
list. Stop a run at 3,000 steps when its probe and held-out scores sit where eco2's did.

E0. CEILING, before any training (CPU, hours not days). On the sidecar games, fit a small model (gradient
    boosting or a 2-layer net) on pooled state -> each target, with and without the economy features: where
    (axis of orders), act rate in the next 60 s, fight share, retreat share, army spend share in the next 60 s,
    what is started next (lab / energy / extractor / defence). The gain from adding economy is the most any
    training trick can extract. Targets with no gain are dropped from E2. Also check the economy inputs as the
    net sees them: range, share of zeros, saturation after scaling.
E1. HIDE INPUTS. During training zero each of these at random per example: the own-army grid channels (p 0.15),
    the enemy grid channels (0.15), the base scalars (0.15); economy inputs never hidden. All weights, held rate
    1e-4 after warm-up (--constant-lr), 6k steps. Tests whether pressure alone makes the model lean on economy.
E2. PREDICT WHAT THE ECONOMY EXPLAINS. Add heads on the pooled state for the E0 targets that showed a gain;
    loss weight so they total about a third of the order loss. All weights, same schedule. The order heads share
    the trunk, so the economy has a gradient into it.
E3. RELATIVE ECONOMY AS INPUT. New scalars from what is already known: seconds of income the standing army
    costs (replacement time), army spend share, float as seconds of income, stall flags, seen enemy extractors
    and factories against ours. The raw rates say little; the ratio to the army and to the enemy is what a
    player acts on. Then eco1's recipe.
E4. OVERSAMPLE THE STATES WHERE ECONOMY DIFFERS. Draw states by distance from the median economy for their game
    minute (stalled, floating, a lab or other costly build in progress, far ahead or behind on income) at 3x.
    Most states are ordinary and drown the rest.
E5. OUTCOME BY ECONOMY. Weight each order example by the metal trade of the next 3 minutes divided by what the
    team's income replaces in that time, clipped; states with a costly build in progress add its survival. Check
    first what outcome weighting already exists in train.py (f_judge, the value heads) and extend that instead
    of adding a second scheme. This is the one that can teach behaviour players do not show (the army away while
    the lab dies).
    Design (11-29). What exists: (a) every order and force click is weighted exp(0.5 x its rating), the rating
    being the order's trade against the same side's other orders in the same 30 s, minus idle time, chained
    (data.py _index_decisions); it ranks choices within a moment and is blind to how the moment as a whole went,
    so a state where the lab died and one where it lived weigh the same. (b) f_judge learns that relative rating
    per cell. (c) The value head predicts the trade over standing metal at 10/60/180/600 s, map share and the
    result; a label head, it weighs nothing. w_rating, which multiplies every loss, is a constant 1.
    Extension: w_rating becomes a side-level advantage weight exp(0.5 x clip(A, -2, 2)), normalised to mean 1
    per batch. R = the 180-s trade (their metal lost minus ours) over our income x 180 s, minus, when a lab or
    other build costing 60 s of income or more is in progress, its cost over the same if it is dead or gone
    unfinished at +180 s. A = (R - baseline) / spread, the baseline the mean R of states with the same game minute
    (3-min bins), income band (log2) and build-in-progress flag, over all sidecar games (a table built once,
    tools/armynet/e5_table.py). Checks before training: the share of states with a build in progress, the
    weights' effective sample size (stop below 0.5), A's correlation between states 30 s apart. A run is then
    eco1's recipe with the weight on; the probe and held-out place error as for the others.
E6. LONGER PLAIN RUN. eco1's recipe at a held rate on the full sidecar set once playback is done, 30k steps,
    stopping when the held-out place error turns up.

Order: E0 now; E1 on the GPU while E0 runs; then E2 and E3 in the order E0's gains suggest; E4 folds into
whichever of E1-E3 moved the probe; E5 after its written design; E6 when playback ends. One line per run in
results/armynet/log-2026-11.md, one results page when a run reaches games.

## Why the rounds stopped

- A 20-game gate with a 12-win bar passes an identical model 25% of the time and a truly 60% model
  about 60% of the time. Gates 1-4 (10-10, 10-10, 6-14, 8-11) are what noise looks like.
- Every candidate was an 8,000-step fine-tune of the same champion; held-out place error stayed
  411-428 elmos. The candidates were the same model.
- The model was compared with itself while the rules army beat the best model arm (1 of 9 paired,
  -.264). Army in their half: rules 37%, top players 30%, model 18-23%. 8 of 20 games in a typical
  gate reach the 40-minute cap on Red Comet.
- A copied click carries a plan the model cannot see. It learns the average click (~650 elmos), and
  serve.py rolls a chance to act and a random back / hold / forward band each decision: a random
  walk with no lasting intent.
- The per-decision rating ran against winning (12 of 64). Winner-only training had ~50 games for a
  4,096-cell choice per force.
- No measure covered the issues he sees: orders to places with nothing there, and an army that
  does not go to the enemy's base.

## Step 1: stop

No more self-play rounds, serve-flag gates or 20-game model-vs-model gates. enemy1 / sp2 stay as
what he plays until something beats the rules army.

## Step 2: the instrument, before any model change

Offline (no engine, minutes, thousands of states from recorded games):
- **Advance**: states where our army metal is clearly above theirs (seen + remembered) and enemy
  buildings are known or presumed. Share of the model's order mass aimed at enemy buildings, mexes
  or presumed bases. Same number for players (winners, top skill quartile) and for the rules army.
- **Aimless orders**: share of orders whose destination has no enemy seen or remembered, nothing
  of ours to guard, no metal spot and no presumed base within reach. Same three columns.
- **Intent**: how often a force's destination flips between consecutive decisions with no change
  in what it can see.

First numbers, 11-27 (`tools/armynet/objectives_offline.py`, every measure beside a shuffled-target
baseline): per order, the model already aims at enemy buildings when ahead more than top players
do (0.90 vs 0.52; random 0.52 / 0.39). Its orders point forward while its army does not stand
forward, so the measures that matter are per unit of army, not per order:
- **Commitment**: every 10 s, each armed unit's standing order by class (enemy cluster or base,
  extractor or lone building, enemy army, own asset, gather, none) and its depth on the base axis,
  as shares of army metal-seconds, overall and when clearly ahead.
- **Order funnel**: what ended each order aimed at an enemy objective: arrived, replaced before
  arrival (by what), died on the way, stopped short, still walking.
- Advance counts clusters and the presumed base, with lone extractors and turrets as their own
  class; flips are direction reversals per force-minute.

In games (paired, same seed, mirrored factions, vs the rules army, never vs another model):
- time to the kill and share of games decided before the cap
- enemy building metal killed by minute
- army metal-minutes within weapon reach of enemy buildings
- trade, as now

These go into `tools/contract.py` as army checks in plain terms, so every results page shows them.
A candidate is better when the continuous measures move on paired seeds; win count alone is not
read below ~40 games.

## Step 3: the model chooses an objective, not a cell

Each force picks one objective from the real things on the map and holds it until it is resolved
(dead, taken, unreachable, or the odds turned):
- enemy building clusters, seen or remembered
- **enemy metal extractors**, and metal spots they are likely to hold
- **the presumed enemy base**: while their base is unseen, the likely start positions on their side
- enemy army groups, seen or remembered (with heading)
- our buildings and extractors under threat
- another force of ours (join), a gather point, hold here

A pointer over these candidates (tens, not 4,096). Point or line, length and facing stay the
learned heads they are now: this lists targets, not moves. Kind (move / fight / attack) stays learned.

Labels from replays: each player order relabelled to the objective the force actually went on to
reach, fight or guard over the next 1-3 minutes (hindsight), not to the nearest thing to the click.
Check first: what share of player orders map to some objective; the remainder says which
candidates are missing.

Only what the side could see: presumed bases come from the map's start positions and what has been
scouted, never from ground truth.

## Step 4: a floor from the rules army

Train the objective model to reproduce the rules army on our own games (its orders are a function
of visible state, the data is unlimited and in-distribution). Bar: parity with the rules army on
the step-2 measures, paired. Only then mix in player replays and outcomes. This is a starting
point; the target stays play learned from strong players.

## Step 5: rate a move by what it does to winning

The value head calls the result on 71% of held-out states. A move's rating is the change in
predicted win chance over its span, not local trade. Check before training on it: on own games it
must rank the winning side's moves above the losing side's at matched game time, and rank a
committed advance with superior force above standing.

## Step 6: more data, larger net

1,331 player games behind a 128-wide, 3-layer net with the GPU mostly idle. Record more public
duels (top quartile first); grow the net once the data is there. Measured by the step-2 offline
numbers, not held-out logloss.

## Where it stands (11-27) and the standing roadmap

Measured the same day (pages under results/armynet/2026-11-27-*): orders already pointed forward;
the army stood at its target and was never asked again. Three changes moved it, none a new model
design: the memory fix trained in (C), fight orders at enemy clusters, and a forced decision when a
force stands at its target (E2). G2 = C + E2: vs the rules army 4-6 with 2 ahead at the cap (the
played model 1-11), head-to-head vs the played model 5-3 with caps 2-2, more buildings killed.
He switched his online games to G2 on 11-27. Remaining gap from the loss census: the middle of the
map by minute 12, and raids there answered less often than the rules army answers them.

The principle that worked: **the model is asked when something happens, not by a random roll.**
Work continues without waiting for a go between steps; each step is a results page read by the
same tables.

1. Finish H1 (C + E3 head-to-head) and the raid test (`--force-threat`, set mvr-t).
2. Events replace the click roll one at a time, each serve-only first with its forced answers
   logged: arrival, cluster cleared, new threat to our buildings or builders, force under fire,
   force joined or split, a new enemy cluster seen. An event stays when the tables move.
3. Where the forced answers show no opinion or a poor one (today: staying after clearing, and
   raids if mvr-t shows it), teach it: an objective head labelled from rules-army episodes
   (cluster, base, threat, spot, join), fine-tuned from C, deciding at episode boundaries.
4. Train as it is served: decision points in training become the same events, so training and
   serving ask the model at the same moments (parity.py covers it).
5. A second map (Comet Catcher 1v1) for every arm that is kept, so nothing is fitted to Red Comet;
   BARb as a sanity check only.
6. Background, as machine time allows: more public duels recorded, a larger net.
7. Larger public games too (his 11-27): team games are what he hosts. Record them alongside the
   duels; the model is told the game's size (players per side, allies' units in its view). Read
   the step-2 tables on team games apart first (how players' forces behave there against duels),
   then train with them mixed in and check that the duel tables do not get worse.

8. Hindsight corrections (his 11-27 idea): when a move ended badly and the danger was visible or
   remembered at the time, label what the better move would have been and train toward it.
   (a) Computable corrections first: a unit that out-ranges its killer and died inside the
   killer's range -> the same move stopped at its own range; a force that entered a fight
   outgunned -> join the nearest larger force of ours, or hold. (b) Then replayed fights: a lost
   fight respawned as a short scenario with a handful of alternative orders, the engine deciding
   which wins. Never corrected from hidden information.

9. Power maps, security and the scenario gym (his 11-27 design; the main track after the
   in-contact result).
   (a) Maps, one function for training and serving: each side's projected power per cell (what
   its units and defences can hit there), by movement class from unit stats (ground,
   all-terrain, hover, air) over passable ground; a remembered enemy defence stays until seen
   dead or seen gone. Separate layers for what is worth hitting and for where it is safe to stand.
   (b) Two measures from them: security = how much of our power a raid must pass on its easiest
   path from their base to ours, against the raid size they can field; the way in = the same for
   us into them. The weakest cell on our side and the easiest path on theirs become objective
   candidates (hold here, raid along here, shell the strongest spot with long range).
   (c) Check before use, on recorded games: the winning side scores better; a fall in security
   precedes economy losses. Then they are model inputs and the rating of a move.
   (d) Roles from stats, not lists: fast units raid, slow and long-range units hold; the model
   chooses among map-made candidates, no hand planner with thresholds.
   (e) Scenario gym: the arena spawns a set scenario (units, positions, health, a fortification),
   plays it, resets, and the model trains on its own tries as they come in. First scenarios from
   the measured failures: finish a base with a superior force; decline a fight when outgunned and
   regroup; a long-range unit with a spotter; answer a raid on a middle extractor; a fortified
   position with an army that the given force should beat. More scenarios as failures are found.
   (g) One shared network, many games (his 11-27): one learner on the PC's GPU; scenario engines
   on the PC and the Mac are actors. Each actor plays with the newest weights, writes every try
   (inputs, orders, result) as a small file, and reloads weights every few tries; the learner
   pulls the files, trains continuously and publishes weights with a version number. Each try
   records the version it was played with. Actors stop for his games; the learner yields the GPU.
   (f) The 12-seed tables against the rules army are read after every round, so scenario skill
   that does not carry into games is caught.

10. The main job from 11-28 (his direction): the unbuilt maps, used directly before they are trained on.
   (a) Power maps and the security measure of 9a-9c.
   (b) The threat map: ground not seen starts as ground they could be on (their believed unseen army spread by
   travel time from their side); sight of empty ground clears it and it refills with time unseen; seen and
   remembered units add their real reach. The safety map is our power over our own ground; the gap is our ground
   where threat exceeds safety.
   (c) Order: an offline check on recorded games that the maps mean something (winner scores better on security,
   a fall in security precedes building losses, the largest gap predicts the next break-in); then serve-only use
   (gaps become hold candidates for spare forces, the easiest way in a raid candidate); only then model inputs and
   move ratings, trained on the PC and the Mac as actors for one learner (9g).

11. The army knows the economy (his 11-28): while a large build is in flight, the advanced lab for one, the army
   is more careful with itself and stands so the build is not lost. The bridge sends income, spend, stored metal,
   army spend and each large build ordered or in flight (def, position, cost, share built). A build in flight
   counts at full cost in the security measure from the moment it is ordered. The army's worth rises with its
   replacement time (army metal over army spend per second), which raises the bar for taking a fight. Direct use
   first, then model inputs.

12. Guards around the model's orders (11-28, after G2 lost 0-7 to the rules army in Battle Blitz on its own
   fighting: 7 into 29, reinforcements in ones and twos, healthy units ordered out of fights): a unit in contact
   keeps its fight until it is decided, and a force goes at a target only with the strength that arrives
   together. Serve-side, like the break-in answer; the scenario gym's s5 family measures them.

Finding (11-29): three separate serve rules each looked right on the fight numbers and each kept the army at home:
the breach answer holding its units for the life of the breach, the commit guard, and the fix's 'instead' targets.
So every rule's results page reports, beside the fight numbers, the share of the army the rule claims per minute and
the army's centre on the base axis at minutes 10, 14 and 18 against the mirror's same seed and seat
(`tools/armynet/army_place.py`). A rule that moves the centre homeward by more than the mirror's own spread keeps its
place only with a score gain over the mirror's same seat.

In-contact behaviour is learned from the rules army first (his 11-27: it is strong in the small
details of a fight); players and outcomes teach the larger decisions.

A candidate is kept when, on 12 paired seeds, it is better than the current one on the tables
against the rules army and not worse head-to-head against the model he plays. A change to what he
plays online is recommended to him first. Bar for the whole effort: level with the rules army,
then past it.

## Order of work

2 first (nothing else is judged without it), then 3 + 4 together, then 5, 6 alongside as machine
time allows. Each step reports its step-2 numbers on a results page.

## History inputs: what 12-01 measured

- History holds signal for outcomes (probe: contact, losses and attack prediction all improve with it).
- It does not help imitate orders. Action probe on frozen G2, 153 held-out games, two seeds, shuffled control: order
  type with history minus without +0.0001 (seed gap 0.0003-0.0012); target cell 0.006 worse. No slice by minute or
  by new/continued order clears its seed gap. Table: Mac `vendor/workhorse-outbox/action-probe-table.md`.
- Arms H, HT, HTA: history reaches the trunk (shuffling costs the losses head up to 0.238 R2 in HTA), orders ignore
  it (shuffle moves act 0.005-0.009, cell TV 0.04; seed floor 0.026 / 0.192). None got judge games.
- So no layout makes the orders use history under imitation loss. It needs an objective in which the outcome a
  history predicts changes which order is right (orders weighted or chosen by their realized exchange), not built.
- Retraining from G2 at the usual rate lands a seed-floor distance from G2 by step 1,000; H 9k lost to G2 9.5 of
  32. Held-out imitation loss does not see it (G2 0.333, H0 0.304). Gentle recipe (arm HTG) and H0 vs G2 pending.
- The history arms' recipe also dropped G2's data flags (Workhorse's command lines, 12-01): G2 = --mirror --late
  --rounds, own-fix1 (191 own games) at --own-share 0.25, OneCycle peak 3e-4 ending near 0; H/H0 = --constant-lr 1.5e-4
  (about 1e-4 held), --seed 1, none of those flags, no own games. --rounds (reveal: some units shown as already
  decided, left out of the loss) is how serve plays, so H/H0 trained off the serve condition; the held-out evaluator
  does not reveal either. Same-flag check: today's data.py builds byte-identical examples to G2-era code (flags off).
  G2's own-games share never took effect (find_games found 0 under own-fix1), so own games are not a difference.
- Drift vs G2 at 250 / 500 / 1k (cell TV): HTG (gentle rate, no flags) .015 / .027 / .048; H0r (H0's rate + flags)
  .093 / .126 / .156; HT (neither) .188 at 1k. The rate drives it. Revealed states drift the same as plain.
- Held-out act logloss, 153 games, plain / with reveal (train.evaluate, BARAI_EVAL_REVEAL=1): G2 .311 / .276, H0
  .286 / .267, H0s2 .309 / .286. Reveal narrows or reverses the retrained arms' lead (G2's --rounds is worth about
  .012-.016 there); whether it ranks them as play does waits on H0 vs G2.
- HTG2 (gentle rate: new parts 1e-4, rest 1e-5; --mirror --late --rounds) drifts .016 / .042 / .049 / .060 / .064 from
  G2 at 250 / 500 / 1k / 2k / 5k: it settles a third of the seed floor away. History still does not reach its orders
  (shuffle act .004, cell TV .025; lost R2 .296 real vs .095 shuffled).
- Judge order (Fable 12-01 09:40; runtime/armynet/hist_judge5.sh): after floor seating 1, H0 9k vs G2, HTG2 9k vs G2
  (after its 9k reads; runtime/armynet/hist-htg2/judge-ok), H+E5 vs H, floor seating 2. Readings: H0 near 9.5 of 32
  means the full-rate retrain is the damage; HTG2 near 16 with H0 near 10 makes the gentle recipe standing; both near
  16 sends H's 9.5 back for a second look. Pages carry exchange by band, net-negative attacks and the calibration
  columns (fight-order rate, contact_p_act) for both seats.
- Outcome weighting already exists and is always on (G2 and every arm): each order's loss is weighted by its
  rating, `w_out = exp(0.5 x clip(dec_score, -2, 2))`. Check before proposing it again.
- Outcome probe (Mac, 27,010 held-out ordered units): an order's own trade at 180 s per metal is barely predictable
  from state and order (R2 0.03); history adds +0.0045 against a seed gap of 0.024, shuffled does as well; heads with
  and without history disagree on the best target exactly as often as two seeds do (0.63-0.70). So weighting orders
  by their outcome will not make play use history either. Table: `vendor/workhorse-outbox/outcome-probe-table.md`.
- Gentle recipe (new parts at full rate, rest at 0.1, G2's --mirror --late --rounds): HTG2 settles at cell TV 0.064
  from G2 and matches its held-out loss and fight rates. G2's --own share never loaded a game (folder layout).

## Next after the distilled model: a slow decision, and memory of where (12-02, his go)

His 12-02 decision: both are tried as soon as the distilled model is done. They answer the 12-01 finding above
(history predicts outcomes and attacks, orders ignore it under imitation). Proposed by the Theory session; not
built, and not the same as Step 3 (a per-force target): this is one side-level intent that every order reads.

**1. Intent between history and orders.** Orders are copied click by click, and a click is explained by the
current picture, so history never reaches them. Players make a slow decision (attack or hold, how much to commit,
which side) that shows across hundreds of clicks. Give the model that decision and condition the order heads on it:
- The intent is what the side went on to do, read from the replay in hindsight. Start from what att_head already
  predicts (attack launched in 60 / 120 s, contact share, losses over 120 s); add the share of the army committed
  and the side of the map (left / centre / right of the base axis) if the first version moves orders.
- Training: the order heads (unit and force) get the TRUE hindsight intent as an input. Play: they get the
  intent head's prediction, which reads history. The chain is history -> intent -> orders.
- The intent input enters zero-initialised (as cross_e, cross_h), so step 0 is G2; gentle recipe (HTG2's).
- Checks before judge games: (a) shuffling the true intent between states moves the orders well past the seed
  floor (act and cell TV), or the orders ignore intent too and the diagnosis is wrong; (b) shuffling history moves
  the predicted intent, and through it the orders; (c) the intent head's accuracy held-out, with and without
  history. Then head-to-head vs G2 as every model change.
- Not tried in any arm, and the 12-01 probes do not rule it out (Fable 12-02): they tested past history as an
  input; hindsight intent is future information about the same side, so it should explain clicks.
- Pre-test before any training (Fable 12-02): the action probe on frozen G2 (Workhorse,
  `vendor/workhorse-outbox/action-probe-table.md`) with the true hindsight intent appended to the unit embedding in
  place of history. If order type and target cell do not clear the seed gap (0.0003-0.0012 act), stop.
- Check (a) is necessary, not sufficient (Fable 12-02). In play the intent is predicted from the state the order
  heads already see, so by itself it adds nothing; its value is commitment. The intent is sampled or held for tens
  of seconds and every unit reads the same one, or expect G2's play back. So the play check is: destination flips
  between consecutive decisions (Step 2's intent measure) and head-to-head, intent held against intent
  re-predicted every state.
- Risk to watch: orders trained on the true intent lean on it harder than the predicted one deserves. If play
  degrades while (a) passes, mix predicted intent into training.

**2. Map layers that remember where.** History is totals and places on the base axis; the map holds the present
and enemy sightings fading over about a minute. Nothing says where we lost units over the last ten minutes or
where their attacks came from. Add slow-fading map layers (two decays, about 2 and 10 minutes): our metal lost
by place, their metal killed by place, enemy army seen by place. Live source: the K line needs places for our
losses (serve knows our units' last places already; seen enemy deaths come from its memory). Needs 1, or imitation
ignores these as it ignores the history scalars; test with the same shuffle check (layers swapped between games).

## The model keeps its objective (12-03, his ask; top item after the v0.5.24 release)

Measured 12-03 (results/armynet/2026-12-03-order-flips-commit-option.md): 24% of the model's orders are replaced by a
different one within 1 s, 16% of marches are reversed before arriving, a force gets an arc and then a point. Sources:
the forced decision on a still force (it re-fires before the units move), then the act draw. Six helper-side holds cut
the flips 4x and none played level on stock Comet; a timed hold behind the model's back is not the fix and none ships.

What the model lacks is not the picture of its standing order (the unit token carries the current command and target
offset, columns 15-23). It lacks a decision that persists: every decision redraws region, cell, shape and members
independently, and nothing it chose a second ago is an input except through the engine command.

Design (Step 3 made persistent, and the same idea as the slow decision at force scale):
- A force's objective is a real thing on the map (enemy group, building cluster, extractor, our ground under threat,
  join a force of ours, hold). The model chooses it.
- The objective is an input to the next decision: which one, its age, progress toward it. The first output is keep or
  change. Keeping is learned from players, who hold an objective for long spans, and so is what makes them change.
- The click (cell, kind, shape, members) is read out conditioned on the objective, so it is the same answer while the
  objective stands. Randomness lives in choosing an objective, not in each click.
- Trained as served: the objective carried in play is the one the model chose; in training it is the hindsight
  objective of the units ordered together. The helper's forcing rules (still-force decision, cluster fight, rally,
  region and shape draws) are removed one by one as the model covers them, each measured.

Reads before any training (CPU, player data and the fixture trace):
1. Objective lifetime in player games: time to a unit's next order, and whether it continues or changes the objective.
2. Coverage: share of player orders whose hindsight destination is one candidate objective.
3. What precedes a change (target gone, losses, our buildings hit, a larger group seen, arrival).
4. G2 as it is: with a standing target, how much cell probability lies near it, how often the argmax does, and how
   often the issued order does after our sampling. High, high, low means the read-out discards what the model knows
   and the first fix is following the model's answer; low means training.

Kept when: flips and reversed marches fall on the 12-03 instruments AND it is not worse head-to-head on stock Comet
and Battle Blitz, with the army's place on the base axis reported (the 11-29 finding: rules that looked right kept
the army at home).
