# AGENTS.md

Guidance for AI agents working in this repository. For release mechanics and
the full history, see [README.md](README.md); this file covers what you need
to work safely and consistently.

## What this repo is

Source of [hliu.ca](https://www.hliu.ca) — a static, bilingual (en/zh)
[Astro](https://astro.build) site. Two-branch layout:

- `master` (default) — the source you develop. Pushing here does **not** deploy.
- `pages` — the built site served by GitHub Pages; the deployment ledger.
  Never hand-edit it or push to it yourself.

## Repo layout

- `src/pages/{en,zh}/` — localized pages; `src/pages/index.astro` is a
  meta-refresh redirect to `/en/`.
- `src/layouts/BaseLayout.astro` — HTML shell (alt/canonical links, build
  version meta tags).
- `src/components/*.astro` — `Nav`, `Footer`, `GitHubCorner`,
  `SegmentedControl`, `Card`.
- `src/i18n/ui.ts` — **all** user-facing strings, both locales, `as const`.
- `src/styles/global.css` — all CSS, including the design tokens in `:root`
  and the `prefers-color-scheme: dark` override.
- `public/` — copied verbatim into every build; everything here ships on
  release (`.nojekyll`, `404.html`, `assets/`, `favicon.ico`, `CNAME`).
- `dist/` — build output. Git-ignored, regenerated every build. Never edit
  or commit it.
- `Makefile` — `build`, `smoke`, `pre-release`, `release`, `pages-worktree`,
  `serve` / `serve-stop` / `serve-status`.

## Commands

```bash
npm run dev       # local dev server
npm run build     # static build into dist/
make build        # clean + npm install + build + stamp dist/version.json
make smoke        # pre-flight checks (run before considering work done)
make serve        # build + serve dist/ locally on 127.0.0.1:4321
```

`make release` builds, syncs `dist/` onto the `pages` worktree
(`../hongkailiu.github.io-pages`), commits and **pushes — it deploys hliu.ca**.
Never run `make release` (or push to `pages`) without explicit human approval.

There is no test suite; `npm run build` + `make smoke` is the verification bar.
For visual changes, use `make serve` and check both locales.

## Conventions and invariants

- **Bilingual parity.** Every user-facing string goes in `src/i18n/ui.ts` in
  both `en` and `zh`. Never hardcode copy in a page or component.
- **No plaintext email.** The address is a `gmail.png` image plus a
  JS-assembled mailto. Keep it that way (`make smoke` greps for it).
  The smoke pattern is base64-encoded in the Makefile and decoded at
  run time so this repo never contains the string — keep it that way,
  and never write the decoded form into the Makefile, docs, or commit
  messages.
- **`/assets/` paths are frozen.** External deep links point at
  `public/assets/...`; never rename, move or re-encode those files.
- **CSS via design tokens only.** Colors come from the custom properties in
  `global.css` (light + dark). No raw hex values elsewhere — `make smoke`
  flags stray hexes outside `src/styles/global.css`.
- **`public/` ships verbatim.** Don't add files there you wouldn't publish.
- Site config lives in `astro.config.mjs` (`i18n`, `outDir: './dist'`,
  `prefixDefaultLocale`). Changing routing/locales is a deliberate decision,
  not a drive-by.
- Build stamping: `BUILD_VERSION` / `BUILD_AT` are injected by `make build`
  (`git describe` + UTC time) and surfaced in the footer and a
  `<meta name="build-version">` tag; `dev` is the fallback under `npm run dev`.
- Asset references are absolute (`/assets/...`).

## Dependency overrides (temporary)

`package.json` carries an `overrides` block forcing `css-select@^7.0.0`,
`css-what@^8.1.0`, `domutils@^4.1.2`. **It is a bridge, not a fix.**
Reason: `astro@7.5.6 → svgo@4.1.0` pins `css-select@^6.0.0`, which is
what pulls in the flagged `css-what@7` / `domutils@3`. Delete the whole
`overrides` block (and the adjacent `//overrides-note` key) once svgo
supports `css-select@^7` or astro ships an svgo that does; then confirm
`npm audit` still reports 0 vulnerabilities. If a Dependabot PR bumps
`astro` or `svgo`, check whether the overrides can go before merging it.

## Commits

- Work lands on `master`; keep commits small and scoped.
- History uses conventional-ish prefixes: `feat:`, `fix:`, `build:`, `docs:`
  (sometimes with a scope).
- Do not commit `dist/` or anything under `node_modules/`.
- The `pages` branch and its worktree are managed by the Makefile
  (`reset --hard origin/pages` + `rsync --delete`). Don't commit to it
  directly; go through `make pre-release` / `make release`.
