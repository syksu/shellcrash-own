# Upstream

- Project: ShellCrash
- Upstream repository: <https://github.com/juewuy/ShellCrash>
- Base version: `1.9.4`
- Base tag: `1.9.4`
- Base commit: `0b7f7161b0e71d9930c43190f46325bfa4aa426e`
- Release date: 2026-02-15
- License: GPL-3.0
- Snapshot date: 2026-12-30

This repository is an independently maintained snapshot, not a fork with upstream history.

## Snapshot changes

Removed:

- `bin/` (per-platform core/dashboard/geodata binaries and archives; downloaded at runtime)
- `docker/`, `Dockerfile`
- `.github/` (upstream CI and automatic release workflows)
- upstream `README.md` / `README_CN.md` moved to `docs/`

Kept:

- `scripts/`, `rules/`, `public/`, `install.sh`, `version`, `LICENSE.txt`
- upstream `ShellCrash.tar.gz` baseline

Metadata changes:

- added self-maintained repository docs (`README.md`, `UPSTREAM.md`, `NOTICE.md`)
- added `deploy/build-release.sh`

No runtime code was modified for this initial snapshot. iKuai adaptation
(`/bin/ash` shebangs, conservative-mode startup, cron watchdog) is done by the
upstream `init.sh` at install time.
