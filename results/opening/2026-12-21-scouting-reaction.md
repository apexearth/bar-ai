# Does it react to what it scouts? (12-21)

The probe said the model's build choice barely moves when every enemy is taken out of view (KL 0.008), yet its
anti-air share rises after enemy aircraft are seen just as the players' does. Two questions: do players react at the
same game time, and does the model react to the one thing that matters, with everything else left in place?

## Players, at the same game minute

Held-out games (223), every build order in the first 8 minutes by a builder that could build the category. Script:
scratchpad react_players.py (not kept; the method is here).

| minutes | anti-air share, no enemy aircraft known | with | turret share, no armed enemy near base | with |
|---|---|---|---|---|
| 0-2 | 0.4% of 26,107 | 1.9% of 3,493 | 6.8% of 21,681 | 17.1% of 70 |
| 2-4 | 0.4% of 18,341 | 1.7% of 8,561 | 8.2% of 22,965 | 13.0% of 1,025 |
| 4-6 | 0.6% of 20,745 | 1.7% of 9,838 | 7.1% of 26,776 | 12.3% of 1,081 |
| 6-8 | 0.3% of 24,293 | 1.5% of 12,355 | 12.3% of 32,533 | 14.2% of 1,372 |

Players do react: four to five times the anti-air once aircraft are known, and more turrets with an armed enemy
near base, at the same minute. (Near base: within 1,500 elmos of the start. Aircraft known: an enemy or remembered
enemy token with a type that flies.) Same-minute is not proof of cause, but it is the size of reaction to look for.

## The model, with only that taken out

v2, the same held-out games, up to 1,500 build decisions each (half the decisions sampled): its chance of the category as the
player saw the game, and with only the enemy aircraft (only the armed enemies near base) removed from the tokens.
Script: scratchpad react_model.py.

| case | players | model, as seen | model, those enemies taken out |
|---|---|---|---|
| anti-air, enemy aircraft known | 2.5% | 1.1% | 1.1% |
| turret, armed enemy near base in sight | 14.7% | 14.2% | 12.7% |

- Turrets: a real reaction, 1.5 points of the players' roughly 5.
- Anti-air: none. Taking the aircraft out changes nothing, and at these decisions the model gives anti-air less
  than half the players' share. It does not use the aircraft it sees.

The input is there: an enemy token carries its type's stats, flight among them (0.14 after scaling, where most stats
are 1 to 3). The signal is rare (about one build in a hundred), so it is cheap to ignore in the loss. Next: the same
test on v3 (same games, the faster design and the group head) when it ends; if it is still flat, the inputs or the training are where to look
(the scale of the yes/no stats, how often such moments are seen in training), never a rule.

## v11d snap-0048551 (12-22, 08:30)

The same script on whole-game views (more late decisions, so the players' shares are higher than v2's sample):

| case | players | model, as seen | model, those enemies taken out |
|---|---|---|---|
| anti-air, enemy aircraft known | 7.9% | 5.1% | 5.0% |
| turret, armed enemy near base in sight | 27.7% | 24.9% | 24.8% |

No reaction to either now; v2's 1.5-point turret reaction is gone. The shares are near the players' without the
enemy in view, so the model gets them from something else it sees: its own earlier orders (a side already
building anti-air keeps doing so), the minute, the map. Taking the enemy out does not touch those, so this test
reads only the part of the choice that comes from the enemy alone, and that part is now zero. Next: the same with
the side's own earlier anti-air / turret orders also taken out of the history, to see if the enemy matters once
the habit is hidden; if still flat, the enemy tokens are not reaching the build choice (the latents' reads).

With the side's earlier orders (every history token) also hidden in both runs (scratchpad react_nohist.py):

| case | players | model, as seen | model, those enemies taken out |
|---|---|---|---|
| anti-air, enemy aircraft known | 7.9% | 4.3% | 4.0% |
| turret, armed enemy near base in sight | 27.7% | 19.5% | 19.7% |

Still flat. With the habit hidden the shares fall (5.1 -> 4.3, 24.9 -> 19.5): the model leans on its own history,
and the enemy in view moves the anti-air choice by 0.3 points and the turret choice not at all. The enemy tokens
do not reach the build choice: a few aircraft among hundreds of tokens, read through 256 latents that mostly
carry the side's own base. Next (a model change, no rule): give the decision a direct read of the enemy it knows,
a pooled summary of the enemy tokens beside the latents, starting at zero so a trained model loads unchanged.

v12 snap-0006072 (30 min with the pooled enemy read): anti-air 4.6% as seen / 4.6% without the aircraft (history
hidden: 4.1 / 3.9); turrets 27.4 / 27.0 (19.8 / 19.8). Still flat at the first check.
