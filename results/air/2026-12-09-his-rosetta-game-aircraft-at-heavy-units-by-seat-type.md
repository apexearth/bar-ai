# His Rosetta game (12-09, 10 humans vs 8 Apex + 2): our aircraft at heavy ground units, model-air seats against rules-air seats

- **Date:** 2026-12-09
- **Topic:** air
- **Game build tested:** his own game, test-32189-2da8472; replayed on test-32189 | **his lobby's build:** test-32189-2da8472
- **Purpose:** He saw bombers flying into an army to bomb Behemoths. Which of our seats did it, and did it pay? Teams 12, 14, 15, 16 ran v0.5.25 with air on the model (armynet_air_rules=0); 10, 11, 13, 17 on the air rules. Replay of his demo with the order-capture widget (replay_orders.py; the only DESYNC lines are one human's rejoin catch-up at f50507, no other player mismatched), read with tools/armynet/air_heavy_hits.py (damage lines, so ground-aimed bomb runs count) and air_heavy.py (attack-unit orders). Heavy = enemy ground unit of 3,000+ metal.
- **Verdict:** Both seat types did it, the model seats more. Model seats: 209 planes hit a heavy, 182 died within 90 s of their first hit (46,000 of 47,433 metal; Phoenix 81 of 81, 36,450 metal). Rules seats: 180 planes, 135 died (19,942 of 25,229 metal; mostly Shadows). The heavies mostly died anyway (model 41 of 47, rules 20 of 33, within 120 s of the last air hit) with our aircraft doing a median 2-3% of their damage; damage our air left on heavies that survived: 2,080 and 4,675 metal. So the planes bought a small share of kills the ground was making, at nearly the whole wing. Whole game, aircraft lost and enemy metal killed by our aircraft: model seats 309,012 lost and 15,346 killed; rules seats 143,101 lost and 48,177 killed (air_heavy.py; its built counts undercount captured or given planes).
- **Recording:** `runtime/armynet/own-games/mp-rosetta/2026-12-09_07-01-54-232_Rosetta-r2/orders.txt.gz`

```
model: heavies our planes hit 47 (769950 metal); died within 120 s of the last air hit 41 (669000 metal); air share of their damage, median 3%; survivors' damage from our air 2080 metal
rules: heavies our planes hit 33 (444650 metal); died within 120 s of the last air hit 20 (301500 metal); air share of their damage, median 2%; survivors' damage from our air 4675 metal
model
   legphoenix   planes   81  died within 90 s   81 (  36450 of   36450 metal)  heavy metal damaged   52208  other metal damaged   12139
   legdrone     planes   30  died within 90 s   20 (    300 of     450 metal)  heavy metal damaged     950  other metal damaged      43
   legheavydronesmall planes   30  died within 90 s   30 (   2700 of    2700 metal)  heavy metal damaged    2948  other metal damaged     356
   corshad      planes   25  died within 90 s   23 (   3450 of    3750 metal)  heavy metal damaged    2215  other metal damaged     582
   legmos       planes   25  died within 90 s   22 (   2420 of    2750 metal)  heavy metal damaged    1643  other metal damaged     195
   legfig       planes   11  died within 90 s    2 (     80 of     440 metal)  heavy metal damaged      16  other metal damaged     249
   armthund     planes    4  died within 90 s    4 (    600 of     600 metal)  heavy metal damaged     301  other metal damaged     484
   legvenator   planes    2  died within 90 s    0 (      0 of     220 metal)  heavy metal damaged       1  other metal damaged       0
   corveng      planes    1  died within 90 s    0 (      0 of      73 metal)  heavy metal damaged       2  other metal damaged       0
   ALL          planes  209  died within 90 s  182 (  46000 of   47433 metal)  heavy metal damaged   60286  other metal damaged   14048
rules
   corshad      planes  132  died within 90 s  109 (  16350 of   19800 metal)  heavy metal damaged   22080  other metal damaged     162
   armthund     planes   25  died within 90 s   22 (   3300 of    3750 metal)  heavy metal damaged    4380  other metal damaged       0
   corveng      planes   22  died within 90 s    3 (    219 of    1606 metal)  heavy metal damaged      37  other metal damaged    1151
   armfig       planes    1  died within 90 s    1 (     73 of      73 metal)  heavy metal damaged       5  other metal damaged      10
   ALL          planes  180  died within 90 s  135 (  19942 of   25229 metal)  heavy metal damaged   26502  other metal damaged    1324
```
