#!/bin/bash
# Frame cost of the army model per size against the BARb arm, every arm in the same game setup back to back (Fable
# 12-02: run with his client closed, since the arms compare against each other). 4v4, all 8 seats Apex, speed 1.
#   bash tools/armynet/frame_cost.sh [arms...]      default: barb 1.6M 4M 8M
# Writes matches/frame-cost2-<arm>{,.log,-frametime.out} and appends runtime/armynet/frame-cost2.out.
cd "$(dirname "$0")/../.."
R=runtime/armynet
PKG=$R/release-pkg/armynet
AIDIR=matches/_engine-armynet/AI/Skirmish/Apexarmynet/lane-armynet
KEEP=armawac,armfav,armflea,armpeep,armpt,armsh,armspy,corawac,corfav,corfink,corpt,corsh,corspy,legaspy,legnavyaaship,legnavyscout,legscout,legsnapper,legwhisper
client() { tasklist | grep -qi "^spring\.exe" && echo "his client RUNNING" || echo "his client closed"; }
for arm in ${@:-barb 1.6M 4M 8M}; do
    [ -f $R/guard.stop ] && { echo "$(date +%H:%M) his game began: stopping" >> $R/frame-cost2.out; exit 1; }
    out=matches/frame-cost2-$arm
    rm -rf $out
    if [ $arm != barb ]; then
        printf "%s\n" "$(pwd -W)/$PKG/armynet.exe" --models "$(pwd -W)/$PKG/models.txt" --threads 1 --keep $KEEP \
            --forces --learned --rally --arc --fbias -0.19 --cluster-fight --force-idle --absent > $AIDIR/armynet-launch.txt
    fi
    c0=$(client)
    BARAI_LANE=armynet BARAI_ABSENT=1 python tools/run_match.py --a Apexarmynet:lane-armynet --b Apexarmynet:lane-armynet \
        --per-side 4 --map "Comet Catcher Remake 1.8" --minutes 8 --seed 1 --speed 1 --handicap 50,50 \
        --ai-option armynet=$arm --ai-option-b armynet=$arm --out $out > $out.log 2>&1
    rm -f $AIDIR/armynet-launch.txt
    python tools/frametime.py $out > $out-frametime.out 2>&1
    { echo "$(date +%H:%M) $arm (start: $c0, end: $(client))"; python tools/armynet/anet_cost.py $out 2>&1 | tail -3
      grep -iE "verdict|p99|max" $out-frametime.out | head -4
      [ $arm != barb ] && python tools/armynet/seat_check.py $out | tail -1; } >> $R/frame-cost2.out
done
