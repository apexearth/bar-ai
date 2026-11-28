# contact5m: contact3m with a defence-coverage input and the first layer and force heads learning (offline)

Plan: the Fable session 11-28. contact5m is [contact3m](2026-11-27-contact3m-offline.md)'s recipe with exactly two
changes:
- **The input:** `BARAI_DEFCOV=1` adds map plane 31 (where a known enemy defence reaches: remembered enemy buildings
  with a ground weapon, a disk of the weapon's range) and enemy-token extra 18 (the building stands inside another
  known defence's range).
- **What learns:** contact3m's prefixes plus the first map layer (`enc64.0.`) and the force heads (`f_`). That is 52
  tensors, 1,050,551 weights.

Everything else is as contact3m: init C, the same data mix (no own games), 3,000 steps. Trained on the Mac (Workhorse,
CPU, 6,192 s). The player roots were frozen at what was there when contact3m trained (1,326 train / 141 held out,
against contact3m's 1,331 / 141). `runtime/armynet/contact5m/model.pt`, md5 80dd0b2f; outputs and the train log are in
`runtime/armynet/contact5m/`.

**Reader: memory fix on** (`BARAI_ABSENT=1`), and every bar is run with `BARAI_DEFCOV=1`. Old checkpoints widen with
zero weights on the new inputs, so C's, contact3m's and contact4m's numbers equal their earlier ones exactly. No
games, so there is no loss-turn table.

## The new bar: force targets inside known defence range

15 held-out rules games, 7,669 rules-army force clicks with a defence known
(`tools/armynet/force_def_bar.py`, [its page](2026-11-28-force-target-defence-bar.md)).

| | best place inside, pooled | 95% interval | place-head mass inside |
|---|---|---|---|
| rules army (the target) | **.168** | .125-.215 | |
| blind (covered map cells) | .190 | .145-.241 | |
| C | .213 | .167-.260 | .219 |
| contact3m | .202 | .156-.248 | .215 |
| contact4m | .205 | .162-.250 | .217 |
| **contact5m** | **.210** | .167-.256 | .222 |

Rules army minus contact5m: -.042 (-.060 to -.025). **The coverage input did not move the force targets**: .210
against C's .213, with the target at .168.

## Passivity (offline proxies, same moments)

| | force click probability (rules: click rate) | of the rules army's clicked forces: placed past the middle | fight or attack kind |
|---|---|---|---|
| rules army | .130 | .551 | .147 |
| C | .040 | .583 | .010 |
| contact3m | .044 | .573 | .021 |
| contact4m | .041 | .583 | .052 |
| **contact5m** | .037 | .591 | **.061** |

**These proxies do not catch the stay-home.** contact4m stayed home in games (their half .15 against contact3m's .28,
[U4](2026-11-27-u4-contact4m-vs-rules.md)). Here it clicks about as often as contact3m, places as far forward and picks
fight or attack more. So no offline passivity number stands in for a game. contact5m clicks a little less than C and
picks fight or attack kinds the most.

## Unit orders entering known defence range outweighed (Fable's line)

Of 15,067 rules-army unit orders: entering (the unit outside every known defence's range, the place inside one), and
entering with less of our armed metal in those defences' range than their own (every unit sent in at the same moment
counted).

| | entering, of orders | entering outweighed, of orders | outweighed, of entries |
|---|---|---|---|
| rules army | .054 | .023 | **.427** |
| C | .076 | .023 | .304 |
| contact3m | .051 | .015 | .288 |
| contact4m | .051 | .015 | .291 |
| contact5m | .055 | .017 | .303 |

On the rules army's own states, the models send fewer of their entries in outweighed than the rules army does. In
games they die there more ([stays page](2026-11-28-stays-in-defence-range.md)). The difference is not in this per-order
choice on the rules army's states.

## The contact bar and player play

| | pointer: most metal / weakest / nearest | pull-out place | picks: the defence itself / covered / uncovered | act log-loss | retreat recall | force place error |
|---|---|---|---|---|---|---|
| rules army | .126 / .227 / .344 | .429 | .357 / .381 / .262 | | | |
| C | .012 / .010 / .062 | .234 | .168 / .600 / .232 | .3174 | .359 | 384.0 |
| contact3m | .074 / **.181** / .252 | .154 | .482 / .353 / .165 | .3330 | .331 | 384.0 |
| **contact5m** | .070 / **.144** / .227 | .165 | .462 / .314 / .224 | .3418 | .314 | **403.8** |

## Offline measures that have failed to predict game behaviour (do not lean on them)

- **The contact bar plus player play:** contact4m passed it on 11-27 (pointer within noise of contact3m, force place
  320 at C's level, retreat recall back to C's). It then went 1-11 against the rules army, staying home.
- **Retreat recall:** contact4m restored it, and that showed up in games as holding back and being caught outgunned.
- **The passivity proxies** (force click probability, clicks placed past the middle, fight or attack kinds): they did
  not see contact4m's stay-home.
- **Unit order places outside known defence range:** the models match the rules army offline (.75-.77 vs .78), while
  in games U1 spends .93 of its cluster time under defences.
- **Unit orders entering known defence range outweighed:** the rules army does it more offline (.427 of entries vs
  .29-.30), while in games the models die there more.

All of these are read on the rules army's own states (teacher forcing). The in-game faults come from states the
models reach and the rules army does not. Judge a change in games or in the gym on held-out seeds, never on these.

## Read

1. **contact5m fails its bar.** The defence-coverage input, with the first layer and the force heads free to learn,
   left the force targets where C's were (.210 vs .213). The rules army's .168 is not approached.
2. **It costs elsewhere:**
   - the pointer's weakest-building pick falls to .144 from contact3m's .181;
   - force place error rises to 404 from 384, as every run that let the force heads move did (contact1);
   - retreat recall and act log-loss are a little worse.
3. **Why the input could not do it:** the force heads learn from players' clicks, and the rules games add no force
   labels. Players aim into covered ground as often as C does. A coverage input lets the heads see defences, but
   nothing in the labels rewards avoiding them. Moving the force targets needs labels that avoid covered ground (the
   rules army's force clicks, or the gym), not only the input.
4. contact5m does not go to games. contact3m stays the in-contact model.
5. The [stays page](2026-11-28-stays-in-defence-range.md) puts most of the in-game loss on the contact-rule gap (unit
   heads off under guns). The gym's s1 with `--contact-buildings` is now the main teaching scenario for that. Its flag
   on/off test on held-out seeds is running.

<!-- meta {"topic": "armynet", "date": "2026-11-28", "title": "contact5m: contact3m with a defence-coverage input and the first layer and force heads learning (offline)", "games": 0, "W": 0, "L": 0, "w": 0, "l": 0, "verdict": "No games. Fails its bar: force targets inside known defence range .210 (C .213, contact3m .202, rules army .168); the input lets the heads see defences but players' clicks do not avoid them. Costs: pointer weakest .144 vs contact3m .181, force place 404 vs 384, retreat recall .314 vs .331. The page lists the offline measures that have failed to predict game behaviour (contact bar and retreat recall for contact4m, passivity proxies, places outside defence range, entering outweighed). contact3m stays the in-contact model. Reader: memory fix on, DEFCOV=1."} -->
