# hongkailiu.github.io — built site for hliu.ca

This branch (`pages`) is the **built static site** for [hliu.ca](https://www.hliu.ca), served by GitHub Pages. Do not edit anything here by hand — everything except a couple of branch-level housekeeping files is replaced by each release.

- **Source:** `master` in this repo (same repo, default branch) — an Astro site, migrated 2026-12-31 from `test-nodejs/home-astro` via `git subtree split`, history preserved.
- **How it's built & published:** `make build` (stamps `version.json` from `git describe`) → `make release` (syncs `dist/` onto a worktree of this branch, commits, pushes).
- **Ledger:** `git log pages` is the deployment history — one commit per release.
- **Provenance:** `version.json` records the build version (`git describe`) and UTC build time.
- This file is excluded from the build sync (as is `.gitignore`); the release never touches it.
