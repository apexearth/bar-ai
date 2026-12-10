#!/bin/bash
# Two seats, one writer each (Fable 12-02): seat t0 set to Own server, seat t1 on the 1.6M default with its helper;
# an outside serve started with --find before the game must take t0 and never t1. Lane hist with lane armynet's
# DLL, scripts and config; the launch file only in the install folder, as a release installs it.
#   bash tools/armynet/lock_seat_test.sh <frozen serve dir under runtime/armynet/online> [minutes]
cd "$(dirname "$0")/../.."
SV=runtime/armynet/online/$1/tools/armynet/serve.py; MIN=${2:-5}
[ -f "$SV" ] || { echo "no serve at $SV"; exit 2; }
E="$LOCALAPPDATA/Programs/Beyond-All-Reason/data/engine/recoil_2026.09.03/AI/Skirmish"
SRC=$E/Apexarmynet/lane-armynet; DST=$E/Apexhist/lane-hist
rm -rf "$DST/script" "$DST/config" "$DST/armynet"
cp -r "$SRC/script" "$SRC/config" "$DST/"
cp ai/Unstable/engine-side/AIOptions.lua "$DST/"
cp vendor/engine/build-armynet/AI/Skirmish/BARb/data/SkirmishAI.dll "$DST/SkirmishAI.dll"
cp -r runtime/armynet/release-pkg/armynet "$DST/armynet"
cp runtime/armynet/release-pkg/armynet-launch.txt "$DST/armynet-launch.txt"
W=matches/_engine-hist/AI/Skirmish/Apexhist
rm -rf "$W"/lane-hist/armynet-t*; rm -f "$W/lane-hist/armynet-launch.txt" "$W/armynet-launch.txt"
out=matches/lock-seat-test; rm -rf $out; mkdir -p $out
G2=runtime/armynet/enemy1-absent/model-010000.pt
python -u $SV --find "$W" --model $G2 --forces --learned --rally --arc --fbias -0.19 --cluster-fight --force-idle \
    --absent > $out-serve.log 2>&1 &
SPID=$!
BARAI_LANE=hist BARAI_ABSENT=1 python tools/run_match.py --a Apexhist:lane-hist --b Apexhist:lane-hist --per-side 1 \
    --map "Comet Catcher Remake 1.8" --minutes $MIN --seed 1 --speed 1 --handicap 50,50 \
    --ai-option armynet=external --ai-option-b armynet=1.6M --out $out > $out.log 2>&1
kill $SPID 2>/dev/null; sleep 2
f=$out/infolog.txt
pass=0; fail=0
ck() { if eval "$2"; then echo "PASS  $1"; pass=$((pass+1)); else echo "FAIL  $1"; fail=$((fail+1)); fi; }
ck "t0 is external, t1 is model" "grep -q 'armynet t=0 bridge on .*mode=external' $f && grep -q 'armynet t=1 bridge on .*mode=model' $f"
ck "t0 launched no helper" "! grep -q 'armynet t=0 launch' $f"
ck "t1 launched one helper from the install folder" "[ \$(grep -c 'armynet t=1 launch started: .*Apexhist.lane-hist' $f) = 1 ]"
ck "the serve took t0" "grep -q 'bridge folder .*armynet-t0' $out-serve.log"
ck "the serve never took t1" "! grep -q 'bridge folder .*armynet-t1' $out-serve.log"
ck "t0 static says M external, t1 M model" "grep -qx 'M external' $W/lane-hist/armynet-t0/armynet_static.txt && grep -qx 'M model' $W/lane-hist/armynet-t1/armynet_static.txt"
ck "t1 has one writer: helper log only, no serve output there" "[ -f $W/lane-hist/armynet-t1/serve.log ] && ! grep -q 'armynet-t1' $out-serve.log"
for t in 0 1; do
    last=$(grep -o "armynet t=$t f=[0-9]* held=[0-9]* applied=[0-9]* lastOrders=[-0-9]*" $f | tail -1)
    echo "      $last"
    fr=$(echo "$last" | sed -E 's/.* f=([0-9]+) .*/\1/'); lo=$(echo "$last" | sed -E 's/.*lastOrders=(-?[0-9]+)/\1/')
    ck "t$t served to the end (orders at $lo of $fr)" "[ -n '$lo' ] && [ $lo -ge \$(( $fr - 600 )) ]"
done
left=$(powershell -NoProfile -Command "@(Get-CimInstance Win32_Process -Filter \"Name='armynet.exe'\" | Where-Object { \$_.CommandLine -match 'Apexhist' }).Count")
ck "no helper of this test left ($left)" "[ '${left//[$'\r\n ']}' = 0 ]"
echo "lock seat test: $pass PASS, $fail FAIL"
[ $fail = 0 ]
