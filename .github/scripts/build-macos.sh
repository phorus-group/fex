#!/bin/bash
# Builds FEX's Windows DLLs and their unix libraries for Wine on arm64 macOS and installs them into
# $DESTDIR.
#   LLVM_MINGW  the llvm-mingw folder of a phorus-group/wine-macos-toolchain release
#   FEX_SRC     the FEX source with its submodules, by default the checkout this script is in
#   BUILD_DIR   the build tree, by default build/fex under the current folder
#   DESTDIR     the install tree
#   JOBS        the number of compile jobs, by default one for each core
# Needs the Homebrew packages cmake and ninja. The DLLs have the commit of the source and an empty
# version, because the version FEX takes from git differs between a clone with tags and one without.
set -euo pipefail

LLVM_MINGW="${LLVM_MINGW:?LLVM_MINGW is the llvm-mingw folder}"
FEX_SRC="${FEX_SRC:-$(cd "$(dirname "$0")/../.." && pwd)}"
BUILD_DIR="${BUILD_DIR:-$PWD/build/fex}"
DESTDIR="${DESTDIR:?DESTDIR is the install tree}"
JOBS="${JOBS:-$(sysctl -n hw.ncpu)}"
prefix="$DESTDIR"
# cmake --install puts an exported DESTDIR in front of the prefix.
unset DESTDIR
export PATH="$LLVM_MINGW/bin:$PATH"

rm -rf "$BUILD_DIR" "$prefix"
for target in wow64 arm64ec; do
  case "$target" in
    wow64) triple=aarch64-w64-mingw32 ;;
    arm64ec) triple=arm64ec-w64-mingw32 ;;
  esac
  cmake -S "$FEX_SRC" -B "$BUILD_DIR/$target" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_TOOLCHAIN_FILE="$FEX_SRC/Data/CMake/toolchain_mingw.cmake" \
    -DMINGW_TRIPLE="$triple" \
    -DCMAKE_INSTALL_LIBDIR=lib/wine/aarch64-windows \
    -DCMAKE_SHARED_LINKER_FLAGS_RELEASE=-Wl,--no-insert-timestamp \
    -DENABLE_LTO=False -DENABLE_ASSERTIONS=False -DENABLE_JEMALLOC_GLIBC_ALLOC=False \
    -DBUILD_TESTING=False -DTUNE_ARCH=generic -DTUNE_CPU=none -DRANGES_NATIVE=OFF \
    -DENABLE_CCACHE=OFF -DOVERRIDE_VERSION=
  cmake --build "$BUILD_DIR/$target" --parallel "$JOBS"
  cmake --install "$BUILD_DIR/$target" --prefix "$BUILD_DIR/install"
done

cmake -S "$FEX_SRC/Source/Windows/UnixLib" -B "$BUILD_DIR/unixlib" -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_C_COMPILER=/usr/bin/clang -DCMAKE_CXX_COMPILER=/usr/bin/clang++ \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_INSTALL_LIBDIR=lib/wine/aarch64-unix
cmake --build "$BUILD_DIR/unixlib" --parallel "$JOBS"
cmake --install "$BUILD_DIR/unixlib" --prefix "$BUILD_DIR/install"

for file in aarch64-windows/libwow64fex.dll aarch64-windows/libarm64ecfex.dll \
  aarch64-unix/libwow64fex.so aarch64-unix/libarm64ecfex.so; do
  mkdir -p "$prefix/lib/wine/$(dirname "$file")"
  cp "$BUILD_DIR/install/lib/wine/$file" "$prefix/lib/wine/$file"
done
