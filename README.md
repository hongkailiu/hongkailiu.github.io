# hliu.ca (source)

Source of [hliu.ca](https://www.hliu.ca) — a static Astro site (bilingual en/zh, apple.com-inspired). This repo is the default-branch (`master`) home of the source, migrated 2026-12-31 from `test-nodejs/home-astro` via `git subtree split` (history preserved). It is the successor to the Angular `home-ng/` site.

**What lives where:**

- `master` (default branch) — the source you develop. Pushing here does **not** deploy.
- `pages` branch — the built static site, served by GitHub Pages (publishing source: `pages`, folder `/`). This is the deployment ledger: `git log pages` is the history of what hliu.ca served.

## Develop

```bash
npm install
npm run dev       # local dev server
npm run build     # static output in dist/ (not committed)
```

`dist/` is the build output — git-ignored, regenerated on every build, and copied onto the `pages` branch at release time. Do not hand-edit it.

## Release (manual)

Build on `master`, publish `dist/` to `pages`:

```bash
make build        # npm install + astro build, stamps version.json (git describe + UTC)
make release      # sync dist/ onto a worktree of pages, commit, push (deploys)
make smoke        # pre-flight checks: asset hashes, no plaintext email, locales
```

`version.json` is stamped at build time from this repo (`git describe --tags --always --dirty` + UTC) and flowed to `pages` like everything else in `dist/`.

## Notes

- Releases publish `dist/` onto a **persistent sibling worktree** of `pages` (`../hongkailiu.github.io-pages`, override with `make pages_dir=<path>`) — not a temp folder and not a re-clone. The worktree shares this repo's object store (near-zero disk), is reset to `origin/pages` on every release (nothing stale can leak in), is inspectable (`git -C ../hongkailiu.github.io-pages log --oneline` shows the ledger), and is disposable (`git worktree remove ../hongkailiu.github.io-pages` — recreated by `make pages-worktree`). `.git`, `.gitignore` and `README.md` are excluded from the sync so they survive every release.
- Email address is never in plaintext: `gmail.png` image + JS-assembled mailto.
- Asset paths under `/assets/` are frozen (external deep links) — keep byte-identical.
- `public/` is copied verbatim into every build (`.nojekyll`, `404.html`, `assets/`, `favicon.ico`, `CNAME`) — anything there ends up on `pages` after a release.
