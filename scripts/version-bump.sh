#!/bin/sh
# Version bump script — bumps VERSION, src/version_str.cyr and the
# CHANGELOG header (the rest is listed at the end).
#
# Usage:
#   sh scripts/version-bump.sh 1.0.4          # bump VERSION, version_str.cyr, CHANGELOG
#   sh scripts/version-bump.sh "$(cat VERSION)" # regenerate without bumping
#
# Why this exists: through 1.0.3 the `vyk --version` literal lived
# as a hardcoded `var VYK_VERSION = "vyk X.Y.Z"` in src/main.cyr.
# The 1.0.2 -> 1.0.3 cut nearly shipped with `vyk --version` still
# reporting 1.0.2 because the CLI literal was a fourth file outside
# the documented sync checklist (VERSION / cyrius.cyml [package] /
# CHANGELOG header). This script regenerates src/version_str.cyr
# unconditionally so the literal can never drift again. Same pattern
# cyrius (cc5 --version) and cyim use.

set -e
# From the repo root wherever it is run (2.9.12 audit, reviewer D).
cd "$(dirname "$0")/.."

if [ -z "$1" ]; then
    echo "Usage: $0 <version>"
    echo "Current: $(cat VERSION)"
    exit 1
fi

NEW="$1"
OLD=$(tr -d '[:space:]' < VERSION)

# Refuse before anything is written. The string goes into VERSION, a
# Cyrius string literal and a CHANGELOG header, so only X.Y.Z or
# X.Y.Z-suffix will do; the line count keeps a two-line argument out,
# which grep would accept by its first line.
if [ "$(printf '%s\n' "$NEW" | wc -l)" -ne 1 ] ||
    ! printf '%s\n' "$NEW" | grep -qE '^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?$'; then
    echo "version-bump: not a version (X.Y.Z or X.Y.Z-suffix): $NEW" >&2
    exit 2
fi

# 1 if CHANGELOG.md has a header line that starts with `$1`, taken as is.
has_header() {
    awk -v h="$1" 'index($0, h) == 1 { f = 1 } END { exit !f }' CHANGELOG.md
}

# The one step that can fail — a CHANGELOG with no line to put the header
# under — is checked first too. After VERSION is written a second run
# finds the version "already" there and would report success.
if ! has_header "## [$NEW]" && ! grep -q '^## \[Unreleased\]$' CHANGELOG.md; then
    echo "version-bump: CHANGELOG.md has no '## [Unreleased]' line to put '## [$NEW]' under" >&2
    exit 1
fi

# 1. Regenerate src/version_str.cyr unconditionally — including
#    same-version invocations. This file is the single source of
#    truth for the `vyk --version` string; if it drifts vs VERSION,
#    `vyk --version` reports stale data. Same-version
#    `version-bump.sh "$(cat VERSION)"` is the documented
#    "regenerate without bumping" path.
cat > src/version_str.cyr <<EOF
# src/version_str.cyr — AUTO-GENERATED from \`VERSION\` by
# \`scripts/version-bump.sh\`. Do NOT edit by hand; the next bump
# will overwrite. To regenerate without bumping, run:
#
#   sh scripts/version-bump.sh "\$(cat VERSION)"
#
# Why this file exists: through 1.0.3 the \`vyk --version\` literal
# lived as \`var VYK_VERSION = "vyk X.Y.Z"\` in \`src/main.cyr\`. The
# 1.0.2 → 1.0.3 cut nearly shipped with \`vyk --version\` still
# saying 1.0.2 because the CLI literal was a fourth file outside
# the version-sync checklist (VERSION / cyrius.cyml package /
# CHANGELOG header). Centralising the string here means
# version-bump.sh writes ONE file every time and \`src/main.cyr\`
# just references the var. No regex hunting; no drift; no
# fourth-file gotcha. cyrius and cyim use the same pattern.

var VYK_VERSION = "vyk $NEW";
EOF

if [ "$NEW" = "$OLD" ] && has_header "## [$NEW]"; then
    echo "Already at $OLD (regenerated src/version_str.cyr)"
    exit 0
fi

# 2. VERSION file (source of truth). cyrius.cyml resolves
#    \${file:VERSION} for the package version, so it doesn't need
#    its own touch.
echo "$NEW" > VERSION

# 3. CHANGELOG.md — the new version's header after `## [Unreleased]`,
#    unless it is there already. Written through a temporary file: a run
#    cut short leaves the CHANGELOG whole.
HEADER="CHANGELOG.md (header already there)"
if ! has_header "## [$NEW]"; then
    awk -v h="## [$NEW] — $(date +%Y-%m-%d)" \
        '{ print } !d && $0 == "## [Unreleased]" { print ""; print h; d = 1 }' \
        CHANGELOG.md > CHANGELOG.md.tmp
    mv CHANGELOG.md.tmp CHANGELOG.md
    HEADER="CHANGELOG.md (new header inserted)"
fi

echo "$OLD -> $NEW"
echo ""
echo "Updated:"
echo "  VERSION"
echo "  src/version_str.cyr (regenerated)"
echo "  $HEADER"
echo ""
echo "Still manual:"
echo "  - CHANGELOG.md body (Added / Changed / Fixed / Security)"
echo "  - docs/man/vyk.1 — the .TH line's version and date"
echo "  - docs/development/state.md current-status block if state shifted"
echo "  - cyrius toolchain pin in cyrius.cyml [package].cyrius"
echo "    (separate from vyakarana's own version)"
echo "  - dist/vyakarana.cyr — run \`cyrius distlib\` to regenerate"
