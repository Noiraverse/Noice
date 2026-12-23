#!/bin/sh
# Builds the project manager and its tests: `sh manager/build.sh NOIRA`. `use` only finds files in the same folder, so all
# of them are copied to one. SDL3.dll has to be in there too when they run.
set -e
noira=${1:-noira}
cd "$(dirname "$0")/.."
mkdir -p build/manager
cp source/noice.na source/pixel.na source/window.na source/letters.txt manager/*.na manager/art.txt build/manager/
"$noira" build build/manager/projects.na --window --out build/manager/projects.exe
for name in check tests; do
  "$noira" build build/manager/$name.na --out build/manager/$name.exe
done
