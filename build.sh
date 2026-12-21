#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
rev=3237c1496bb7566637d2bacf51c67d8c984d4e56
mkdir -p build
if [ ! -d build/rattle-src ]; then
  git clone --filter=blob:none --no-checkout https://github.com/anthropics/rattle build/rattle-src
  git -C build/rattle-src sparse-checkout set --no-cone '/*' '!/antt/mathlib/'
  git -C build/rattle-src checkout "$rev"
fi
docker volume create rattle-work > /dev/null
docker run --rm -v "$PWD/build/rattle-src:/src:ro" -v rattle-work:/work rust:1-slim-bookworm bash -c '
  [ -x /work/target/release/antt ] || {
    cd /src/antt
    rustup toolchain install nightly-2026-08-15 --profile minimal
    CARGO_TARGET_DIR=/work/target cargo build --release --package antt --locked
  }'
docker run --rm -v "$PWD/build/rattle-src:/src:ro" -v "$PWD:/hls:ro" -v "$PWD/build:/out" \
  -v rattle-work:/work rust:1-slim-bookworm /hls/tools/stage0-run.sh
