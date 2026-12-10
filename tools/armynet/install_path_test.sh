#!/bin/bash
# The army model launched the way a release installs it: armynet-launch.txt and armynet/ beside SkirmishAI.dll in the
# engine's AI folder, nothing in the writable folder. Uses lane hist (this session's), loaded with lane armynet's
# DLL, scripts and config; the strength lanes are not touched.
#   bash tools/armynet/install_path_test.sh [size] [per-side] [minutes]      default 1.6M 1 3
cd "$(dirname "$0")/../.."
SIZE=${1:-1.6M}; PS=${2:-1}; MIN=${3:-3}
E="$LOCALAPPDATA/Programs/Beyond-All-Reason/data/engine/recoil_2026.09.03/AI/Skirmish"
SRC=$E/Apexarmynet/lane-armynet; DST=$E/Apexhist/lane-hist
DLL=vendor/engine/build-armynet/AI/Skirmish/BARb/data/SkirmishAI.dll
rm -rf "$DST/script" "$DST/config" "$DST/armynet"
cp -r "$SRC/script" "$SRC/config" "$DST/"
cp "$SRC/AIOptions.lua" "$DST/"
cp "$DLL" "$DST/SkirmishAI.dll"
cp -r runtime/armynet/release-pkg/armynet "$DST/armynet"
cp runtime/armynet/release-pkg/armynet-launch.txt "$DST/armynet-launch.txt"
W=matches/_engine-hist/AI/Skirmish/Apexhist/lane-hist
rm -f "$W/armynet-launch.txt" matches/_engine-hist/AI/Skirmish/Apexhist/armynet-launch.txt
out=matches/install-path-$SIZE-$PS
rm -rf $out
BARAI_LANE=hist BARAI_ABSENT=1 python tools/run_match.py --a Apexhist:lane-hist --b Apexhist:lane-hist --per-side $PS \
    --map "Comet Catcher Remake 1.8" --minutes $MIN --seed 1 --speed 1 --handicap 50,50 \
    --ai-option armynet=$SIZE --ai-option-b armynet=$SIZE --out $out > $out.log 2>&1
f=$out/infolog.txt
echo "seats: $(grep -c 'bridge on dir' $f)  launched: $(grep -c 'armynet t=[0-9]* launch ' $f)  no-file: $(grep -c 'no armynet-launch.txt' $f)"
grep -h "armynet t=[0-9]* launch " $f | cut -c1-220 | head -2
grep -o "apex: armynet t=[0-9]* f=[0-9]* held=[0-9]* applied=[0-9]* lastOrders=[-0-9]*" $f | tail -$((PS * 2))
grep -h "^model\|^minute" matches/_engine-hist/AI/Skirmish/Apexhist/lane-hist/armynet-t*/serve.log 2>/dev/null | head -4
echo "helpers left: $(tasklist | grep -ci '^armynet.exe')"
python tools/armynet/seat_check.py $out --install "$DST" --size $SIZE --write-dir matches/_engine-hist | tail -1
