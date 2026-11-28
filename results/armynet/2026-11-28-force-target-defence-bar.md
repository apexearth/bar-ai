# Force targets inside known defence range: the rules army against C's force heads (offline)

Plan: the Fable session 11-28, condition (1) before contact5m. The [defence-range page](2026-11-27-defence-range.md)
found that unit placement matches offline while the model stands under defences far more in games (U1 .93 of cluster
time, G1 .47). That points at where the force layer sends the army. The bar asks: of the rules army's force clicks, how
many aim inside the range of an enemy defence its side knows of, and how many do the models' force heads aim there
on the same forces at the same moments? If the rules army is not clearly lower, the diagnosis is wrong and contact5m
holds.

`tools/armynet/force_def_bar.py --per-game 300` on the contact bar's 15 held-out rules games (seeds 6 and 12 of the 14
sets), run on the Mac (MPS, about 4 min; every md5 matched the PC's). Output: `runtime/armynet/bar-force-def-mac.out`
(md5 5322c0ea). **Reader: memory fix on** (`BARAI_ABSENT=1`). A defence is known when the side's memory holds an
enemy building with a ground weapon; "inside" means within that weapon's range. No games, so there is no loss-turn
table.

What the rows are:
- **The model rows are C's force heads.** contact3m and contact4m froze C's trunk and force heads; their force outputs
  differ from C's only through the enemy-embedding paths they trained. They are shown as that shift, not as separate
  force policies. G2 plays C; its `--fbias` changes when a force clicks, not where.
- **Best place:** the model's best cell plus offset. **Mass:** the probability its place head puts on covered cells.
- **Blind:** the share of map cells covered at those moments, the rate a target picked without regard to defences
  would hit.

## Results

8,409 rules-army force clicks, 7,669 with an enemy defence known, over 15 games (at least 395 per game).

| | inside a known defence's range, pooled | 95% interval (bootstrap over games) |
|---|---|---|
| **rules army (its click target)** | **.168** | .125-.215 |
| blind (covered map cells) | .190 | .145-.241 |
| **C, best place** | **.213** | .167-.260 |
| C, place-head mass | .219 | .175-.266 |
| contact3m, best place (embedding shift) | .202 | .156-.248 |
| contact4m, best place (embedding shift) | .205 | .162-.250 |

Paired by game, rules army minus the model's best place:

| | difference | 95% interval | games rules lower / higher |
|---|---|---|---|
| **C** | **-.045** | -.064 to -.026 | **13 / 2** |
| contact3m | -.034 | -.048 to -.019 | 12 / 3 |
| contact4m | -.037 | -.053 to -.021 | 12 / 3 |

Per game, inside share (a defence known):

| game | clicks | rules | blind | C best | contact3m best |
|---|---|---|---|---|---|
| mvr-a-s6 | 457 | .107 | .099 | .241 | .199 |
| mvr-b-s6 | 590 | .249 | .317 | .280 | .276 |
| mvr-cabs-s6 | 433 | .069 | .072 | .145 | .129 |
| mvr-cctl-s6 | 542 | .107 | .145 | .172 | .146 |
| mvr-e1-s6 | 523 | .222 | .242 | .224 | .216 |
| mvr-e2-s6 | 535 | .110 | .115 | .131 | .129 |
| mvr-e3-s6 | 563 | .099 | .094 | .151 | .133 |
| mvr-g0-s12 | 577 | .366 | .401 | .414 | .399 |
| mvr-g1-s12 | 541 | .205 | .202 | .242 | .240 |
| mvr-g1-s6 | 469 | .085 | .156 | .068 | .066 |
| mvr-g2-s12 | 449 | .241 | .284 | .220 | .223 |
| mvr-g2-s6 | 460 | .059 | .088 | .111 | .107 |
| mvr-tb-s12 | 633 | .215 | .159 | .311 | .289 |
| mvr-tb-s6 | 502 | .100 | .188 | .135 | .127 |
| rules-r2-s6 | 395 | .225 | .254 | .286 | .286 |

## Read

1. **The rules army is lower than C's force heads, and the gap is real:** .168 against .213, a paired difference of
   -.045 whose interval excludes zero (-.064 to -.026), lower in 13 of 15 games. By the bar's rule the diagnosis
   holds.
2. **Against chance the two go opposite ways.** The rules army aims into covered ground less than a blind pick (.168
   vs .190). C aims into it more (.213, mass .219). The rules army steers around known defences a little, while C's
   force heads lean toward them. That fits heads learned from players, who attack defended bases.
3. **The gap is small:** about one force click in 22, or a fifth of C's share. It cannot by itself turn into the
   in-game difference in cluster time under defences (.93 vs G1's .47). Most of that time comes after a force arrives:
   how long it stays and fights inside range. Where it is sent explains only part.
4. **The embedding shift:** contact3m and contact4m lower C's best place by about a quarter of the gap (.202 and .205
   vs .213). Their place-head mass barely moves (.215, .217 vs .219).
5. For contact5m (Fable's terms: contact3m's data mix, only the first layer and the force heads unfrozen, plus the
   defence-coverage input, with passivity numbers on the page), this bar sets the ceiling. If it reaches the rules
   army's .168, it removes about one covered click in five. The commitment measure (time in range after arrival,
   model vs rules, from the G2 and U1 games) is worth reading beside it. That measure needs no training and runs
   offline.

<!-- meta {"topic": "armynet", "date": "2026-11-28", "title": "Force targets inside known defence range: the rules army against C's force heads (offline)", "games": 0, "W": 0, "L": 0, "w": 0, "l": 0, "verdict": "No games. 15 held-out rules games, 7,669 force clicks with a defence known: rules army .168 inside known defence range [.125-.215], blind .190, C's force heads .213 [.167-.260]; paired rules minus C -.045 [-.064, -.026], lower in 13 of 15 games. The rules army aims below chance, C above it. Real but small (one click in 22): it cannot alone explain .93 vs .47 cluster time under defences. contact3m/contact4m shift C by a quarter of the gap. Reader: memory fix on."} -->
