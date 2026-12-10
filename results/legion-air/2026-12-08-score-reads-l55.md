# Score reads fixed in the lane (L55, 12-08): damage-only reach, one volley for alpha

Game build tested: test-32018-ad135b9 (BAR.sdd synced 11-21); his lobby's build: test-32189-2da8472 (his newest demo, 12-09).

Three 2-minute read games, matches/l55-read-{Legion,Armada,Cortex} (lane hist DLL, gate 1 clean). `apex: score-read` per def whose read changed; `apex: score-move` per scorable def: core and range term (rangeT at shield 1) old reads against new, means included. Only worth.as reads the new values (WorthAlpha, WorthRange, WorthMeans, OutrangeMul); every other consumer of Catalog's range and alpha is unchanged.

```
defs whose read changed: 185; alpha changed 167; land reach changed 22; air reach changed 13

REACH CHANGED (every def):
  armah                  armhovercraft                land    0->   0 air  830-> 700
  armdfly                armaircraft/t2               land  520->   0 air    0->   0
  armdronecarry          armships/t2                  land 1300->   0 air  710-> 710
  armemp                 armbuildings/landdefenceoffence land 3650->   0 air    0->   0
  armspid                armbots/t2                   land  280->   0 air    0->   0
  armspy                 armbots/t2                   land  100->   0 air    0->   0
  armvader               armbots/t2                   land   42->   1 air    0->   0
  corah                  corhovercraft                land    0->   0 air  800-> 700
  corbw                  coraircraft                  land  220->   0 air    0->   0
  cordronecarry          corships/t2                  land 1300->   0 air  710-> 710
  corroach               corbots/t2                   land  140->   1 air  140->   0
  corsent                corvehicles/t2               land    0->   0 air  800-> 775
  corsktl                corbots/t2                   land  200->   1 air  200->   0
  corspy                 corbots/t2                   land  100->   0 air    0->   0
  dummycom               other                        land  350->   0 air  350->   0
  leganavyantinukecarrier legion/ships/t2              land 72000->   0 air 72000->   0
  legaspy                legion/bots/t2 bots          land  100->   0 air    0->   0
  legeallterrainmech     legion/t3                    land 1380->1100 air  760-> 760
  legfhive               legion/seadefenses           land 1100->   0 air 1100->   0
  leghive                legion/defenses              land 1100->   0 air 1100->   0
  legphoenix             legion/air/t2 air            land 1280-> 950 air    0->   0
  legrampart             legion/economy               land 72000->   0 air 72000->   0
  legsnapper             legion/bots/t2 bots          land  140->   1 air  140->   0
  legspcarrier           legion/seaplanes             land 1250->   0 air 1000->   0
  legvcarry              legion/vehicles/t2 vehicles  land 1000->   0 air 1000->   0

NOT SCORED (static, builder, commander, kamikaze) with a changed read:
  armcir                 armbuildings/landdefenceoffence alpha 250.0->1000.0 land 0.0->0.0
  armclaw                armbuildings/landdefenceoffence alpha 18.0->180.0 land 430.0->430.0
  armcomlvl10            other/evocom                 alpha 4518.0->4754.0 land 870.0->870.0
  armcomlvl2             other/evocom                 alpha 14.0->126.0 land 300.0->300.0
  armcomlvl3             other/evocom                 alpha 565.0->730.0 land 435.0->435.0
  armcomlvl4             other/evocom                 alpha 825.0->1200.0 land 550.0->550.0
  armcomlvl5             other/evocom                 alpha 1242.0->1326.0 land 620.0->620.0
  armcomlvl6             other/evocom                 alpha 1400.0->1500.0 land 730.0->730.0
  armcomlvl7             other/evocom                 alpha 1857.0->1971.0 land 730.0->730.0
  armcomlvl8             other/evocom                 alpha 2372.0->2516.0 land 800.0->800.0
  armcomlvl9             other/evocom                 alpha 3688.0->3864.0 land 870.0->870.0
  armdecomlvl10          ?                            alpha 4518.0->4754.0 land 870.0->870.0
  armdecomlvl2           ?                            alpha 14.0->126.0 land 300.0->300.0
  armdecomlvl3           ?                            alpha 565.0->730.0 land 435.0->435.0
  armdecomlvl4           ?                            alpha 825.0->1200.0 land 550.0->550.0
  armdecomlvl5           ?                            alpha 1242.0->1326.0 land 620.0->620.0
  armdecomlvl6           ?                            alpha 1400.0->1500.0 land 730.0->730.0
  armdecomlvl7           ?                            alpha 1857.0->1971.0 land 730.0->730.0
  armdecomlvl8           ?                            alpha 2372.0->2516.0 land 800.0->800.0
  armdecomlvl9           ?                            alpha 3688.0->3864.0 land 870.0->870.0
  armemp                 armbuildings/landdefenceoffence alpha 0.0->0.0 land 3650.0->0.0
  armfrock               armbuildings/seadefence      alpha 150.0->300.0 land 0.0->0.0
  corcomlvl10            other/evocom                 alpha 2201.0->3521.0 land 870.0->870.0
  corcomlvl5             other/evocom                 alpha 661.0->2011.0 land 620.0->620.0
  corcomlvl6             other/evocom                 alpha 792.0->2142.0 land 730.0->730.0
  corcomlvl7             other/evocom                 alpha 1025.0->2375.0 land 730.0->730.0
  corcomlvl8             other/evocom                 alpha 1173.0->2053.0 land 800.0->800.0
  corcomlvl9             other/evocom                 alpha 1505.0->2561.0 land 870.0->870.0
  cordecomlvl10          ?                            alpha 2201.0->3521.0 land 870.0->870.0
  cordecomlvl5           ?                            alpha 661.0->2011.0 land 620.0->620.0
  cordecomlvl6           ?                            alpha 792.0->2142.0 land 730.0->730.0
  cordecomlvl7           ?                            alpha 1025.0->2375.0 land 730.0->730.0
  cordecomlvl8           ?                            alpha 1173.0->2053.0 land 800.0->800.0
  cordecomlvl9           ?                            alpha 1505.0->2561.0 land 870.0->870.0
  cordoom                corbuildings/landdefenceoffence alpha 4787.0->4827.0 land 950.0->950.0
  corerad                corbuildings/landdefenceoffence alpha 250.0->1000.0 land 0.0->0.0
  corfdoom               corbuildings/seadefence      alpha 691.0->731.0 land 900.0->900.0
  cormaw                 corbuildings/landdefenceoffence alpha 22.0->352.0 land 410.0->410.0
  cormexp                corbuildings/landdefenceoffence alpha 475.0->1515.0 land 650.0->650.0
  dummycom               other                        alpha 5000.0->0.0 land 350.0->0.0
  leganavalaaturret      legion/seadefenses/t2        alpha 58.0->174.0 land 0.0->0.0
  leganavaldefturret     legion/seadefenses/t2        alpha 54.0->594.0 land 700.0->700.0
  legapopupdef           legion/defenses              alpha 300.0->400.0 land 730.0->730.0
  legbombard             legion/defenses              alpha 375.0->1125.0 land 750.0->750.0
  legcomlvl10            legion/legion evocom         alpha 1000.0->3000.0 land 950.0->950.0
  legcomlvl2             legion/legion evocom         alpha 175.0->300.0 land 300.0->300.0
  legcomlvl3             legion/legion evocom         alpha 180.0->330.0 land 350.0->350.0
  legcomlvl4             legion/legion evocom         alpha 290.0->490.0 land 550.0->550.0
  legcomlvl5             legion/legion evocom         alpha 300.0->800.0 land 620.0->620.0
  legcomlvl6             legion/legion evocom         alpha 610.0->1110.0 land 730.0->730.0
  legcomlvl7             legion/legion evocom         alpha 650.0->1400.0 land 730.0->730.0
  legcomlvl8             legion/legion evocom         alpha 775.0->1675.0 land 800.0->800.0
  legcomlvl9             legion/legion evocom         alpha 900.0->2600.0 land 870.0->870.0
  legcomoff              legion/other/commanders      alpha 176.0->306.0 land 400.0->400.0
  legcomt2com            legion/other/commanders      alpha 320.0->420.0 land 600.0->600.0
  legcomt2off            legion/other/commanders      alpha 176.0->306.0 land 400.0->400.0
  legdecomlvl10          ?                            alpha 1000.0->3000.0 land 950.0->950.0
  legdecomlvl2           ?                            alpha 175.0->300.0 land 300.0->300.0
  legdecomlvl3           ?                            alpha 180.0->330.0 land 350.0->350.0
  legdecomlvl4           ?                            alpha 290.0->490.0 land 550.0->550.0
  legdecomlvl5           ?                            alpha 300.0->800.0 land 620.0->620.0
  legdecomlvl6           ?                            alpha 610.0->1110.0 land 730.0->730.0
  legdecomlvl7           ?                            alpha 650.0->1400.0 land 730.0->730.0
  legdecomlvl8           ?                            alpha 775.0->1675.0 land 800.0->800.0
  legdecomlvl9           ?                            alpha 900.0->2600.0 land 870.0->870.0
  legfhive               legion/seadefenses           alpha 0.0->0.0 land 1100.0->0.0
  legflak                legion/defenses              alpha 58.0->174.0 land 0.0->0.0
  legfmg                 legion/seadefenses           alpha 18.0->108.0 land 575.0->575.0
  leghive                legion/defenses              alpha 0.0->0.0 land 1100.0->0.0
  leglraa                legion/defenses              alpha 700.0->1400.0 land 0.0->0.0
  leglrpc                legion/defenses              alpha 600.0->1800.0 land 4800.0->4800.0
  leglupara              legion/defenses              alpha 255.0->510.0 land 0.0->0.0
  legmg                  legion/defenses              alpha 17.0->102.0 land 575.0->575.0
  legnavaldefturret      legion/seadefenses           alpha 95.0->380.0 land 720.0->720.0
  legrhapsis             legion/defenses              alpha 15.0->90.0 land 0.0->0.0
  legstarfall            legion/defenses              alpha 600.0->37800.0 land 6100.0->6100.0

SCORED, ppc at shield 1 moved more than 20%:
 Legion: 66 of 75
  leganavyantinukecarrier ppc1 x0.01 core x0.75 alpha 1500->1500 range 72000->   0 rangeT1 95.28->1.00 role=4 t2 fly=0
  legspcarrier         ppc1 x0.38 core x1.00 alpha    0->   0 range 1250->   0 rangeT1 2.64->1.00 role=14 t2 fly=1
  legvcarry            ppc1 x0.43 core x1.00 alpha    0->   0 range 1000->   0 rangeT1 2.31->1.00 role=3 t2 fly=0
  leganavyheavysub     ppc1 x0.75 core x0.75 alpha 1110->1110 range    0->   0 rangeT1 1.00->1.00 role=4 t2 fly=0
  legatorpbomber       ppc1 x0.75 core x0.75 alpha 1500->1500 range    0->   0 rangeT1 1.00->1.00 role=8 t2 fly=1
  legnavyfrigate       ppc1 x0.75 core x0.75 alpha  280-> 280 range    0->   0 rangeT1 1.00->1.00 role=4 t1 fly=0
  legnavysub           ppc1 x0.75 core x0.75 alpha  140-> 140 range    0->   0 rangeT1 1.00->1.00 role=15 t1 fly=0
  legner               ppc1 x1.21 core x0.75 alpha   55->  55 range  370-> 370 rangeT1 1.49->2.40 role=5 t1 fly=0
  legmos               ppc1 x1.22 core x0.75 alpha   44->  44 range  380-> 380 rangeT1 1.50->2.44 role=5 t1 fly=1
  leglob               ppc1 x1.24 core x0.75 alpha   75->  75 range  400-> 400 rangeT1 1.52->2.51 role=5 t1 fly=0
  legaheattank         ppc1 x1.27 core x0.75 alpha   25->  25 range  450-> 450 rangeT1 1.59->2.70 role=17 t2 fly=0
  legamph              ppc1 x1.27 core x0.75 alpha   33->  33 range  450-> 450 rangeT1 1.59->2.70 role=2 t3 fly=0
  legcib               ppc1 x1.27 core x0.75 alpha    1->   1 range  450-> 450 rangeT1 1.59->2.70 role=18 t1 fly=1
  legbal               ppc1 x1.28 core x0.75 alpha  250-> 250 range  460-> 460 rangeT1 1.60->2.74 role=4 t1 fly=0
  legphoenix           ppc1 x1.29 core x0.75 alpha  145-> 145 range 1280-> 950 rangeT1 2.68->4.59 role=10 t2 fly=1
  leganavybattlesub    ppc1 x1.30 core x1.30 alpha  150-> 450 range    0->   0 rangeT1 1.00->1.00 role=4 t2 fly=0
  legspsurfacegunship  ppc1 x1.31 core x0.75 alpha  200-> 200 range  500-> 500 rangeT1 1.66->2.89 role=14 t2 fly=1
  legbar               ppc1 x1.33 core x0.75 alpha   60->  60 range  535-> 535 rangeT1 1.70->3.02 role=6 t1 fly=0
  legeallterrainmech   ppc1 x1.38 core x0.75 alpha  690-> 690 range 1380->1100 rangeT1 2.81->5.16 role=5 t3 fly=0
  legmh                ppc1 x1.43 core x0.75 alpha  400-> 400 range  700-> 700 rangeT1 1.92->3.65 role=6 t1 fly=0
  legnavydestro        ppc1 x1.43 core x0.75 alpha  410-> 410 range  700-> 700 rangeT1 1.92->3.65 role=5 t1 fly=0
  legfloat             ppc1 x1.43 core x0.80 alpha  257-> 292 range  550-> 550 rangeT1 1.72->3.08 role=2 t3 fly=0
  leginc               ppc1 x1.44 core x0.75 alpha   33->  33 range  725-> 725 rangeT1 1.95->3.74 role=17 t2 fly=0
  legcen               ppc1 x1.44 core x1.06 alpha   75-> 150 range  180-> 180 rangeT1 1.24->1.68 role=4 t1 fly=0
  legkeres             ppc1 x1.44 core x0.83 alpha  420-> 520 range  481-> 481 rangeT1 1.63->2.82 role=4 t3 fly=0
  legrail              ppc1 x1.45 core x0.75 alpha  300-> 300 range  750-> 750 rangeT1 1.98->3.83 role=7 t1 fly=0
  legeheatraymech      ppc1 x1.47 core x0.75 alpha  906-> 906 range  800-> 800 rangeT1 2.05->4.02 role=17 t3 fly=0
  legsrail             ppc1 x1.50 core x0.75 alpha  850-> 850 range  850-> 850 rangeT1 2.11->4.21 role=9 t2 fly=0
  legamcluster         ppc1 x1.53 core x0.75 alpha  300-> 300 range  930-> 930 rangeT1 2.22->4.51 role=6 t2 fly=0
  legnavyartyship      ppc1 x1.54 core x0.75 alpha  600-> 600 range  960-> 960 rangeT1 2.26->4.63 role=6 t1 fly=0
  legmrv               ppc1 x1.54 core x1.06 alpha   72-> 144 range  240-> 240 rangeT1 1.31->1.91 role=2 t2 fly=0
  leganavyflagship     ppc1 x1.55 core x0.75 alpha 3266->3266 range 1000->1000 rangeT1 2.31->4.78 role=4 t2 fly=0
  legerailtank         ppc1 x1.55 core x0.75 alpha 2400->2400 range 1000->1000 rangeT1 2.31->4.78 role=4 t3 fly=0
  leggob               ppc1 x1.57 core x1.06 alpha   12->  24 range  261-> 261 rangeT1 1.34->1.99 role=2 t1 fly=0
  legavroc             ppc1 x1.64 core x0.75 alpha 2000->2000 range 1300->1300 rangeT1 2.70->5.91 role=6 t2 fly=0
  legnavyscout         ppc1 x1.69 core x1.06 alpha   12->  24 range  351-> 351 rangeT1 1.46->2.33 role=1 t1 fly=0
  legkark              ppc1 x1.70 core x1.06 alpha  180-> 360 range  360-> 360 rangeT1 1.47->2.36 role=3 t1 fly=0
  legscout             ppc1 x1.74 core x1.30 alpha   11->  33 range  169-> 169 rangeT1 1.22->1.64 role=1 t1 fly=0
  legadvaabot          ppc1 x1.83 core x0.86 alpha  265-> 345 range 1151->1151 rangeT1 2.51->5.35 role=7 t2 fly=0
  legfig               ppc1 x1.94 core x1.06 alpha   36->  72 range  600-> 600 rangeT1 1.79->3.27 role=7 t1 fly=1
  legfort              ppc1 x1.95 core x0.92 alpha  440-> 656 range 1144->1144 rangeT1 2.50->5.32 role=17 t2 fly=1
  legbart              ppc1 x1.96 core x1.06 alpha   60-> 120 range  625-> 625 rangeT1 1.82->3.36 role=6 t2 fly=0
  legehovertank        ppc1 x2.18 core x1.25 alpha  225-> 625 range  500-> 500 rangeT1 1.66->2.89 role=2 t3 fly=0
  leghades             ppc1 x2.36 core x1.68 alpha   10->  50 range  211-> 211 rangeT1 1.28->1.80 role=2 t1 fly=0
  legaskirmtank        ppc1 x2.38 core x1.30 alpha   70-> 210 range  600-> 600 rangeT1 1.79->3.27 role=5 t2 fly=0
  legvenator           ppc1 x2.47 core x1.30 alpha  480->1440 range  700-> 700 rangeT1 1.92->3.65 role=7 t2 fly=1
  leganavyartyship     ppc1 x2.50 core x1.05 alpha 1100->2150 range 2100->2100 rangeT1 3.75->8.94 role=4 t2 fly=0
  legaabot             ppc1 x2.52 core x1.30 alpha   37-> 111 range  760-> 760 rangeT1 2.00->3.87 role=7 t2 fly=0
  legvflak             ppc1 x2.55 core x1.30 alpha   40-> 120 range  800-> 800 rangeT1 2.05->4.02 role=7 t2 fly=0
  leganavybattleship   ppc1 x2.70 core x1.40 alpha  610->2110 range  750-> 750 rangeT1 1.98->3.83 role=4 t3 fly=0
  leggat               ppc1 x2.95 core x1.84 alpha   12->  72 range  361-> 361 rangeT1 1.47->2.36 role=5 t1 fly=0
  leganavycruiser      ppc1 x3.21 core x1.84 alpha   24-> 144 range  500-> 500 rangeT1 1.66->2.89 role=4 t2 fly=0
  legah                ppc1 x3.50 core x1.84 alpha    8->  48 range  700-> 700 rangeT1 1.92->3.65 role=7 t1 fly=0
  legstronghold        ppc1 x3.60 core x2.12 alpha   30-> 240 range  450-> 450 rangeT1 1.59->2.70 role=4 t2 fly=1
  legelrpcmech         ppc1 x3.77 core x1.50 alpha  600->2400 range 3100->3100 rangeT1 5.06->12.72 role=6 t3 fly=0
  legmed               ppc1 x3.80 core x1.84 alpha  500->3000 range 1000->1000 rangeT1 2.31->4.78 role=4 t2 fly=0
  legstr               ppc1 x3.91 core x2.60 alpha    8->  96 range  280-> 280 rangeT1 1.37->2.06 role=2 t2 fly=0
  leghrk               ppc1 x3.96 core x1.84 alpha  150-> 900 range 1200->1200 rangeT1 2.57->5.54 role=6 t2 fly=0
  leginf               ppc1 x3.96 core x1.84 alpha   60-> 360 range 1200->1200 rangeT1 2.57->5.54 role=6 t2 fly=0
  leganavymissileship  ppc1 x4.16 core x1.84 alpha  450->2700 range 1550->1550 rangeT1 3.03->6.86 role=4 t2 fly=0
  legmineb             ppc1 x4.18 core x1.84 alpha    1->   6 range 1600->1600 rangeT1 3.10->7.05 role=10 t2 fly=1
  legafigdef           ppc1 x4.34 core x2.37 alpha   80-> 800 range  600-> 600 rangeT1 1.79->3.27 role=7 t2 fly=1
  legcar               ppc1 x4.37 core x2.81 alpha   40-> 560 range  321-> 321 rangeT1 1.42->2.21 role=17 t1 fly=0
  legjav               ppc1 x4.42 core x2.60 alpha   12-> 144 range  450-> 450 rangeT1 1.59->2.70 role=2 t3 fly=0
  legeshotgunmech      ppc1 x5.06 core x2.66 alpha  210->2640 range  700-> 700 rangeT1 1.92->3.65 role=3 t3 fly=0
  legspbomber          ppc1 x8.02 core x3.67 alpha   50->1200 range 1280->1280 rangeT1 2.68->5.84 role=14 t2 fly=1
 Armada: 19 of 67
  armblade             ppc1 x1.27 core x1.27 alpha  190-> 380 range  420-> 420 rangeT1 2.69->2.69 role=17 t2 fly=1
  armah                ppc1 x1.36 core x1.55 alpha   62-> 186 range  830-> 700 rangeT1 4.33->3.81 role=7 t1 fly=0
  armdecade            ppc1 x1.55 core x1.55 alpha   18->  54 range  280-> 280 rangeT1 2.12->2.12 role=2 t1 fly=0
  armflash             ppc1 x1.55 core x1.55 alpha    9->  27 range  180-> 180 rangeT1 1.72->1.72 role=2 t1 fly=0
  armkam               ppc1 x1.55 core x1.55 alpha    9->  27 range  438-> 438 rangeT1 2.76->2.76 role=2 t1 fly=1
  armlance             ppc1 x1.55 core x1.55 alpha  375->1125 range    0->   0 rangeT1 1.00->1.00 role=14 t2 fly=1
  armpw                ppc1 x1.55 core x1.55 alpha    9->  27 range  180-> 180 rangeT1 1.72->1.72 role=2 t1 fly=0
  armsptk              ppc1 x1.55 core x1.55 alpha  200-> 600 range  575-> 575 rangeT1 3.31->3.31 role=11 t2 fly=0
  armstil              ppc1 x1.55 core x1.55 alpha  100-> 300 range 1280->1280 rangeT1 6.14->6.14 role=4 t2 fly=1
  armbrawl             ppc1 x1.79 core x1.79 alpha   16->  64 range  475-> 475 rangeT1 2.91->2.91 role=2 t2 fly=1
  armfast              ppc1 x2.00 core x2.00 alpha   12->  60 range  230-> 230 rangeT1 1.92->1.92 role=2 t2 fly=0
  armpnix              ppc1 x2.00 core x2.00 alpha  266->1330 range 1280->1280 rangeT1 6.14->6.14 role=10 t2 fly=1
  armsb                ppc1 x2.00 core x2.00 alpha  200->1000 range 1280->1280 rangeT1 6.14->6.14 role=14 t2 fly=1
  armthund             ppc1 x2.00 core x2.00 alpha  110-> 550 range 1280->1280 rangeT1 6.14->6.14 role=10 t1 fly=1
  armraz               ppc1 x2.19 core x2.19 alpha  105-> 630 range  475-> 475 rangeT1 2.91->2.91 role=3 t3 fly=0
  armlatnk             ppc1 x2.83 core x2.83 alpha   22-> 220 range  300-> 300 rangeT1 2.20->2.20 role=2 t2 fly=0
  armlship             ppc1 x2.83 core x2.83 alpha   35-> 350 range  400-> 400 rangeT1 2.60->2.60 role=4 t2 fly=0
  armthor              ppc1 x2.83 core x2.83 alpha  300->3000 range 1050->1050 rangeT1 5.21->5.21 role=18 t3 fly=0
  armzeus              ppc1 x2.83 core x2.83 alpha   22-> 220 range  280-> 280 rangeT1 2.12->2.12 role=4 t2 fly=0
 Cortex: 57 of 64
  corsent              ppc1 x0.77 core x0.79 alpha  200-> 200 range  800-> 775 rangeT1 3.96->3.87 role=7 t2 fly=0
  coraak               ppc1 x0.79 core x0.79 alpha  550-> 550 range 1300->1300 rangeT1 5.82->5.82 role=7 t2 fly=0
  corak                ppc1 x0.79 core x0.79 alpha   37->  37 range  215-> 215 rangeT1 1.80->1.80 role=2 t1 fly=0
  coramph              ppc1 x0.79 core x0.79 alpha  150-> 150 range  300-> 300 rangeT1 2.11->2.11 role=2 t2 fly=0
  corape               ppc1 x0.79 core x0.79 alpha  122-> 122 range  410-> 410 rangeT1 2.52->2.52 role=2 t2 fly=1
  corban               ppc1 x0.79 core x0.79 alpha 1000->1000 range  800-> 800 rangeT1 3.96->3.96 role=4 t2 fly=0
  corbats              ppc1 x0.79 core x0.79 alpha 1650->1650 range  950-> 950 rangeT1 4.52->4.52 role=17 t2 fly=0
  corcan               ppc1 x0.79 core x0.79 alpha  275-> 275 range  275-> 275 rangeT1 2.02->2.02 role=5 t2 fly=0
  corcrash             ppc1 x0.79 core x0.79 alpha  110-> 110 range  760-> 760 rangeT1 3.82->3.82 role=7 t2 fly=0
  corcrus              ppc1 x0.79 core x0.79 alpha  275-> 275 range  500-> 500 rangeT1 2.85->2.85 role=5 t2 fly=0
  coresupp             ppc1 x0.79 core x0.79 alpha   82->  82 range  280-> 280 rangeT1 2.04->2.04 role=1 t1 fly=0
  corfav               ppc1 x0.79 core x0.79 alpha   35->  35 range  180-> 180 rangeT1 1.67->1.67 role=1 t1 fly=0
  corgarp              ppc1 x0.79 core x0.79 alpha  116-> 116 range  305-> 305 rangeT1 2.13->2.13 role=2 t2 fly=0
  corgator             ppc1 x0.79 core x0.79 alpha   75->  75 range  230-> 230 rangeT1 1.85->1.85 role=2 t1 fly=0
  corgol               ppc1 x0.79 core x0.79 alpha  900-> 900 range  650-> 650 rangeT1 3.41->3.41 role=17 t2 fly=0
  corhal               ppc1 x0.79 core x0.79 alpha  275-> 275 range  300-> 300 rangeT1 2.11->2.11 role=17 t1 fly=0
  corhrk               ppc1 x0.79 core x0.79 alpha  850-> 850 range 1210->1210 rangeT1 5.48->5.48 role=6 t2 fly=0
  corjugg              ppc1 x0.79 core x0.79 alpha 1500->1500 range  590-> 590 rangeT1 3.19->3.19 role=18 t3 fly=0
  corkarg              ppc1 x0.79 core x0.79 alpha  180-> 180 range  600-> 600 rangeT1 3.22->3.22 role=2 t3 fly=0
  corlevlr             ppc1 x0.79 core x0.79 alpha  190-> 190 range  315-> 315 rangeT1 2.17->2.17 role=3 t1 fly=0
  cormart              ppc1 x0.79 core x0.79 alpha  420-> 420 range  800-> 800 rangeT1 3.96->3.96 role=6 t2 fly=0
  cormh                ppc1 x0.79 core x0.79 alpha  550-> 550 range  700-> 700 rangeT1 3.59->3.59 role=6 t1 fly=0
  cormist              ppc1 x0.79 core x0.79 alpha  120-> 120 range  700-> 700 rangeT1 3.59->3.59 role=7 t1 fly=0
  cormort              ppc1 x0.79 core x0.79 alpha  105-> 105 range  850-> 850 rangeT1 4.15->4.15 role=6 t2 fly=0
  cormship             ppc1 x0.79 core x0.79 alpha 1100->1100 range 1550->1550 rangeT1 6.74->6.74 role=6 t2 fly=0
  corparrow            ppc1 x0.79 core x0.79 alpha  370-> 370 range  575-> 575 rangeT1 3.13->3.13 role=2 t3 fly=0
  corpship             ppc1 x0.79 core x0.79 alpha   96->  96 range  480-> 480 rangeT1 2.78->2.78 role=3 t1 fly=0
  corpt                ppc1 x0.79 core x0.79 alpha  120-> 120 range  750-> 750 rangeT1 3.78->3.78 role=7 t1 fly=0
  corraid              ppc1 x0.79 core x0.79 alpha   97->  97 range  350-> 350 rangeT1 2.30->2.30 role=5 t1 fly=0
  correap              ppc1 x0.79 core x0.79 alpha  120-> 120 range  410-> 410 rangeT1 2.52->2.52 role=5 t2 fly=0
  corroy               ppc1 x0.79 core x0.79 alpha  385-> 385 range  710-> 710 rangeT1 3.63->3.63 role=8 t1 fly=0
  corseap              ppc1 x0.79 core x0.79 alpha  342-> 342 range    0->   0 rangeT1 1.00->1.00 role=14 t2 fly=1
  corsh                ppc1 x0.79 core x0.79 alpha   36->  36 range  230-> 230 rangeT1 1.85->1.85 role=2 t1 fly=0
  corshark             ppc1 x0.79 core x0.79 alpha  350-> 350 range    0->   0 rangeT1 1.00->1.00 role=8 t2 fly=0
  corshiva             ppc1 x0.79 core x0.79 alpha 1350->1350 range  800-> 800 rangeT1 3.96->3.96 role=4 t3 fly=0
  corsnap              ppc1 x0.79 core x0.79 alpha   98->  98 range  370-> 370 rangeT1 2.37->2.37 role=5 t1 fly=0
  corsok               ppc1 x0.79 core x0.79 alpha  750-> 750 range  725-> 725 rangeT1 3.69->3.69 role=5 t3 fly=0
  corssub              ppc1 x0.79 core x0.79 alpha 1110->1110 range    0->   0 rangeT1 1.00->1.00 role=15 t2 fly=0
  corstorm             ppc1 x0.79 core x0.79 alpha  157-> 157 range  475-> 475 rangeT1 2.76->2.76 role=4 t1 fly=0
  corsub               ppc1 x0.79 core x0.79 alpha  342-> 342 range    0->   0 rangeT1 1.00->1.00 role=2 t1 fly=0
  corsumo              ppc1 x0.79 core x0.79 alpha  302-> 302 range  650-> 650 rangeT1 3.41->3.41 role=17 t2 fly=0
  cortermite           ppc1 x0.79 core x0.79 alpha  265-> 265 range  340-> 340 rangeT1 2.26->2.26 role=2 t2 fly=0
  corthud              ppc1 x0.79 core x0.79 alpha  104-> 104 range  380-> 380 rangeT1 2.41->2.41 role=5 t1 fly=0
  cortitan             ppc1 x0.79 core x0.79 alpha 1200->1200 range    0->   0 rangeT1 1.00->1.00 role=14 t2 fly=1
  cortrem              ppc1 x0.79 core x0.79 alpha  200-> 200 range 1470->1470 rangeT1 6.45->6.45 role=6 t2 fly=0
  corvamp              ppc1 x0.79 core x0.79 alpha  500-> 500 range  690-> 690 rangeT1 3.56->3.56 role=7 t2 fly=1
  corveng              ppc1 x0.79 core x0.79 alpha  125-> 125 range  680-> 680 rangeT1 3.52->3.52 role=7 t1 fly=1
  corvroc              ppc1 x0.79 core x0.79 alpha 1700->1700 range 1310->1310 rangeT1 5.85->5.85 role=6 t2 fly=0
  corwolv              ppc1 x0.79 core x0.79 alpha  300-> 300 range  710-> 710 rangeT1 3.63->3.63 role=6 t1 fly=0
  corah                ppc1 x1.24 core x1.37 alpha   62-> 186 range  800-> 700 rangeT1 3.96->3.59 role=7 t1 fly=0
  corhurc              ppc1 x1.76 core x1.76 alpha  333->1665 range 1280->1280 rangeT1 5.74->5.74 role=10 t2 fly=1
  corshad              ppc1 x1.76 core x1.76 alpha  112-> 560 range 1280->1280 rangeT1 5.74->5.74 role=10 t1 fly=1
  corsala              ppc1 x2.50 core x2.50 alpha   18-> 180 range  340-> 340 rangeT1 2.26->2.26 role=4 t3 fly=0
  cordemon             ppc1 x2.73 core x2.73 alpha   48-> 576 range  500-> 500 rangeT1 2.85->2.85 role=4 t3 fly=0
  corpyro              ppc1 x3.16 core x3.16 alpha   16-> 264 range  230-> 230 rangeT1 1.85->1.85 role=2 t2 fly=0
  corcat               ppc1 x3.53 core x3.53 alpha  450->9000 range 1350->1350 rangeT1 6.00->6.00 role=6 t3 fly=0
  corsb                ppc1 x3.87 core x3.87 alpha   50->1200 range 1280->1280 rangeT1 5.74->5.74 role=14 t2 fly=1
Legion core x median 1.00 (0.75..3.67); ppc1 x median 1.53 (0.01..8.02)
Armada core x median 0.90 (0.90..2.83); ppc1 x median 0.90 (0.90..2.83)
Cortex core x median 0.79 (0.79..3.87); ppc1 x median 0.79 (0.77..3.87)
```
