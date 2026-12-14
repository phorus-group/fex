# fex

[![GitHub license](https://img.shields.io/badge/license-MIT-blue.svg?style=flat)](../LICENSE)

Fork of [FEX](https://github.com/FEX-Emu/FEX) that runs x86 Windows programs in Wine on Apple
silicon Macs. Used by the Apple silicon engine of [Tannin](https://github.com/phorus-group/tannin).

---

## Table of contents

- [Getting started](#getting-started)
- [Building](#building)
- [Building and contributing](#building-and-contributing)
- [Authors and acknowledgment](#authors-and-acknowledgment)

---

## Getting started

Download the latest build from the [releases](https://github.com/phorus-group/fex/releases).

For FEX itself, see its [Readme](../Readme.md).

## Building

On an Apple silicon Mac with Xcode:

```bash
brew install cmake ninja jq
git submodule update --init --recursive --depth 1
.github/scripts/fetch-input.sh llvm-mingw toolchain
LLVM_MINGW=$PWD/toolchain/llvm-mingw DESTDIR=$PWD/stage .github/scripts/build-macos.sh
```

## Building and contributing

See [Contributing guidelines](CONTRIBUTING.md).

## Authors and acknowledgment

FEX is developed by the [FEX-Emu](https://github.com/FEX-Emu) team, and its macOS support by
[Alexander Theißen](https://github.com/athei/FEX). The fork is maintained by the
[Phorus Group](https://phorus.group) team.
