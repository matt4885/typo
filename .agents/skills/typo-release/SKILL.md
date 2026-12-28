---
name: typo-release
description: >-
  Prepare, verify, tag, publish, and monitor a Typo release (vX.Y.Z).
  Use this skill whenever the user asks to prepare, cut, bump, tag, or publish a new Typo release.
---

# Typo Release Runbook

Follow this exact checklist for every Typo release so version strings, changelog entries, GitHub Release notes, and cross-platform binary archives stay consistent.

## 1. Choose the Version (`X.Y.Z`)

1. Inspect the latest release and pending changes:
   - `git tag --sort=-v:refname | head -n 5`
   - Read `[Unreleased]` in `CHANGELOG.md`.
2. Pick the next SemVer version:
   - **Minor (`0.(Y+1).0`)** for new features or major performance/architecture milestones.
   - **Patch (`0.Y.(Z+1)`)** for bug fixes, toolchain bumps, or CI/reliability maintenance.

## 2. Bump Version References & Release Docs

Update every version reference (verify none are missed with `grep -rn "<prev-version>" app/ pkg/ docs/ README.md`):

1. `pkg/typo/cli/cli.blood` — update `banner()` (`"typo X.Y.Z (Emacs ergonomics, Helix glass — built in Blood)\n"`).
2. `pkg/typo/cli/cli_tests.blood` — update `assert banner().contains("typo X.Y.Z")`.
3. `pkg/typo/server/config.blood` — update `format_health_report` (`"typo X.Y.Z health check\n\n"`).
4. `CHANGELOG.md` — promote `## [Unreleased]` to `## [X.Y.Z] - YYYY-MM-DD`, leaving a fresh empty `## [Unreleased]` section at the top.
5. `README.md` — for minor/major releases (or toolchain version changes), ensure highlights, keybinding cheat sheet, and Blood version requirement match the release, since `.github/workflows/release.yml` packages `README.md` and `CHANGELOG.md` into every release tarball.

## 3. Local Verification, Release Binary Smoke Test & Local Install

Run the full validation suite matching `AGENTS.md` and `.github/workflows/release.yml`, then install the verified release binary locally:

```sh
blood check
blood lint typo.core typo.proto typo.std typo.server typo.tui typo.cli typo custom_typo custom_typo.plugins
blood test
blood build typo.main --release -o ./typo
./typo --version
./typo --health
install -Dm755 ./typo ~/.local/bin/typo
```

Confirm:
- `blood check` succeeds, `blood lint` reports `0 lint findings`, and `blood test` passes 100%.
- `--version` prints `typo X.Y.Z ...` and `--health` prints `typo X.Y.Z health check`.
- `~/.local/bin/typo` is updated to the new `X.Y.Z` release binary.

## 4. Commit Release Preparation

Stage only the release-prep files and commit:

```sh
git commit -m "chore(release): prepare vX.Y.Z"
```

If the user only asked to *prepare* the release, stop here and ask before pushing/publishing. If the user asked to publish as well, continue to Step 5.

## 5. Tag, Push & Publish GitHub Release

1. Create an annotated tag on the verified release commit and push both `main` and the tag:
   ```sh
   git tag -a vX.Y.Z -m "Release vX.Y.Z"
   git push origin main vX.Y.Z
   ```
   *(Using an annotated tag keeps local and remote tags in sync, works with `git describe`, and pins the exact commit tested locally.)*
2. Write release notes to a temporary scratch file following the repo format:
   - Short lead summary paragraph (including Blood toolchain version)
   - `## Highlights` (or `## What's Fixed` for patch releases) grouped cleanly
   - `## Installation` snippet referencing `typo-vX.Y.Z-<platform>.tar.gz`, macOS quarantine note, WSL2 note, and Blood source-build requirement
   - `**Full Changelog**: https://github.com/matt4885/typo/compare/v<PREV>...vX.Y.Z`
3. Publish the GitHub release (this triggers `.github/workflows/release.yml`):
   ```sh
   gh release create vX.Y.Z --title "Typo vX.Y.Z" --notes-file <notes-file>
   ```

## 6. Monitor Workflows Until Green

1. Find the triggered `Release` (and `CI`) run IDs:
   ```sh
   gh run list --limit 4 --json databaseId,workflowName,displayTitle,status,conclusion
   ```
2. Watch the `Release` workflow until completion:
   ```sh
   gh run watch <release-run-id> --interval 15 --exit-status
   ```
3. **Handling transient failures**:
   - Inspect failures via `gh api --allow-escape-sequences repos/matt4885/typo/actions/jobs/<job-id>/logs`.
   - If a Linux job fails transiently while `Build (macos-arm64)` is queued or running, let `Build (macos-arm64)` finish first so it keeps its macOS runner slot and artifact, then run `gh run rerun <release-run-id> --failed` and watch again.

## 7. Verify Final Release Assets

Confirm all 4 expected assets are attached to `vX.Y.Z`:

```sh
gh release view vX.Y.Z --json name,tagName,url,assets
```

Verify presence of:
- `typo-vX.Y.Z-linux-x86_64.tar.gz`
- `typo-vX.Y.Z-linux-arm64.tar.gz`
- `typo-vX.Y.Z-macos-arm64.tar.gz`
- `SHA256SUMS.txt`
