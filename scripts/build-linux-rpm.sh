#!/usr/bin/env bash
# Build the cmux CLI and package it as an RPM.
# Requires: swift >= 5.9, rpmbuild
# Usage: ./scripts/build-linux-rpm.sh [version]
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="${1:-$(grep MARKETING_VERSION "$REPO_ROOT/GhosttyTabs.xcodeproj/project.pbxproj" \
    | head -1 | sed 's/.*= \(.*\);/\1/' | tr -d '[:space:]')}"
RELEASE="${RELEASE:-1}"
TARBALL_NAME="cmux-${VERSION}"

echo "Building cmux ${VERSION} RPM..."

# Verify tools
for tool in swift rpmbuild; do
    command -v "$tool" >/dev/null 2>&1 || { echo "MISSING: $tool" >&2; exit 1; }
done

# Build the CLI binary
cd "$REPO_ROOT"
swift build -c release --product cmux
BINARY=".build/release/cmux"
[ -f "$BINARY" ] || { echo "Build failed: $BINARY not found" >&2; exit 1; }
echo "Built: $BINARY"

# Prepare rpmbuild tree
RPMBUILD_ROOT="${RPMBUILD_ROOT:-$HOME/rpmbuild}"
mkdir -p "$RPMBUILD_ROOT"/{BUILD,RPMS,SOURCES,SPECS,SRPMS}

# Create source tarball (spec %setup -q expects a directory named cmux-<version>)
TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT
SRCDIR="$TMPDIR/$TARBALL_NAME"
mkdir -p "$SRCDIR"
cp "$BINARY" "$SRCDIR/"
cp "$REPO_ROOT/LICENSE" "$SRCDIR/" 2>/dev/null || true
tar -czf "$RPMBUILD_ROOT/SOURCES/${TARBALL_NAME}.tar.gz" -C "$TMPDIR" "$TARBALL_NAME"

# Update spec version
SPEC_SRC="$REPO_ROOT/packaging/cmux.spec"
SPEC_TMP="$RPMBUILD_ROOT/SPECS/cmux.spec"
sed "s/^Version:.*/Version:        ${VERSION}/" "$SPEC_SRC" \
  | sed "s/^Release:.*/Release:        ${RELEASE}%{?dist}/" \
  > "$SPEC_TMP"

# Override %build and %install to skip recompiling inside rpmbuild
# (binary already compiled above; spec %build/install steps handle it generically)
rpmbuild -bb "$SPEC_TMP" \
    --define "_topdir $RPMBUILD_ROOT" \
    --define "__swift_build echo skipping swift build inside rpmbuild;" \
    --define "debug_package %{nil}"

echo ""
echo "RPM packages:"
find "$RPMBUILD_ROOT/RPMS" -name "cmux-*.rpm" | sort
