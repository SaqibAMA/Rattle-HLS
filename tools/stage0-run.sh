#!/bin/bash
set -euo pipefail
[ -d /work/src ] || cp -a /src /work/src
mkdir -p /work/hls/src
cmp -s /hls/src/main.rt /work/hls/src/main.rt || rm -rf /work/stage0work
cp /hls/src/main.rt /work/hls/src/main.rt
L=/work/src/rattle/library
cat > /work/crates <<LIST
core $L/core/src/lib.rt
os $L/os/src/lib.rt core
access $L/access/src/lib.rt core os
heap $L/heap/src/lib.rt core access os
global $L/global/src/lib.rt core
alloc $L/alloc/src/lib.rt core global
std $L/std/src/lib.rt core access alloc global heap os
hls_server /work/hls/src/main.rt core std
LIST
cd /work/src/rattle
sed -i "s|\"statx\", \"report\" \]|\"statx\", \"report\", $(cat /hls/tools/system-calls.txt) ]|" reference/src/Encoding/Lang.antt
export ANTT=/work/target/release/antt PATH=/work/target/release:$PATH JOBS=${JOBS:-4} JOB_MEMORY=4 WORK=/work/stage0work
reference/stage0/stage0.sh --unproved /work/crates /work/hls_server
cp /work/hls_server /out/hls_server
