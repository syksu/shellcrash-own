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

Kept:

- `scripts/`, `rules/`, `public/`, `install.sh`, `version`, `LICENSE.txt`
- upstream `ShellCrash.tar.gz` baseline
- `bin/` trimmed to x86_64 (amd64): `meta/`, `singboxp/`, `singboxr/` core archives,
  `geodata/`, `dashboard/`, `fix/`, `clashfm.tar.gz`, `version`, `release_version`

Removed:

- other `bin/` architectures and `hfs.exe`
- `docker/`, `Dockerfile`
- `.github/` (upstream CI and automatic release workflows)
- upstream `README.md` / `README_CN.md` moved to `docs/`

Metadata changes:

- added self-maintained repository docs (`README.md`, `UPSTREAM.md`, `NOTICE.md`)
- added `deploy/build-release.sh` (refreshes repo-root `ShellCrash.tar.gz` from `scripts/` for online install)
- `install.sh`: default `url` changed to the zrco mirror (`https://zrco.cc/gh/syksu/shellcrash-own/main`); error link updated
- repository references rewritten to this repo: `servers.list`, update/help links, rule list URLs;
  `rules/ShellClash*.ini` renamed to `ShellCrash*.ini`
- version strings changed to the self-maintained version (`1.9.4-own-*`)
- removed upstream-only clashpre download option and the upstream public Telegram bot service
- removed upstream `juewuy` URLs from rule presets (`ai.list` now points to this repo)

No runtime code was modified for this initial snapshot. iKuai adaptation
(`/bin/ash` shebangs, conservative-mode startup, cron watchdog) is done by the
upstream `init.sh` at install time.
