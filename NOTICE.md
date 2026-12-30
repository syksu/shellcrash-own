ShellCrash
Copyright (C) Juewuy

This repository is a snapshot of ShellCrash 1.9.4 (upstream tag `1.9.4`,
commit `0b7f7161b0e71d9930c43190f46325bfa4aa426e`), licensed under GPL-3.0.
See `LICENSE.txt` for the full license text.

Original project: https://github.com/juewuy/ShellCrash

Modifications by syksu (2026-12-30):

- Removed `bin/` (per-platform core/dashboard/geodata binaries), `docker/`,
  `Dockerfile`, and `.github/` from the snapshot.
- Moved upstream READMEs to `docs/` and added self-maintained repository
  documentation (`README.md`, `UPSTREAM.md`, this `NOTICE.md`).
- Added `deploy/build-release.sh` to build the install tar from the upstream
  baseline plus this repository's `scripts/`.
- No runtime code changes. iKuai adaptation is done by upstream `init.sh`
  at install time.
