#!/bin/bash
# The Linux helper against serve on the 600 captured states (live E lines), G2 and S2 10k: the same check as the
# Windows parity (runtime/armynet/kd/live_parity.sh), arrays (layer 1) and orders files (layer 2), run in a Debian container (python:3.12-slim, already here; the helper uses none of its Python)
# Writes runtime/armynet/native-linux/parity-live-{g2,s2}.out.
#   bash cpp/armynet/linux_parity.sh
cd "$(dirname "$0")/../.."
K=armawac,armfav,armflea,armpeep,armpt,armsh,armspy,corawac,corfav,corfink,corpt,corsh,corspy,legaspy,legnavyaaship,legnavyscout,legscout,legsnapper,legwhisper
MSYS_NO_PATHCONV=1 docker run --rm -e BARAI_ABSENT=1 -v "$(pwd -W)":/src -w /src python:3.12-slim bash -c "
KD=runtime/armynet/kd
for m in g2:runtime/armynet/g2-onnx s2:\$KD/s2-10k-onnx; do
    n=\${m%%:*}; md=\${m#*:}
    runtime/armynet/native-linux/parity --states \$KD/states-blitz2-t1-live --dump \$KD/dump-\$n-live \
        --orders \$KD/replay-\$n-live --model \$md --threads 1 --keep $K > runtime/armynet/native-linux/parity-live-\$n.out 2>&1
    echo \"parity \$n exit \$?: \$(grep 'orders files' runtime/armynet/native-linux/parity-live-\$n.out)\"
done
ldd --version | head -1
"
