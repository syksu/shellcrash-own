#!/usr/bin/env bash
# Build the install archive for ShellCrash-own from the merged runtime tree.
# Also refreshes the repo-root ShellCrash.tar.gz used by online install.
set -euo pipefail

VERSION="${1:-}"
if [ -z "$VERSION" ]; then
    echo "usage: $0 <version>" >&2
    exit 1
fi

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

# 1) start from the current ShellCrash.tar.gz baseline
tar -xzf "$ROOT/ShellCrash.tar.gz" -C "$STAGE"

# 2) overlay the runtime scripts maintained in this repository
cp -a "$ROOT/scripts/." "$STAGE/"

# 2b) overlay the maintained list files (public/ + provider lists) — keep them in sync with the repo
for f in servers.list fake_ip_filter.list fallback_filter.list task.list; do
    cp -f "$ROOT/public/$f" "$STAGE/$f"
done
cp -f "$ROOT/rules/clash_providers/clash_providers.list" "$STAGE/clash_providers.list"
cp -f "$ROOT/rules/singbox_providers/singbox_providers.list" "$STAGE/singbox_providers.list"

# 3) package version comes from the repository version file
cp -f "$ROOT/version" "$STAGE/version"

# 4) refresh repo-root ShellCrash.tar.gz (online install downloads this)
tar -czf "$ROOT/ShellCrash.tar.gz" -C "$STAGE" .

# 5) release asset
mkdir -p "$ROOT/release"
ASSET="$ROOT/release/ShellCrash-own-$VERSION.tar.gz"
tar -czf "$ASSET" -C "$STAGE" .

(
    cd "$ROOT/release"
    sha256sum "ShellCrash-own-$VERSION.tar.gz" > "SHA256SUMS-$VERSION"
)

echo "built: $ASSET"
echo "refreshed: $ROOT/ShellCrash.tar.gz"
echo "wrote: $ROOT/release/SHA256SUMS-$VERSION"
