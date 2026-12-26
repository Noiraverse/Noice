#!/bin/bash
# Builds Noice's programs and the rivals' for Windows: bench/build.sh NOIRA, with the path of Noira's compiler. The rivals and everything they
# need come from their own pages or from MSYS2, are checked, and stay in build/rivals. The programs end up in build/bench. Nothing is installed.
#
# On Windows it runs in Git Bash and brings a compiler with it, about 1 GB unpacked. On Linux it needs g++-mingw-w64-x86-64-posix, curl, unzip
# and zstd.
set -e
bench=$(cd "$(dirname "$0")" && pwd); noira=$(realpath "$1"); build=$bench/../build; out=$build/bench; own=$bench/rivals
case "$(uname -s)" in MINGW* | MSYS*) windows=1 ;; *) windows=0 ;; esac
rm -f "$out"/*.exe "$out"/qt/*.exe
mkdir -p "$out/qt/platforms" "$out/qt/styles" "$build/rivals/o"; cd "$build/rivals"

fetch() { [ -f "$1" ] || curl -fsSL -o "$1" "$2"; echo "$3  $1" | sha256sum -c --quiet -; }
fetch raylib.zip https://github.com/raysan5/raylib/releases/download/6.2/raylib-6.2_win64_mingw-w64.zip 48ba378d100fe7e13fc2c35d708764b855b815596f3b0a31746e37259283961f
fetch imgui.tar.gz https://github.com/ocornut/imgui/archive/refs/tags/v1.93.1.tar.gz ab054563b427b32d3096a1bd975813d355aaabecfeb537f13cfda9d1dedfe2af
fetch vulkan.tar.gz https://github.com/KhronosGroup/Vulkan-Headers/archive/refs/tags/v1.4.309.tar.gz 437925ada160d86ed763d29dcb9318c1bb0d024d7deaf77bc7c170b8eb6b6f10
fetch stb_image.h https://raw.githubusercontent.com/nothings/stb/master/stb_image.h dfc2aadda6295f67f677587773f25e5bf8c8ad427ed0db7c518525c91e72e020
# DejaVu Sans, for all of them.
fetch font.zip https://github.com/dejavu-fonts/dejavu-fonts/releases/download/version_2_37/dejavu-sans-ttf-2.37.zip 5c6e497a2f36552cb5ffb112c413a6af39c0f3c47653662b90b4fa6499822fd7
[ -f font.ttf ] || { unzip -qoj font.zip dejavu-sans-ttf-2.37/ttf/DejaVuSans.ttf; mv DejaVuSans.ttf font.ttf; }
# Packages of MSYS2: Qt with what it needs, and on Windows also a compiler.
package() { fetch "$1.tar.zst" "https://repo.msys2.org/mingw/ucrt64/mingw-w64-ucrt-x86_64-$1-any.pkg.tar.zst" "$2"; }
package qt6-base-6.12.1-3 78eef8bc53a20ef17911e64dc968558acbf6c9eb7c5d8f6e2b618cf39e08940f
package graphite2-1.3.15-1 34ca1f88bff10ef182a6b1c8e5622d5029f13b05748e361af13b552b422ea849
package icu-79.1-1 cad5bd462c47590c20431d6d4925ea1b4708be4f9fa491bafd91dbf927ca12f4
package md4c-0.6.0-1 a8e5aa7b84ba26047dad56301e821fb4efbed4ced9fce83cd86377a175172476
package gettext-runtime-1.0-1 ba693dda4ac375af76ce481ff3a6e7481286546cc7dc6d56c7021dae34084157
package double-conversion-3.4.0-1 b3abc4326bc695fe97cf29389513badf65a1ac3dc2841c71a1340edd483af17c
package freetype-2.15.0-1 a9a691f71d1a553099c54ca666e611abfb2b4ff08dae24f2a5af72e22a7e5feb
package glib2-2.90.3-1 4ac92b7196ad96467ce4606133bcc116dc22de52035bba3f1979ed9780105701
package pcre2-10.50-2 27d024ddb232d43f899f7f0e858a27606d4948b97b206d9cd1046b0bffc3e9c2
package libwinpthread-14.0.0.r777.g38da246f8-2 521ff237e112e56378d0a29457e88dabdccc1d8d1718d26cd813ab22e25ea875
package zlib-1.4-3 6fdf77245cf360cb487e5494178092fc6108fdc6271f8c058af84cf679be9356
package harfbuzz-15.2.0-3 0d6a8f5154759e8f16c2ab7ec1b45905459d12a73a14db3ccdf23e21b4a7117f
package libpng-1.6.59-2 6cc296f5029220e1a226c4bc50294212b20ab8fcabeb00b5a002667f4a882edc
package bzip2-1.0.8-4 f03a2174034ddd2d96cecd34f617c5f8e2ef86c812b8d2bb3b8875257f2c8bfa
package libiconv-1.19.1-1 8a45dc317a285a036bddd79e01505d67b79e44ff49fc3f6e7177a5ea98d098cf
package brotli-1.2.1-2 bbb3902c8d814bb32e8dee71859ec8742f74ed94ef3e8d2da23518caf329e168
package libb2-0.98.1-3 dfb554635119d3c46adb00c9d0c589bb38d1cb0781b10ecf31de07ce388bd0c0
package zstd-1.6.0-1 d3595d9ea9f2f8dc40c497c7386a4a666479833d9b46cc3a4ea8b70cf524e0e5
package libgcc-16.2.0-8 433e7e569d38ceae215c996aa60ed3c0a554c83e021799d942895ab2bf47f517
package libstdc++-16.2.0-8 6da2ca3989e0f9c35ba9e7caad102a4d616d579985c68dd0f03169c950a524af
if [ $windows = 1 ]; then
  package gcc-16.2.0-8 b2c6512797a4c1f359c9aef077225b9584f2db0bc481e0c86e8df830bbf3e77f
  package binutils-2.47-5 5a7d1127df76c2a06e37659cee57b18a3e4a59b2714e71469aa90049831a667d
  package crt-14.0.0.r777.g38da246f8-2 70e07cad0db01e5f2d8a84a8c30df1704a7e9e470af3eb887d08cdb6648ef8a5
  package headers-14.0.0.r777.g38da246f8-2 b4e4ac07e2985c7e9e8c2a2f012ab01bc868f2e7bf8e981d9fe24fffd2283468
  package winpthreads-14.0.0.r777.g38da246f8-2 69f8c86b48ef19de90537423be321ce315bb0342213532b448330a48d1408f79
  package gmp-6.3.0-3 c9b9a57e997e450ce420adc8878aac8a5625b918f40eba399a38b0d2cbc5aa91
  package mpfr-4.2.2-5 54a8730cade5b615ad4c8dd8eb7eb3e064d69ad830b047f6b31c5e8c7d7b30ff
  package mpc-1.4.1-1 f06556e811c711ce91609484e31d358e4f495811ba29813bf2284a3b236d82ce
  package isl-0.28-1 8594e01a253d5a72646c586cf5a1626c1b1c2be7c30060fe67abd9bebe3fe223
  package windows-default-manifest-20260815-1 b39039f754a600cc0dec49df7d675a59a3cb2b63691d91b4ae60735ee7075eca
fi
[ -d raylib ] || { unzip -q raylib.zip; mv raylib-6.2_win64_mingw-w64 raylib; }
[ -d imgui ] || { mkdir imgui; tar xzf imgui.tar.gz -C imgui --strip-components=1; }
[ -d vulkan ] || { mkdir vulkan; tar xzf vulkan.tar.gz -C vulkan --strip-components=1; }
if [ ! -d ucrt64 ]; then
  for file in *.tar.zst; do
    if [ $windows = 1 ]; then /c/Windows/System32/tar.exe -xf "$file"; else tar --zstd -xf "$file"; fi
  done
fi

if [ $windows = 1 ]; then export PATH="$PWD/ucrt64/bin:$PATH"; compiler=g++; dump=objdump; else compiler=x86_64-w64-mingw32-g++-posix; dump=x86_64-w64-mingw32-objdump; fi
cpp="$compiler -O2 -w -s"
static="$cpp -static -I$own -I. -Iimgui -Iimgui/backends -Ivulkan/include -Iraylib/include -DIMGUI_IMPL_VULKAN_NO_PROTOTYPES -DVK_USE_PLATFORM_WIN32_KHR"
for file in imgui imgui_draw imgui_tables imgui_widgets backends/imgui_impl_win32 backends/imgui_impl_dx11 backends/imgui_impl_opengl3 backends/imgui_impl_vulkan; do
  [ -f "o/$(basename $file).o" ] || $static -c imgui/$file.cpp -o "o/$(basename $file).o" &
done
wait
drawn="-ld3d11 -ldxgi -ld3dcompiler -ldxguid -lopengl32 -lgdi32 -ldwmapi -limm32"
$static "$own/imgui.cpp" o/imgui*.o $drawn -o "$out/imgui.exe" &
$static -mwindows "$own/app_imgui.cpp" o/imgui*.o $drawn -o "$out/app-imgui.exe" &
$static "$own/raylib.cpp" raylib/lib/libraylib.a -lopengl32 -lgdi32 -lwinmm -o "$out/raylib.exe" &
$static -mwindows "$own/app_raylib.cpp" "$own/app_clock.cpp" raylib/lib/libraylib.a -lopengl32 -lgdi32 -lwinmm -o "$out/app-raylib.exe" &
wait
$static -mwindows "$own/app_win32.cpp" -lgdi32 -o "$out/app-win32.exe" &
i=ucrt64/include/qt6; qt="$cpp -std=c++17 -DUNICODE -I$own -I$i -I$i/QtCore -I$i/QtGui -I$i/QtWidgets -I$i/QtOpenGL -I$i/QtOpenGLWidgets"
lib() { for name in "$@"; do echo "ucrt64/lib/libQt6$name.dll.a"; done; }
$qt "$own/qt.cpp" $(lib OpenGLWidgets OpenGL Widgets Gui Core) -o "$out/qt/qt.exe" &
$qt -mwindows "$own/app_qt.cpp" $(lib Widgets Gui Core) -o "$out/qt/app-qt.exe" &

# Noira looks for the library next to the program.
mkdir -p "$build/bench-noice"; rm -rf "$build/bench-noice/libraries"; cp -r "$bench/../libraries" "$build/bench-noice/"; cp "$bench"/*.na "$build/bench-noice/"
"$noira" build "$build/bench-noice/scenes.na" --for windows --out "$out/noice.exe"
"$noira" build "$build/bench-noice/app.na" --for windows --window --out "$out/app-noice.exe"
wait

for name in imgui app-imgui raylib app-raylib app-win32 qt/qt qt/app-qt noice app-noice; do
  [ -f "$out/$name.exe" ] || { echo "$name.exe was not built"; exit 1; }
done

cp "$bench/measure.py" "$bench/cat.png" "$bench/../build/rivals/font.ttf" "$out/"
cp ucrt64/share/qt6/plugins/platforms/qwindows.dll "$out/qt/platforms/"; cp ucrt64/share/qt6/plugins/styles/qmodernwindowsstyle.dll "$out/qt/styles/"
# Every library that Qt needs, and those that these need.
again=1
while [ $again = 1 ]; do
  again=0
  for name in $($dump -p "$out"/qt/*.exe "$out"/qt/*.dll "$out"/qt/*/*.dll 2>/dev/null | sed -n 's/.*DLL Name: //p' | sort -u); do
    if [ ! -f "$out/qt/$name" ] && [ -f "ucrt64/bin/$name" ]; then cp "ucrt64/bin/$name" "$out/qt/"; again=1; fi
  done
done
ls -l "$out" | awk 'NR > 1 { print $5, $9 }'
