#!/bin/bash
# Build the v0.5.28 SkirmishAI.dll with the three local patches, on a Linux host with Docker.
# Run it in an empty folder: ./build.sh /path/to/engine-patches/local-v0.5.28
# Pins are .github/release.env of the v0.5.28 tag. It builds the release unchanged first as a
# control (only link dates should differ from the released DLL), then with the patches.
set -euo pipefail
PATCHES="$(cd "${1:?patch folder}" && pwd)"
HERE="$PWD"
SRC=engine/AI/Skirmish/BARb
IMG='ghcr.io/beyond-all-reason/recoil-build-amd64-windows@sha256:3ba630ac0c181a95dde522c3a4a81df2302914c7c4e6674e6bde0d4f6bf058ef'
[ -d engine/.git ] || git clone -q --depth 1 --branch 2026.09.03 --recurse-submodules --shallow-submodules --jobs 4 https://github.com/beyond-all-reason/RecoilEngine.git engine
git -C $SRC fetch -q --depth 1 https://github.com/apexearth/CircuitAI.git e8c2d1569ae2bd89118ffb984bd53966a9d5f793
git -C $SRC checkout -q -f --detach FETCH_HEAD
mkdir -p build ccache
make_dll() {
  docker run --rm --cpus=4 --memory=6g \
    -v /etc/passwd:/etc/passwd:ro -v /etc/group:/etc/group:ro --user "$(id -u):$(id -g)" \
    -v "$HERE/engine":/build/src:ro -v "$HERE/ccache":/build/cache -v "$HERE/build":/build/out \
    -e CCACHE_DIR=/build/cache "$IMG" bash -c "
      set -e
      [ -f /build/out/build.ninja ] || /build/src/docker-build-v2/scripts/configure.sh
      ninja -j4 -C /build/out BARb
      x86_64-w64-mingw32-strip -o /build/out/$1 /build/out/AI/Skirmish/BARb/data/SkirmishAI.dll"
}
make_dll SkirmishAI-control.dll
for p in 1-sendresources 2-aimorder 3-dgunff; do git -C $SRC apply "$PATCHES/$p.patch"; done
make_dll SkirmishAI-patched.dll
sha256sum build/SkirmishAI-*.dll
