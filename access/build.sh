#!/bin/bash
# Builds the helper for Linux and Windows from the pinned sources, and packs each with the licenses of all its parts.
# Run it on Linux with rustup and mingw-w64 (Ubuntu: sudo apt install gcc-mingw-w64-x86-64). It writes into `out`:
#
#   noice_access-VERSION-linux-x64.tar.gz    libnoice_access.so, LICENSES.txt
#   noice_access-VERSION-windows-x64.zip     noice_access.dll, LICENSES.txt
#   noi.txt                                  the lines for Noice's noi.txt, with the fingerprints of the two archives
#
# The same sources give the same archives, byte for byte, wherever they are built.
set -euo pipefail
cd "$(dirname "$0")"
version=$(sed -n 's/^version = "\(.*\)"/\1/p' Cargo.toml | head -1)
release=${1:-https://github.com/Noiraverse/Noice/releases/download/access-$version}
home=${CARGO_HOME:-$HOME/.cargo}
# No folder names of this machine in the files.
export RUSTFLAGS="--remap-path-prefix=$home=/cargo --remap-path-prefix=$(pwd)=/noice_access --remap-path-prefix=$(rustc --print sysroot)=/rust"
export CARGO_TARGET_DIR=${CARGO_TARGET_DIR:-$(pwd)/target}/packed
export SOURCE_DATE_EPOCH=0
rm -rf out && mkdir -p out/linux out/windows
for target in x86_64-unknown-linux-gnu x86_64-pc-windows-gnu; do
  cargo build --release --locked --target $target
done
cp "$CARGO_TARGET_DIR/x86_64-unknown-linux-gnu/release/libnoice_access.so" out/linux/
cp "$CARGO_TARGET_DIR/x86_64-pc-windows-gnu/release/noice_access.dll" out/windows/
python3 licenses.py x86_64-unknown-linux-gnu > out/linux/LICENSES.txt
python3 licenses.py x86_64-pc-windows-gnu > out/windows/LICENSES.txt
linux=noice_access-$version-linux-x64.tar.gz
windows=noice_access-$version-windows-x64.zip
tar --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner -C out/linux -cf - LICENSES.txt libnoice_access.so | gzip -n -9 > out/$linux
python3 - out/windows out/$windows <<'PACK'
import sys, zipfile
folder, name = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(name, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    for file in ["LICENSES.txt", "noice_access.dll"]:
        info = zipfile.ZipInfo(file, (1980, 1, 1, 0, 0, 0))
        info.compress_type = zipfile.ZIP_DEFLATED
        info.external_attr = 0o644 << 16
        z.writestr(info, open(folder + "/" + file, "rb").read())
PACK
{
  echo "library noice_access $version"
  echo "  linux $(sha256sum out/$linux | cut -d' ' -f1) libnoice_access.so LICENSES.txt as noice_access-licenses.txt from $release/$linux"
  echo "  windows $(sha256sum out/$windows | cut -d' ' -f1) noice_access.dll LICENSES.txt as noice_access-licenses.txt from $release/$windows"
} > out/noi.txt
ls -l out/$linux out/$windows out/linux out/windows
cat out/noi.txt
