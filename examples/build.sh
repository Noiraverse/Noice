#!/bin/sh
# Builds the examples: `sh examples/build.sh NOIRA`. `use` only finds files in the same folder, so all of them are copied
# to build/examples. SDL3.dll has to be in there too when they run.
set -e
noira=${1:-noira}
cd "$(dirname "$0")/.."
mkdir -p build/examples
cp source/*.na source/letters.txt examples/*.na build/examples/
"$noira" build build/examples/menu.na --window --out build/examples/menu.exe
