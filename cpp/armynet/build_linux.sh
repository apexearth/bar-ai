#!/bin/bash
# Linux build of the helper (armynet) and its parity tool, inside the engine's own Linux build image so the glibc
# baseline is the engine's. ONNX Runtime 1.21.0 from the same NuGet package as Windows (runtimes/linux-x64).
# Output in runtime/armynet/native-linux/, libonnxruntime.so beside the binaries (rpath $ORIGIN).
#   bash cpp/armynet/build_linux.sh
set -e
cd "$(dirname "$0")/../.."
IMG=$(docker images --format "{{.Repository}}:{{.Tag}} {{.ID}}" | awk '/recoil-build-amd64-linux/ {print $2; exit}')
[ -n "$IMG" ] || { echo "no recoil-build-amd64-linux image"; exit 1; }
mkdir -p runtime/armynet/native-linux
cp vendor/ort-1.21.0/runtimes/linux-x64/native/libonnxruntime.so runtime/armynet/native-linux/
cp vendor/ort-1.21.0/runtimes/linux-x64/native/libonnxruntime.so runtime/armynet/native-linux/libonnxruntime.so.1   # its soname
MSYS_NO_PATHCONV=1 docker run --rm -v "$(pwd -W)":/src -w /src "$IMG" bash -c '
set -e
ORT=vendor/ort-1.21.0
OUT=runtime/armynet/native-linux
CF="-std=c++17 -O2 -fno-fast-math -ffp-contract=off -I$ORT/build/native/include -pthread"
LIB="npmath state livedefs history inputs model server zones zone_serve"
mkdir -p $OUT/obj
for f in $LIB parity helper m3parity; do g++-13 $CF -c cpp/armynet/$f.cpp -o $OUT/obj/$f.o; done
OBJ=$(for f in $LIB; do printf "%s " $OUT/obj/$f.o; done)
g++-13 -o $OUT/parity $OUT/obj/parity.o $OBJ -L$OUT -l:libonnxruntime.so -Wl,-rpath,\$ORIGIN -pthread -static-libstdc++ -static-libgcc
g++-13 -o $OUT/armynet $OUT/obj/helper.o $OBJ -L$OUT -l:libonnxruntime.so -Wl,-rpath,\$ORIGIN -pthread -static-libstdc++ -static-libgcc
g++-13 -o $OUT/m3parity $OUT/obj/m3parity.o $OBJ -L$OUT -l:libonnxruntime.so -Wl,-rpath,\$ORIGIN -pthread -static-libstdc++ -static-libgcc
g++-13 --version | head -1
ldd --version | head -1
echo built
'
