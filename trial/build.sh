#!/bin/sh
# Builds the project manager and its check with the trial compiler. `use` only finds files in the same folder, so all of
# them are copied to one.
set -e
cd "$(dirname "$0")/.."
mkdir -p build/manager
cp source/noice.na source/pixel.na source/letters.txt trial/*.na trial/art.txt build/manager/
for name in projects check; do
  build/trialc.exe build build/manager/$name.na --out build/manager/$name.exe
done
