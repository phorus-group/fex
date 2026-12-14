# Branches and merges

## Rules

- `upstream` follows FEX's `main` and has no other commits.
- `main` is the default branch. Upstream files change on `main` only through merges, through commits
  copied from Mach9's branch `macos-patched` and through commits that a feature of this fork needs.
- Phorus Group's own files are in `.github/`: `README.md`, `CONTRIBUTING.md`, `AGENTS.md`,
  `CODEOWNERS`, `actionlint.yaml`, `build-inputs.json`, `conventions/`, `scripts/` and the workflows
  `ci-assistant.yml`, `default.yml`, `draft-release.yml`, `release-reminder.yml` and `release.yml`.
  The other workflows and `ISSUE_TEMPLATE/` are upstream's.
- Upstream's workflows are disabled in the Actions settings of this repository. A workflow that a
  merge adds is disabled too.
- A merge of an upstream release is one pull request from `merge/<upstream tag>` to `main`, made with
  `git merge <upstream tag>`. Its commit message lists each conflict and how it was fixed. The tag is
  pushed too, because "Draft Release" takes the version from it.
- Mach9 rebases `macos-patched`. Its new commits are copied one by one with `git cherry-pick`, never
  merged.
- A merge is done when the build passes and a 64-bit Windows program starts in Wine on an Apple
  silicon Mac.
- Commits copied from another repository keep their author, author date and message. The commits of
  Mach9's branch are MIT, the licence of FEX.
- A release is made with "Draft Release" from `main` and published by a person. Its name is the
  upstream version of the source followed by the CalVer, and "Release Build" uploads its files.
