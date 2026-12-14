# fex

[![GitHub license](https://img.shields.io/badge/license-MIT-blue.svg?style=flat)](../LICENSE)

Fork of FEX for Wine on Apple silicon Macs, where it translates the x86 code of Windows programs to
arm64.

---

## Table of contents

- [What this fork is](#what-this-fork-is)
- [What the fork changes](#what-the-fork-changes)
- [Branches](#branches)
- [Building](#building)
- [Releases](#releases)
- [Sending a change upstream](#sending-a-change-upstream)
- [Building and contributing](#building-and-contributing)

---

## What this fork is

FEX from https://github.com/FEX-Emu/FEX with its whole history, the commits of Mach9's branch
`macos-patched` of https://github.com/athei/FEX with their authors, and Phorus Group's own commits.
The root of the repository is FEX's tree, with its [Readme.md](../Readme.md) and its
[LICENSE](../LICENSE). Phorus Group's files are the ones listed in
[conventions/01-branches-and-merges.md](conventions/01-branches-and-merges.md), all in this folder.

FEX is under the MIT licence, and each library in `External` keeps its own.

## What the fork changes

Everything outside this list is upstream FEX. Each change is a commit with its author and date in
`git log upstream..main`.

Mach9's commits make FEX's Windows DLLs work in Wine on macOS:

- translated code in memory that macOS lets a thread write or run, and addresses that leave the low
  4 GB to the Windows program
- x86 memory order switched on in the CPU for each thread, when the process has Apple's
  cross-architecture entitlement
- exceptions of x86 code with the codes, addresses and registers Windows gives them
- the x87, MMX and AVX registers kept right when an exception or another thread interrupts a block
- code that a program writes or changes while it runs
- threads and processes that end without waiting for a lock of a thread that was stopped
- entries of the disk cache used only for the code and the protection they were made from

Phorus Group's commits:

| Change | Why |
|---|---|
| Writes to translated code are trapped for whole 16K pages of the Mac, also when only a part of the page has code | A 4K trap has no effect on macOS, and JavaScript engines commit their code memory 4K at a time |
| One 1 GB buffer for translated code from the start | A full buffer is dropped and its code translated again, which stopped large programs for up to 0.7 s |
| A translated block is used again when the program's code comes back unchanged | A write to a page drops the blocks of all code on it |
| Loads and stores of stack memory run without x86 memory order only while no other thread can know the address, for addresses from RSP and from RBP | A thread that waited on a flag in its own frame could see the flag before the data, and code that uses RBP was slow |
| A call records the stack pointer, and a function entered in another way is translated with full order | Hooks and overlays jump into the middle of a function |
| `VectorTSOEnabled` and `MemcpySetTSOEnabled` are on by default, with fewer barriers | Vector loads and `REP MOVS` could read data that another thread was still writing |
| An ordered load from the stack is a plain load with a barrier after it | It can take a value that was just written without waiting for the store |
| The upper half of a YMM register is not written to memory again when it is zero there | Each 128-bit AVX instruction clears it |
| The path of a library is read without the process heap | A thread with the heap's lock and one with FEX's lock waited for each other |
| The handler for faults on the call-return stack does not write to that stack | Another thread can release the stack at that moment, and the process ended |

## Branches

| Branch | What it has |
|---|---|
| `upstream` | FEX's `main` |
| `main` | `upstream`, the copied commits of Mach9 and Phorus Group's commits. The default branch. |
| `merge/<upstream tag>` | One merge of a FEX release into `main`, merged by pull request |

## Building

On an Apple silicon Mac with Xcode, from a clone with its submodules:

```bash
brew install cmake ninja jq
git submodule update --init --recursive --depth 1
.github/scripts/fetch-input.sh llvm-mingw toolchain
LLVM_MINGW=$PWD/toolchain/llvm-mingw DESTDIR=$PWD/stage .github/scripts/build-macos.sh
```

It builds `libarm64ecfex.dll` for 64-bit programs and `libwow64fex.dll` for 32-bit ones with the
llvm-mingw of [phorus-group/wine-macos-toolchain](https://github.com/phorus-group/wine-macos-toolchain)
that `build-inputs.json` names by URL and SHA-256, and the unix library of each one with Xcode's
clang. Two builds of one commit with the same compilers give the same files, in any folder. Wine
loads them as `xtajit64.dll` and `xtajit.dll`.

## Releases

A release is named by FEX's newest upstream tag in the history of `main` and the CalVer of the day,
such as `2612-2026.12.1-<short sha>`. "Draft Release" in the Actions tab makes the draft on `main`,
and publishing it runs "Release Build". That workflow builds FEX for arm64 with
`scripts/build-macos.sh` and uploads `fex-<tag>-arm64.tar.xz` and `SHA256SUMS`. The file has the two
DLLs and their unix libraries in `stage`, the licence files in `src` and the commit it was built
from in `release.json`. Run by hand with a tag, "Release Build" builds a draft from the commit the
draft targets and a published release from its tag, and builds the file only when the release does
not have it.

## Sending a change upstream

FEX's [AGENTS.md](../AGENTS.md) and [CONTRIBUTING.md](../CONTRIBUTING.md) say which changes FEX
takes. [conventions/02-sending-to-fex.md](conventions/02-sending-to-fex.md) has the rules of this
fork.

## Building and contributing

See [Contributing guidelines](CONTRIBUTING.md).

## Authors and acknowledgment

FEX is written by the authors in its history. Its support for Wine on macOS is written by Alexander
Theißen, with parts of the Hadron project. The fork is maintained by the
[Phorus Group](https://phorus.group) team.
