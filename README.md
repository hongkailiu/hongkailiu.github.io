# hongkailiu.github.io

[![Build Status](https://travis-ci.org/hongkailiu/hongkailiu.github.io.svg?branch=master)](https://travis-ci.org/hongkailiu/hongkailiu.github.io)

This repo holds the build of [home-astro](https://github.com/hongkailiu/test-nodejs/tree/master/home-astro) — the Astro rebuild of hliu.ca (source in [test-nodejs](https://github.com/hongkailiu/test-nodejs)).

Built and deployed manually from `home-astro/` in that repo:

```bash
make build        # npm install + astro build into docs/
make pre-release  # clone this repo, copy docs/ here, commit, regenerate version.json
make release      # push
```

`version.json` here records the build provenance; the site itself is fully static.
`home-ng/` (Angular, the previous source) is kept in test-nodejs for reference.
