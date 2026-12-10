# Seats go for the advanced lab early with almost no army

His 11-28, after hosted games with the scavenger unit pack: in the early game we make little army because we rush
the advanced lab, so an enemy that pushes early kills us, and a good player takes the map and we play from behind.
An advanced lab's metal is a large early army not made. The economy seat may go up fast, that is its job; the job
of every other seat is army and ground. He also asks for an 8v8 validation game that checks it.

Contract checks: `army_at_t2_start_neg` (standing army when the first advanced lab starts) and
`t2_start_minute_neg` (the start minute); both skip the economy seat (`ecoseat-stat strict=1`).

## Evidence (hosted 8-seat game ending 00:41 on 11-29, v0.5.23, 50 minutes)

First advanced lab ordered, and the seat's own army metal then (`armyest own=`):

| seat | role | lab ordered (min) | own army then | own army at 4 / 8 / 12 min |
|---|---|---|---|---|
| t15 | economy | 2.6 | 258 | 430 / 817 / 989 |
| t8 | economy | 3.0 | 399 | 486 / 1,873 / 1,426 |
| t14 | | 3.8 | 581 | 581 / 939 / 5,923 |
| t9 | | 4.2 | 798 | 516 / 2,046 / 6,493 |
| t13 | | 4.6 | 301 | 301 / 1,173 / 3,061 |
| t12 | | 4.7 | 421 | 378 / 2,258 / 4,335 |
| t11 | | 5.0 | 1,405 | 1,026 / 2,928 / 8,261 |
| t10 | | 7.0 | 2,616 | 739 / 3,340 / 4,080 |

The game before it (25 minutes): labs ordered at 2.9-4.8 minutes with 86-594 metal of army; one seat stood at 129
metal of army at minute 8.

Every seat also raised an air plant as its second plant (the Cortex seats at minute 0.1) and an advanced air plant
or an experimental air plant next; no seat's second plant was a ground one.

In 1v1 lane games at +50 without the pack the lab starts at minute 8.8 with 1,540 metal of army, so the early
start belongs to his kind of game (team size, the pack, and whatever bonus he hosts at).

## Not yet known

- What prices the lab over army at minute 3-5: `want_tech` (its `funded` discount by army held against the army
  target should hold it back), the team-tech scheme (`teamtech-stat`: one seat builds the lab and gives advanced
  constructors, yet every seat ordered its own), or the tech net (`nntech-stat`).
- Whether the lab is paid for by metal the army line could not spend anyway (factory build power), in which case
  the lever is army production, not the lab.

## Next

An 8v8 lane game with the pack as the instrument (tools: scratch val8v8.sh; `contract.py` on its 16 seats), then
`defwhy`-style reading of the election that picked the lab on a non-economy seat: what the lab was worth, what the
best army option was worth, and which term made the difference.

## 11-29: the lab stands unfinished four times longer than a player's

Count over 825 recorded player games and our own normal-map games (`tools/armynet/lab_exposure.py`, output
`runtime/armynet/lab-exposure.txt`), first higher-tier lab per side:

| | players | our rules seats | model seats |
|---|---|---|---|
| lab starts at minute / income | 11.5 / 64 | 9.7 / 37 | |
| army then, against matched moments | 0.81 | 1.06 | |
| lab build time, median | 40 s | 150 s | 130-160 s |
| attacked while building | 20% | 42% | 60-62% |
| lab killed | 2% | 4% | 8-13% |

So we are not thin for our income; we go up at about 60% of a player's income and then leave the lab as a frame
for 150 s. With the army away when the lab is hit it dies 22% of the time, 6% with the army near. Players also
take about 20% fewer fights while it builds. Open: how many builders work our lab and why so few; whether the
lab's price should count the time it stands exposed. Our opponents in these games are our own AIs, not players.

## 11-29: the economy seat, and seats that build a lab after paying for constructors

Traced in `matches/val8v8his-labcost-s1` (his lobby settings, 8v8):

- The economy seat's lab finished at minute 3.9 (121 s, 5 hands). From minute 2.9 to 5.0 it had income 30-39 and
  an empty bank; at 3.9 it also started an air plant and advanced solars and kept 4-8 basic constructors queued.
  First advanced constructor given at minute 6.7; it serves its own want first (`gift.as` OwnUpgradesFirst).
- The team's order is each seat's upgrade crew added up: 70-89 constructors, about 38k metal, an hour of one lab.
- Payment to the seat is capped at one line's drain (20-30 m/s) while one payer alone banked 1.7-4.5k.
- A non-economy seat's lab price ignores what it has paid and trusts a published rate 2-3x the real one; the plant
  kind has no team term at all. 7 of 8 seats ordered a lab by minute 8.3.
- Help on a started lab: offered 1,216 times, taken 23, over 11 first labs; the economy-assist pick carried no
  net multiplier while every start did. Fixed in `want_assist.as` (AssistEcoPick), not yet measured.

His direction (11-29): early in the game the economy seat does one thing, scale its economy as fast as it can, and
must weigh how much each new start slows that; it starts too many things at once. An air plant matters only for
its mobile constructors, once walking time of ground constructors is what limits building (several advanced
fusions standing). Other seats pay the economy seat for constructors, sometimes before its lab is done so the lab
goes up fast, and do not need a lab of their own early: massed basic units break a defence.

His reasoning for why a lab bought with army metal costs more than its price (11-29): extractor spots are the
game. Army not built is ground an aggressive opponent takes and may keep; a spot lost is income lost to us and
gained by them, so 10-15% of spots changing hands is about a 30% income gap that lasts the game, and an early lab
does not win it back. The lab's price for a seat that holds ground should carry the spots put at risk, counted on
both sides, not only the lab's metal. The scheme of one lab per team applies at any team size (3v3, 4v4), and
teammates who see one seat going up do not build their own; our roster counts only our own AIs (three or more).
