#!/usr/bin/env bash
# Build the install archive for ShellCrash-own from the upstream baseline
# plus this repository's maintained scripts.
set -euo pipefail

VERSION="${1:-}"
if [ -z "$VERSION" ]; then
    echo "usage: $0 <version>" >&2
    exit 1
fi

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

# 1) start from the upstream ShellCrash.tar.gz baseline
tar -xzf "$ROOT/ShellCrash.tar.gz" -C "$STAGE"

# 2) overlay the runtime scripts maintained in this repository
cp -a "$ROOT/scripts/." "$STAGE/"

# 3) keep the upstream version file (package version, not the repo release tag)
cp -f "$ROOT/version" "$STAGE/version"

mkdir -p "$ROOT/release"
ASSET="$ROOT/release/ShellCrash-own-$VERSION.tar.gz"
tar -czf "$ASSET" -C "$STAGE" .

(
    cd "$ROOT/release"
    sha256sum "ShellCrash-own-$VERSION.tar.gz" > "SHA256SUMS-$VERSION"
)

echo "built: $ASSET"
echo "wrote: $ROOT/release/SHA256SUMS-$VERSION"
