#!/bin/bash
# Battle Blitz games for the army model, our AI on both seats (he: BARb is too weak in Blitz; never against it). The
# lobby's exact tweaks (runtime/battleblitz/live/*.b64, Legion on, energy conversion 0.5, production 0.8), Comet Catcher
# 1v1, both +50, Armada, speed 4, reader memory fix on, the Blitz unit stats (runtime/armynet/defs-blitz.json). The
# candidate seat alternates t0/t1 by seed parity and is the run log's "model" team. Replays kept, built into
# own-games/<set>. One game at a time per lane.
#
#   LANE=<lane> bash tools/armynet/blitz_games.sh <set> <seed_from> <seed_to> <cand serve.py> "<cand model.pt>" "<cand flags>" \
#       [<other serve.py> "<other model.pt>" "<other flags>"]
# With the last three the other seat is a model too; without them it is the rules army (our AI, army model off).
# Extra modoptions for both seats in EXTRA_MO, e.g. EXTRA_MO="apex_safety_net=1". SWAP=1 plays the other seating.
# Overrides, defaults as above: MAP, SIDES (one faction, both seats), HANDICAP ("50,50"), MINUTES (40), SPEED (4); ENV_A / ENV_B
# are environment assignments for the candidate's / other's serve only (e.g. ENV_A="BARAI_HIST=1 BARAI_HIST_TOK=1");
# NOBUILD=1 skips the own-games build at the end.
#
#   G2 + --breach against G2:
#     LANE=armynet bash tools/armynet/blitz_games.sh blitz-breach-vs-g2 1 8 tools/armynet/serve_breach.py \
#       runtime/armynet/enemy1-absent/model-010000.pt "$G2 --breach" tools/armynet/serve.py \
#       runtime/armynet/enemy1-absent/model-010000.pt "$G2"
#   G2 + --breach against the rules army with its net on:
#     LANE=armynet EXTRA_MO="apex_safety_net=1" bash tools/armynet/blitz_games.sh blitz-breach-vs-net 1 8 \
#       tools/armynet/serve_breach.py runtime/armynet/enemy1-absent/model-010000.pt "$G2 --breach"
#   with G2="--forces --learned --rally --arc --fbias -0.19 --cluster-fight --force-idle --absent"
cd "$(dirname "$0")/../.."
LANE=${LANE:-armynet}
export BARAI_LANE=$LANE BARAI_ABSENT=1 ARMYNET_DEFS=$(pwd -W 2>/dev/null || pwd)/runtime/armynet/defs-blitz.json
SET=$1; S0=$2; S1=$3; SERVE_A=$4; MODEL_A=$5; FLAGS_A=$6; SERVE_B=$7; MODEL_B=$8; FLAGS_B=$9
LOG=runtime/armynet/mvr-$SET.log
AIDIR=matches/_engine-$LANE/AI/Skirmish/Apex$LANE/lane-$LANE
MAP=${MAP:-Comet Catcher Remake 1.8}
SIDES=${SIDES:-Armada}
HANDICAP=${HANDICAP:-50,50}
MINUTES=${MINUTES:-40}
SPEED=${SPEED:-4}
# Legion's: the units behaviour_leg.json gives the scout role first, the rule watch.py applies to behaviour.json
KEEP=armawac,armfav,armflea,armpeep,armpt,armsh,armspy,corawac,corfav,corfink,corpt,corsh,corspy
KEEP=$KEEP,legaspy,legnavyaaship,legnavyscout,legscout,legsnapper,legwhisper
T=$(pwd -W 2>/dev/null || pwd)/runtime/battleblitz/live
MO=(--modoption experimentallegionfaction=1 --modoption multiplier_energyconversion=0.5
    --modoption multiplier_energyproduction=0.8)
for f in tweakdefs tweakunits tweakunits1 tweakunits2 tweakunits3 tweakunits4 tweakunits5 tweakunits6 tweakunits7 \
         tweakunits8 tweakunits9; do
    MO+=(--modoption "$f=@$T/$f.b64")
done
for m in $EXTRA_MO; do MO+=(--modoption "$m"); done
# one seat's serve environment: exported for its launch only (the serve is started directly, not under env, so the
# kill at the game's end reaches python itself)
seat_env() {
    OLD_ENV=()
    for kv in $1; do
        k=${kv%%=*}
        if [ -n "${!k+x}" ]; then OLD_ENV+=("$k=${!k}"); else OLD_ENV+=("$k"); fi
        export "$kv"
    done
}
seat_env_off() {
    for o in "${OLD_ENV[@]}"; do
        if [[ $o == *=* ]]; then export "$o"; else unset "$o"; fi
    done
}
outs=()
for ((s = S0; s <= S1; s++)); do
    [ -f runtime/armynet/guard.stop ] && { echo "stopped by the guard"; break; }
    python -c "import sys; sys.path.insert(0,'tools'); import mp_archive; sys.exit(0 if mp_archive.his_game_running() else 1)" \
        && { echo "his game is running: stopped before seed $s"; break; }
    # the machine limit (4 headless engines, counting every session's), checked before each launch
    while [ "$(tasklist //FI "IMAGENAME eq spring-headless.exe" | grep -c spring-headless)" -ge 4 ]; do sleep 60; done
    if (( s % 2 == 0 )); then MT=0; else MT=1; fi
    # SWAP=1: the other seating (the candidate on t0 for odd seeds), so every seed is played from both seats
    [ "$SWAP" = 1 ] && MT=$((1 - MT))
    OT=$((1 - MT))
    if [ -n "$SERVE_B" ]; then OA="armynet=1"; OB="armynet=1"
    elif (( MT == 0 )); then OA="armynet=1"; OB="armynet=0"
    else OA="armynet=0"; OB="armynet=1"; fi
    out=matches/mvr-$SET-s$s
    t0=$(date +%s)
    python tools/run_match.py --a Apex$LANE:lane-$LANE --b Apex$LANE:lane-$LANE --map "$MAP" \
        --minutes $MINUTES --seed $s --speed $SPEED --handicap $HANDICAP --sides "$SIDES,$SIDES" --ai-option $OA --ai-option-b $OB \
        "${MO[@]}" --replay --out $out > $out.log 2>&1 &
    mpid=$!
    for t in $MT $( [ -n "$SERVE_B" ] && echo $OT ); do
        until [ -f "$AIDIR/armynet-t$t/armynet_static.txt" ] \
              && [ "$(stat -c %Y "$AIDIR/armynet-t$t/armynet_static.txt")" -ge "$t0" ]; do
            kill -0 $mpid 2>/dev/null || break
            sleep 1
        done
    done
    seat_env "$ENV_A"
    python -u $SERVE_A --dir "$AIDIR/armynet-t$MT" --model "$MODEL_A" --keep $KEEP $FLAGS_A \
        > runtime/armynet/mvr-$SET-s$s.log 2>&1 &
    pa=$!
    seat_env_off
    pb=
    if [ -n "$SERVE_B" ]; then
        seat_env "$ENV_B"
        python -u $SERVE_B --dir "$AIDIR/armynet-t$OT" --model "$MODEL_B" --keep $KEEP $FLAGS_B \
            > runtime/armynet/mvr-$SET-s$s-other.log 2>&1 &
        pb=$!
        seat_env_off
    fi
    wait $mpid
    kill $pa $pb 2>/dev/null
    echo "seed $s model t$MT faction $SIDES $out" >> $LOG
    outs+=("$out")
done
[ "$NOBUILD" = 1 ] || bash tools/armynet/selfplay_build.sh $SET "${outs[@]}"
