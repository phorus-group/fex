# Contributing guidelines

There are two main ways to contribute to the fork: submitting issues and submitting
fixes/changes/improvements via pull requests.

## Submitting issues

Submit issues [here](https://github.com/phorus-group/fex/issues). A bug that also happens with
upstream FEX belongs in [FEX's issues](https://github.com/FEX-Emu/FEX/issues).

* Search for existing issues to avoid reporting duplicates.
* Test it against the most recent commit of `main`. It might have been already fixed.
* Include the Wine log of the program and the commit of this fork it ran with.

## Submitting PRs

Submit PRs [here](https://github.com/phorus-group/fex/pulls).

* All development is performed in the `main` branch. Base PRs against `main`.
* A merge of an upstream release is one PR from `merge/<upstream tag>` to `main`. Its commit message
  lists each conflict and how it was fixed.
* Follow the conventions in [conventions/](conventions/), read in full as [AGENTS.md](AGENTS.md)
  says.

## Building

See [Building](README.md#building).

## Contacting maintainers

* If something cannot be done, is not convenient, or does not work: submit an [issue](#submitting-issues).
* @irios-phorus
