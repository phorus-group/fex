#!/bin/bash
# Packs an install tree of build-macos.sh into fex-<version>-<arch>.tar.xz: the tree in stage/, the
# licence files of FEX, of the libraries compiled into its DLLs and of llvm-mingw in src/, and the
# version, architecture and commit in release.json. SoftFloat's licence comes from the first comment
# of its header.
#   pack-release.sh <version> <install tree> <output folder>
set -euo pipefail

version="$1" stage="$2" dist="$3"
ARCH="${ARCH:-arm64}"
LLVM_MINGW="${LLVM_MINGW:?LLVM_MINGW is the llvm-mingw folder}"
FEX_SRC="${FEX_SRC:-$(cd "$(dirname "$0")/../.." && pwd)}"
mkdir -p "$dist"
out="$(mktemp -d "$dist/.pack.XXXXXX")"
mkdir -p "$out/src"
cp -R "$stage" "$out/stage"
cp "$FEX_SRC/LICENSE" "$out/src/"
for file in External/cephes/LICENSE External/fmt/LICENSE External/range-v3/LICENSE.txt \
  External/rpmalloc/LICENSE External/tiny-json/LICENSE External/unordered_dense/LICENSE \
  External/xxhash/LICENSE Source/Common/cpp-optparse/LICENSE; do
  name="$(basename "$(dirname "$file")")"
  mkdir -p "$out/src/$name"
  cp "$FEX_SRC/$file" "$out/src/$name/"
done
mkdir -p "$out/src/SoftFloat-3e" "$out/src/llvm-mingw"
awk '/^\/\*=/ {text = 1; next} /=\*\// {exit} text' "$FEX_SRC/External/SoftFloat-3e/include/SoftFloat-3e/softfloat.h" \
  > "$out/src/SoftFloat-3e/LICENSE"
grep -q 'Redistributions in binary form' "$out/src/SoftFloat-3e/LICENSE"
cp "$LLVM_MINGW/LICENSE.TXT" "$out/src/llvm-mingw/"
jq -n --arg version "$version" --arg arch "$ARCH" --arg commit "$(git -C "$FEX_SRC" rev-parse HEAD)" \
  '{version: $version, arch: $arch, commit: $commit}' > "$out/release.json"
file="$dist/fex-$version-$ARCH.tar.xz"
rm -f "$file"
tar -cf - -C "$out" . | xz -T0 > "$file"
rm -rf "$out"
echo "$file"
