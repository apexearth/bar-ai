#!/bin/bash
# The army model against our own rules army in Battle Blitz (the Fable session 11-28: Blitz is the test and training
# ground for the front line). The lobby's exact tweaks (runtime/battleblitz/live/*.b64, Legion on, energy conversion 0.5,
# energy production 0.8; as the Fable session's blitz_live.sh), Comet Catcher 1v1, both +50, Armada both, speed 4 (serve
# keeps up), the model side alternating t0/t1 by seed parity, replays kept and built into own-games/<set>. serve reads
# the Blitz unit stats (runtime/armynet/defs-blitz.json, dumped from a Blitz game: Legion units, tweaked numbers).
# Reader memory fix on (BARAI_ABSENT=1). One game at a time per lane.
#   LANE=armynet bash tools/armynet/blitz_vs_rules.sh <set> <seed_from> <seed_to> "<model.pt>" "<serve flags>"
cd "$(dirname "$0")/../.."
LANE=${LANE:-armynet}
export BARAI_LANE=$LANE BARAI_ABSENT=1 ARMYNET_DEFS=$(pwd -W)/runtime/armynet/defs-blitz.json
SET=$1; S0=$2; S1=$3; MODEL=$4; FLAGS=$5
LOG=runtime/armynet/mvr-$SET.log
AIDIR=matches/_engine-$LANE/AI/Skirmish/Apex$LANE/lane-$LANE
KEEP=armawac,armfav,armflea,armpeep,armpt,armsh,armspy,corawac,corfav,corfink,corpt,corsh,corspy
T=$(pwd -W)/runtime/battleblitz/live
MO=()
for f in tweakdefs tweakunits tweakunits1 tweakunits2 tweakunits3 tweakunits4 tweakunits5 tweakunits6 tweakunits7 \
         tweakunits8 tweakunits9; do
    MO+=(--modoption "$f=@$T/$f.b64")
done
outs=()
for ((s = S0; s <= S1; s++)); do
    [ -f runtime/armynet/guard.stop ] && { echo "stopped by the guard"; break; }
    if (( s % 2 == 0 )); then MT=0; OA="armynet=1"; OB="armynet=0"; else MT=1; OA="armynet=0"; OB="armynet=1"; fi
    out=matches/mvr-$SET-s$s
    t0=$(date +%s)
    python tools/run_match.py --a Apex$LANE:lane-$LANE --b Apex$LANE:lane-$LANE --map "Comet Catcher Remake 1.8" \
        --minutes 40 --seed $s --speed 4 --handicap 50,50 --sides "Armada,Armada" --ai-option $OA --ai-option-b $OB \
        --modoption experimentallegionfaction=1 --modoption multiplier_energyconversion=0.5 \
        --modoption multiplier_energyproduction=0.8 "${MO[@]}" --replay --out $out > $out.log 2>&1 &
    mpid=$!
    dir=$AIDIR/armynet-t$MT
    until [ -f "$dir/armynet_static.txt" ] && [ "$(stat -c %Y "$dir/armynet_static.txt")" -ge "$t0" ]; do
        kill -0 $mpid 2>/dev/null || break
        sleep 1
    done
    python -u tools/armynet/serve.py --dir "$dir" --model "$MODEL" --keep $KEEP $FLAGS > runtime/armynet/mvr-$SET-s$s.log 2>&1 &
    sp=$!
    wait $mpid
    kill $sp 2>/dev/null
    echo "seed $s model t$MT faction Armada $out" >> $LOG
    outs+=("$out")
done
bash tools/armynet/selfplay_build.sh $SET "${outs[@]}"
