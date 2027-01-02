#!/bin/sh
# vyakarana smoke test — the `vyk` CLI end to end: version / help /
# list (M0), every bundled grammar's corpus, detection, the error and
# exit-code contract, and each release's regression probes.
# Usage: sh scripts/smoke.sh [path/to/vyk]    (default: build/vyk)
set -eu

BIN="${1:-build/vyk}"

if [ ! -x "$BIN" ]; then
    echo "smoke: $BIN not executable — run 'cyrius build src/main.cyr build/vyk' first" >&2
    exit 1
fi

# Resolve to absolute path so the isolated-dir probe further down
# can invoke vyk after `cd`.
case "$BIN" in
    /*) ABS_BIN="$BIN" ;;
    *)  ABS_BIN="$(pwd)/$BIN" ;;
esac
# A relative TMPDIR is the caller's: made absolute before any `cd`.
TMPDIR="${TMPDIR:-/tmp}/vyk-smoke-$$"
case "$TMPDIR" in /*) ;; *) TMPDIR="$(pwd)/$TMPDIR" ;; esac
# From the repo root wherever it is run: with an absolute path from
# another directory it blamed the embedded blobs for a corpus it did not find.
cd "$(dirname "$0")/.."
BIN="$ABS_BIN"

# Not `mkdir -p`: a directory another user made under this name can hold
# links, and every probe writes through it.
mkdir "$TMPDIR"
trap 'rm -rf "$TMPDIR"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

fail() { echo "smoke: FAIL — $1" >&2; exit 1; }

# ============================================================
# Self-contained-bundle probe (1.11.1+).
# bootstrap_grammars must succeed without grammars/*.cyml on disk
# — that's the contract for downstream `cyrius deps` consumers,
# which only vendor dist/vyakarana.cyr (not the grammars/ dir).
# Run vyk from a fresh dir where no `grammars/` is reachable.
# ============================================================
ISOLATE="$TMPDIR/isolate"
mkdir -p "$ISOLATE"
SHELL_CORPUS="$(pwd)/tests/corpus/shell.sh"
isolated_count=$(cd "$ISOLATE" && "$ABS_BIN" --list-languages | wc -l)
[ "$isolated_count" -ge 30 ] \
    || fail "isolated --list-languages got $isolated_count grammars (expected ≥30; embedded blobs missing?)"
isolated_tokens=$(cd "$ISOLATE" && "$ABS_BIN" --language=shell "$SHELL_CORPUS" | wc -l)
[ "$isolated_tokens" -gt 100 ] \
    || fail "isolated tokenize got $isolated_tokens tokens (expected >100; blob path broken?)"

# ============================================================
# M0 — version / help / list
# ============================================================

v_long=$("$BIN" --version) || fail "--version exited non-zero"
[ -n "$v_long" ]            || fail "--version emitted nothing"

v_short=$("$BIN" -V) || fail "-V exited non-zero"
[ "$v_long" = "$v_short" ] || fail "-V disagrees with --version"

case "$v_long" in
    "vyk "*) ;;
    *) fail "--version output does not start with 'vyk ': $v_long" ;;
esac

# One version everywhere (CLAUDE.md work loop, step 7). VERSION is the
# source; each other place it is written is read back and compared. The
# man page's line sat at 1.13.1 through the whole 2.x line, nothing
# reading it, and through 2.10.1 `vyk` could ship under an older number
# than the tag: release.yml compares only VERSION with the tag.
ver=$(tr -d '[:space:]' < VERSION)
agree() {
    [ "$2" = "$ver" ] || { echo "smoke: $1 says '$2', VERSION says '$ver' — $3" >&2; v_bad=1; }
}
v_bad=0
agree "vyk --version" "${v_long#vyk }" "rebuild it"
agree src/version_str.cyr "$(sed -n 's/^var VYK_VERSION = "vyk \(.*\)";$/\1/p' src/version_str.cyr)" \
    "sh scripts/version-bump.sh $ver"
agree CHANGELOG.md "$(sed -n 's/^## \[\([0-9][^]]*\)\].*/\1/p' CHANGELOG.md | head -n 1)" \
    "its newest version header"
agree docs/man/vyk.1 "$(sed -n 's/^\.TH .*"vyakarana \([^"]*\)".*/\1/p' docs/man/vyk.1)" "its .TH line, by hand"
agree dist/vyakarana.cyr "$(sed -n 's/^# Version: //p' dist/vyakarana.cyr | head -n 1)" "cyrius distlib"
[ "$v_bad" = 0 ] || fail "the version differs from place to place"

h_long=$("$BIN" --help) || fail "--help exited non-zero"
[ -n "$h_long" ]         || fail "--help emitted nothing"

h_short=$("$BIN" -h) || fail "-h exited non-zero"
[ "$h_long" = "$h_short" ] || fail "-h disagrees with --help"

# --list-kinds must emit the ten kinds, one per line, in palette order.
klist=$("$BIN" --list-kinds)
lines=$(printf '%s\n' "$klist" | wc -l | tr -d ' ')
[ "$lines" = "10" ] || fail "--list-kinds emitted $lines lines, expected 10"
for k in ident keyword string number comment operator punctuation whitespace preprocessor error; do
    printf '%s\n' "$klist" | grep -q "^$k\$" || fail "--list-kinds missing '$k'"
done

# --list-languages lists loaded grammars (see bootstrap_grammars in
# src/tokenize.cyr). Assert presence rather than exact order so that
# adding a new grammar is a one-line change here.
llist=$("$BIN" --list-languages)
for lang in shell toml json cyrius rust yaml markdown c typescript javascript python go zig asm_x86_64 asm_aarch64 java kotlin cpp csharp php ruby lua swift elixir ocaml haskell sql graphql protobuf html xml css scss dockerfile makefile ini cyml llvm_ir powershell crystal julia vue svelte nix terraform openqasm nasm mdx lean blood rattle antt; do
    printf '%s\n' "$llist" | grep -q "^$lang\$" \
        || fail "--list-languages missing '$lang': '$llist'"
done

# Unknown option → exit 2, error on stderr.
set +e
"$BIN" --frobnicate > /dev/null 2>"$TMPDIR/err"
rc=$?
set -e
[ "$rc" = "2" ] || fail "unknown-option exit: got $rc, expected 2"
grep -q "^vyk: unknown option: --frobnicate" "$TMPDIR/err" \
    || fail "unknown-option stderr format wrong: $(cat "$TMPDIR/err")"
grep -q "try --help" "$TMPDIR/err" \
    || fail "unknown-option missing --help hint"

# 1.13.1 — error-message audit. Each failure class produces a
# distinct, actionable message and the documented exit code.

# Bad --theme= value: exit 2, names the value, lists allowed.
set +e
"$BIN" --theme=bogus tests/corpus/shell.sh > /dev/null 2> "$TMPDIR/err"
rc=$?
set -e
[ "$rc" = "2" ] || fail "--theme=bogus exit: got $rc, expected 2"
grep -q "^vyk: invalid value for --theme=bogus" "$TMPDIR/err" \
    || fail "--theme=bogus stderr wrong: $(cat "$TMPDIR/err")"
grep -q "default, dark, none" "$TMPDIR/err" \
    || fail "--theme=bogus missing allowed-values list"

# Bad --export-theme= value.
set +e
"$BIN" --export-theme=helxx > /dev/null 2> "$TMPDIR/err"
rc=$?
set -e
[ "$rc" = "2" ] || fail "--export-theme=helxx exit: got $rc, expected 2"
grep -q "^vyk: invalid value for --export-theme=helxx" "$TMPDIR/err" \
    || fail "--export-theme=helxx stderr wrong"
grep -q "vscode, helix, iterm" "$TMPDIR/err" \
    || fail "--export-theme=helxx missing allowed-values list"

# Extra positional argument.
set +e
"$BIN" tests/corpus/shell.sh tests/corpus/concept.json > /dev/null 2> "$TMPDIR/err"
rc=$?
set -e
[ "$rc" = "2" ] || fail "extra-arg exit: got $rc, expected 2"
grep -q "^vyk: extra argument:" "$TMPDIR/err" \
    || fail "extra-arg stderr wrong: $(cat "$TMPDIR/err")"

# Missing file (cannot read).
set +e
"$BIN" /tmp/vyk-no-such-file-12345 > /dev/null 2> "$TMPDIR/err"
rc=$?
set -e
[ "$rc" = "3" ] || fail "io-error exit: got $rc, expected 3"
grep -q "^vyk: cannot read /tmp/vyk-no-such-file-12345" "$TMPDIR/err" \
    || fail "io-error stderr wrong: $(cat "$TMPDIR/err")"
grep -q "file not found or not readable" "$TMPDIR/err" \
    || fail "io-error missing reason hint"

# Unknown grammar — extensionless, no shebang/signature match.
EMPTY_FIXTURE="$TMPDIR/no_match"
echo "plain text" > "$EMPTY_FIXTURE"
set +e
"$BIN" "$EMPTY_FIXTURE" > /dev/null 2> "$TMPDIR/err"
rc=$?
set -e
[ "$rc" = "4" ] || fail "no-grammar exit: got $rc, expected 4"
grep -q "^vyk: no grammar matched for" "$TMPDIR/err" \
    || fail "no-grammar stderr wrong"
grep -q "run --list-languages" "$TMPDIR/err" \
    || fail "no-grammar missing --list-languages hint"

# 1.13.2 — markdown fence routing (ADR 0016).
# `vyk file.md` containing a ```rust fence: body should produce
# at least one TK_KEYWORD (via the Rust inner grammar) and the
# coverage invariant holds. Without compose_fenced this would be
# a single TK_STRING.
FENCE_FIXTURE="$TMPDIR/fence.md"
printf 'Some text.\n\n```rust\nfn add(x: i64) -> i64 { x + 1 }\n```\n\nMore text.\n' > "$FENCE_FIXTURE"
"$BIN" --language=markdown "$FENCE_FIXTURE" > "$TMPDIR/fence.ndjson" 2> "$TMPDIR/err" \
    || fail "markdown fence: exit non-zero (stderr: $(cat "$TMPDIR/err"))"
grep -q '"kind":"keyword","start":[0-9]*,"len":2' "$TMPDIR/fence.ndjson" \
    || fail "markdown fence: rust 'fn' keyword not surfaced (compose_fenced not firing?)"
fence_total=$(grep -oE '"len":[0-9]+' "$TMPDIR/fence.ndjson" | cut -d: -f2 \
    | awk '{s+=$1} END {print s+0}')
fence_bytes=$(wc -c < "$FENCE_FIXTURE" | tr -d ' ')
[ "$fence_total" = "$fence_bytes" ] \
    || fail "markdown fence: coverage broken ($fence_total != $fence_bytes)"

# Unknown tag falls back to TK_STRING for the body.
printf '```bogus\nplain body\n```\n' > "$TMPDIR/bogus.md"
"$BIN" --language=markdown "$TMPDIR/bogus.md" > "$TMPDIR/bogus.ndjson" 2> "$TMPDIR/err" \
    || fail "bogus-tag fence: exit non-zero"
grep -q '"kind":"string","start":' "$TMPDIR/bogus.ndjson" \
    || fail "bogus-tag fence: body not TK_STRING (graceful degrade broken?)"

# --help mentions exit codes (1.13.1 audit).
"$BIN" --help > "$TMPDIR/help" 2>&1
grep -q "^Exit codes:" "$TMPDIR/help" \
    || fail "--help missing Exit codes section"
grep -q "^Examples:" "$TMPDIR/help" \
    || fail "--help missing Examples section"

# --theme=<name> renders ANSI-coloured source instead of NDJSON.
# Probe: `--theme=default` on a real grammar file emits non-empty
# stdout containing at least one ESC; `--theme=none` emits the
# original source bytes (no colour escapes); unknown name errors
# with exit 2. See docs/architecture/004-theme-palette-contract.md.
set +e
"$BIN" --theme=default --language=shell tests/corpus/shell.sh > "$TMPDIR/themed" 2> "$TMPDIR/err"
rc=$?
set -e
[ "$rc" = "0" ] || fail "--theme=default exit: got $rc, expected 0; stderr: $(cat "$TMPDIR/err")"
[ -s "$TMPDIR/themed" ] || fail "--theme=default produced empty output"
grep -q "$(printf '\033')" "$TMPDIR/themed" \
    || fail "--theme=default missing ESC bytes — colour not emitted"

set +e
"$BIN" --theme=none --language=shell tests/corpus/shell.sh > "$TMPDIR/plain" 2> "$TMPDIR/err"
rc=$?
set -e
[ "$rc" = "0" ] || fail "--theme=none exit: got $rc, expected 0; stderr: $(cat "$TMPDIR/err")"
if grep -q "$(printf '\033')" "$TMPDIR/plain"; then
    fail "--theme=none must not emit ESC bytes"
fi

set +e
"$BIN" --theme=nope --language=shell tests/corpus/shell.sh > /dev/null 2>"$TMPDIR/err"
rc=$?
set -e
[ "$rc" = "2" ] || fail "--theme=nope exit: got $rc, expected 2"

# --export-theme=<format> (1.11.1+) emits a theme file for the
# named editor format and exits. Probe: vscode JSON has the
# expected shape and dark theme differs from default.
set +e
"$BIN" --export-theme=vscode > "$TMPDIR/vscode.json" 2> "$TMPDIR/err"
rc=$?
set -e
[ "$rc" = "0" ] || fail "--export-theme=vscode exit: got $rc, expected 0"
grep -q '"name": "vyakarana-default"' "$TMPDIR/vscode.json" \
    || fail "--export-theme=vscode missing name"
grep -q '"type": "light"' "$TMPDIR/vscode.json" \
    || fail "--export-theme=vscode missing light type"
grep -q '"scope": "keyword"' "$TMPDIR/vscode.json" \
    || fail "--export-theme=vscode missing keyword scope"

set +e
"$BIN" --theme=dark --export-theme=vscode > "$TMPDIR/vscode-dark.json" 2> "$TMPDIR/err"
rc=$?
set -e
[ "$rc" = "0" ] || fail "--export-theme=vscode (dark) exit: got $rc"
grep -q '"type": "dark"' "$TMPDIR/vscode-dark.json" \
    || fail "--theme=dark --export-theme=vscode missing dark type"

set +e
"$BIN" --export-theme=helix > "$TMPDIR/helix.toml" 2>"$TMPDIR/err"
rc=$?
set -e
[ "$rc" = "0" ] || fail "--export-theme=helix exit: got $rc, expected 0"
grep -q '"keyword" = "#' "$TMPDIR/helix.toml" \
    || fail "--export-theme=helix: missing keyword scope"
grep -q 'vyakarana-default' "$TMPDIR/helix.toml" \
    || fail "--export-theme=helix: missing default name"

set +e
"$BIN" --theme=dark --export-theme=helix > "$TMPDIR/helix-dark.toml" 2> "$TMPDIR/err"
rc=$?
set -e
[ "$rc" = "0" ] || fail "--theme=dark --export-theme=helix exit: got $rc"
grep -q 'vyakarana-dark' "$TMPDIR/helix-dark.toml" \
    || fail "--theme=dark --export-theme=helix: missing dark name"
grep -q '"keyword" = "#ff00ff"' "$TMPDIR/helix-dark.toml" \
    || fail "--theme=dark --export-theme=helix: missing bright magenta keyword"

set +e
"$BIN" --export-theme=iterm > "$TMPDIR/iterm.itermcolors" 2>"$TMPDIR/err"
rc=$?
set -e
[ "$rc" = "0" ] || fail "--export-theme=iterm exit: got $rc, expected 0"
grep -q '<?xml version' "$TMPDIR/iterm.itermcolors" \
    || fail "--export-theme=iterm: missing XML header"
grep -q '<key>Ansi 0 Color</key>' "$TMPDIR/iterm.itermcolors" \
    || fail "--export-theme=iterm: missing Ansi 0 entry"
grep -q '<key>Ansi 15 Color</key>' "$TMPDIR/iterm.itermcolors" \
    || fail "--export-theme=iterm: missing Ansi 15 entry"
grep -q '<key>Background Color</key>' "$TMPDIR/iterm.itermcolors" \
    || fail "--export-theme=iterm: missing Background Color"

set +e
"$BIN" --theme=dark --export-theme=iterm > "$TMPDIR/iterm-dark.itermcolors" 2> "$TMPDIR/err"
rc=$?
set -e
[ "$rc" = "0" ] || fail "--theme=dark --export-theme=iterm exit: got $rc"
# Dark theme background = black (0,0,0). Light theme = white.
# Probe: line after `Background Color` block has Red=0.0 in dark.
grep -q '<real>0.0</real>' "$TMPDIR/iterm-dark.itermcolors" \
    || fail "--theme=dark --export-theme=iterm: missing 0.0 channel value"

set +e
"$BIN" --export-theme=bogus > /dev/null 2>"$TMPDIR/err"
rc=$?
set -e
[ "$rc" = "2" ] || fail "--export-theme=bogus exit: got $rc, expected 2"

# Stderr sanitizer (FINDING-006 fix, shipped 1.0.1): control bytes
# in echoed user args must not reach the terminal. A path carrying
# ANSI-escape bytes should round-trip to stderr with the ESC replaced
# by `?`. POSIX octal `\033` is portable across dash / bash / zsh;
# `\xNN` and `$'...'` are not.
ESC=$(printf '\033')
CTL=$(printf 'ansi\033[2Jpath')
set +e
"$BIN" "$CTL" > /dev/null 2>"$TMPDIR/err"
rc=$?
set -e
if grep -q "$ESC" "$TMPDIR/err"; then
    fail "stderr contains ESC byte — sanitizer not applied: $(cat -A "$TMPDIR/err")"
fi
grep -q "ansi?\[2Jpath" "$TMPDIR/err" \
    || fail "sanitizer didn't replace ESC with '?': $(cat "$TMPDIR/err")"

# ============================================================
# M1 — shell grammar tokenizes the vidya corpus cleanly
# ============================================================

CORPUS="tests/corpus/shell.sh"
[ -f "$CORPUS" ] || fail "corpus missing: $CORPUS"

set +e
"$BIN" "$CORPUS" > "$TMPDIR/tokens.ndjson" 2> "$TMPDIR/err"
rc=$?
set -e
[ "$rc" = "0" ] || fail "vyk $CORPUS: exit $rc (expected 0); stderr: $(cat "$TMPDIR/err")"
[ -s "$TMPDIR/tokens.ndjson" ] || fail "vyk $CORPUS: empty NDJSON output"

# Zero error-kind tokens (design-spec §3.2 + §3.1).
if grep -q '"kind":"error"' "$TMPDIR/tokens.ndjson"; then
    n=$(grep -c '"kind":"error"' "$TMPDIR/tokens.ndjson")
    fail "$n error-kind tokens in NDJSON; shell grammar has a gap"
fi

# Coverage invariant: sum of all len fields == file bytes.
bytes=$(wc -c < "$CORPUS" | tr -d ' ')
sumlen=$(grep -oE '"len":[0-9]+' "$TMPDIR/tokens.ndjson" | cut -d: -f2 \
    | awk '{s+=$1} END {print s+0}')
[ "$sumlen" = "$bytes" ] \
    || fail "coverage invariant: token len sum $sumlen != file bytes $bytes"

# First token must be the shebang (preprocessor @0).
head -1 "$TMPDIR/tokens.ndjson" \
    | grep -q '^{"kind":"preprocessor","start":0' \
    || fail "first token is not shebang preprocessor @0: $(head -1 "$TMPDIR/tokens.ndjson")"

# --language override works on an extensionless path.
cp "$CORPUS" "$TMPDIR/noext"
set +e
"$BIN" --language=shell "$TMPDIR/noext" > /dev/null 2> "$TMPDIR/err"
rc=$?
set -e
[ "$rc" = "0" ] || fail "--language=shell on extensionless: rc=$rc, stderr=$(cat "$TMPDIR/err")"

# ============================================================
# M2 — CYML-driven shell grammar matches M1 hand-coded byte-for-byte
# ============================================================

GRAMMAR="grammars/shell.cyml"
[ -f "$GRAMMAR" ] || fail "grammar missing: $GRAMMAR"

# --list-languages now includes shell via the grammar registry.
printf '%s\n' "$llist" | grep -q "^shell\$" \
    || fail "--list-languages: shell not listed after M2 registry load"

# Regression: hand-coded (M1) vs data-driven (M2) token output must
# be byte-identical. --handcoded is a diagnostic flag (in --help and
# vyk.1) that exists for this check.
"$BIN" --handcoded "$CORPUS" > "$TMPDIR/m1.ndjson" 2> "$TMPDIR/err" \
    || fail "handcoded oracle run failed: $(cat "$TMPDIR/err")"
"$BIN" "$CORPUS" > "$TMPDIR/m2.ndjson" 2> "$TMPDIR/err" \
    || fail "data-driven run failed: $(cat "$TMPDIR/err")"

if ! diff -q "$TMPDIR/m1.ndjson" "$TMPDIR/m2.ndjson" > /dev/null; then
    echo "smoke: M2 REGRESSION — data-driven differs from M1 oracle" >&2
    diff "$TMPDIR/m1.ndjson" "$TMPDIR/m2.ndjson" | head -20 >&2
    fail "CYML-driven shell grammar drifts from hand-coded reference"
fi

# ============================================================
# Bundled grammars — corpus round-trip
# ============================================================
#
# Each entry is "language:corpus-path". When adding a new grammar,
# append a line and the loop does the rest.

M3_CORPUS_ENTRIES="
toml:tests/corpus/concept.toml
json:tests/corpus/concept.json
cyrius:tests/corpus/cyrius.cyr
rust:tests/corpus/rust.rs
yaml:tests/corpus/concept.yaml
markdown:tests/corpus/concept.md
c:tests/corpus/c.c
typescript:tests/corpus/typescript.ts
javascript:tests/corpus/concept.js
python:tests/corpus/python.py
go:tests/corpus/go.go
zig:tests/corpus/zig.zig
asm_x86_64:tests/corpus/asm_x86_64.s
asm_aarch64:tests/corpus/asm_aarch64.s
java:tests/corpus/concept.java
kotlin:tests/corpus/concept.kt
cpp:tests/corpus/concept.cpp
csharp:tests/corpus/concept.cs
php:tests/corpus/concept.php
ruby:tests/corpus/concept.rb
lua:tests/corpus/concept.lua
swift:tests/corpus/concept.swift
elixir:tests/corpus/concept.ex
ocaml:tests/corpus/concept.ml
haskell:tests/corpus/concept.hs
sql:tests/corpus/concept.sql
graphql:tests/corpus/concept.graphql
protobuf:tests/corpus/concept.proto
html:tests/corpus/concept.html
xml:tests/corpus/concept.xml
css:tests/corpus/concept.css
scss:tests/corpus/concept.scss
dockerfile:tests/corpus/Dockerfile
makefile:tests/corpus/Makefile
ini:tests/corpus/concept.ini
cyml:tests/corpus/dependencies.cyml
cyml:tests/corpus/phase_d.cyml
llvm_ir:tests/corpus/concept.ll
powershell:tests/corpus/concept.ps1
crystal:tests/corpus/concept.cr
julia:tests/corpus/concept.jl
vue:tests/corpus/concept.vue
svelte:tests/corpus/concept.svelte
nix:tests/corpus/concept.nix
terraform:tests/corpus/concept.tf
openqasm:tests/corpus/openqasm.qasm
nasm:tests/corpus/concept.asm
mdx:tests/corpus/concept.mdx
lean:tests/corpus/concept.lean
blood:tests/corpus/blood.blood
rattle:tests/corpus/concept.rt
antt:tests/corpus/concept.antt
shell:tests/corpus/shell_modules.sh
"

for entry in $M3_CORPUS_ENTRIES; do
    lang="${entry%%:*}"
    corpus="${entry##*:}"
    [ -f "$corpus" ] || fail "M3 corpus missing: $corpus"

    # Pass --language= explicitly so the corpus round-trip test is
    # deterministic. Extension dispatch is covered by the
    # --list-languages probe earlier; here we want to verify the
    # grammar itself, especially for languages that share an
    # extension (`.s` for both asm_x86_64 and asm_aarch64).
    set +e
    "$BIN" --language="$lang" "$corpus" > "$TMPDIR/$lang.ndjson" 2> "$TMPDIR/err"
    rc=$?
    set -e
    [ "$rc" = "0" ] \
        || fail "vyk --language=$lang $corpus: exit $rc (expected 0); stderr: $(cat "$TMPDIR/err")"
    [ -s "$TMPDIR/$lang.ndjson" ] \
        || fail "vyk $corpus ($lang): empty NDJSON"

    if grep -q '"kind":"error"' "$TMPDIR/$lang.ndjson"; then
        n=$(grep -c '"kind":"error"' "$TMPDIR/$lang.ndjson")
        fail "$n error-kind tokens for $lang; grammar has a gap"
    fi

    bytes=$(wc -c < "$corpus" | tr -d ' ')
    sumlen=$(grep -oE '"len":[0-9]+' "$TMPDIR/$lang.ndjson" | cut -d: -f2 \
        | awk '{s+=$1} END {print s+0}')
    [ "$sumlen" = "$bytes" ] \
        || fail "$lang coverage: token len sum $sumlen != file bytes $bytes"
done

# ============================================================
# Content-based detection (1.11.2+).
# Verify auto-detect (no --language= flag) picks the right asm
# flavour from buffer content. Both corpora share the `.s`
# extension; without the content sniff in detect_language_combined,
# both would route to asm_x86_64 and the aarch64 corpus would
# light up with errors (`//` not a valid x86 GAS comment marker).
# ============================================================

# x86_64 corpus auto-detects as asm_x86_64.
"$BIN" tests/corpus/asm_x86_64.s > "$TMPDIR/auto_x86.ndjson" 2> "$TMPDIR/err" \
    || fail "auto-detect asm_x86_64 corpus: exit non-zero (stderr: $(cat "$TMPDIR/err"))"
if grep -q '"kind":"error"' "$TMPDIR/auto_x86.ndjson"; then
    n=$(grep -c '"kind":"error"' "$TMPDIR/auto_x86.ndjson")
    fail "auto-detect asm_x86_64: $n error-kind tokens (wrong flavour picked?)"
fi

# aarch64 corpus auto-detects as asm_aarch64. The discriminator is
# `b.eq` / `b.ne` / `ldp` / `stp` / register names in the file
# body (see _detect_asm_flavor in src/detect.cyr).
"$BIN" tests/corpus/asm_aarch64.s > "$TMPDIR/auto_arm.ndjson" 2> "$TMPDIR/err" \
    || fail "auto-detect asm_aarch64 corpus: exit non-zero (stderr: $(cat "$TMPDIR/err"))"
if grep -q '"kind":"error"' "$TMPDIR/auto_arm.ndjson"; then
    n=$(grep -c '"kind":"error"' "$TMPDIR/auto_arm.ndjson")
    fail "auto-detect asm_aarch64: $n error-kind tokens (asm flavour sniff failed; routed to wrong grammar)"
fi

# Shebang sniff — synth a file with a python shebang and no
# extension; vyk should pick `python` from the interp name.
# Body uses `def` (a python-only keyword) so the test fails
# audibly if the file is misrouted to shell.
SHEBANG_FIXTURE="$TMPDIR/no_ext_python"
printf '#!/usr/bin/env python3\ndef foo(): pass\n' > "$SHEBANG_FIXTURE"
"$BIN" "$SHEBANG_FIXTURE" > "$TMPDIR/shebang.ndjson" 2> "$TMPDIR/err" \
    || fail "shebang detection: exit non-zero (stderr: $(cat "$TMPDIR/err"))"
# `def` and `pass` are python keywords; under shell they'd
# tokenize as plain idents.
grep -q '"kind":"keyword","start":23,"len":3' "$TMPDIR/shebang.ndjson" \
    || fail "shebang detection: python shebang did not route to python grammar (no 'def' keyword)"

# `<?xml` signature — extensionless file with the XML PI.
XML_FIXTURE="$TMPDIR/no_ext_xml"
printf '<?xml version="1.0"?>\n<root><child/></root>\n' > "$XML_FIXTURE"
"$BIN" "$XML_FIXTURE" > "$TMPDIR/xml.ndjson" 2> "$TMPDIR/err" \
    || fail "xml signature detection: exit non-zero (stderr: $(cat "$TMPDIR/err"))"
[ -s "$TMPDIR/xml.ndjson" ] \
    || fail "xml signature detection: empty NDJSON"

# ── Shebangs with interpreter ARGUMENTS must still detect ──
# Regression for the 2.3.4 audit finding. `_detect_shebang` used to
# scan the whole line for the last '/' or space, so any argument
# captured the interpreter word: `#!/bin/bash -e` resolved to `-e`
# and detection failed outright (exit 4, "no grammar matched").
# `-e` / `-eu` / `-u` are ordinary in real scripts, so extensionless
# shell and python files were being rejected wholesale. The existing
# shebang probe above only covers the no-argument `env python3`
# form, which is why this survived twelve releases.
#
# Discriminators: `$HOME` tokenizes cleanly under shell but emits an
# `error` token under python; `def` is a keyword only under python.
# Both assertions therefore fail loudly on a misroute, not just on a
# hard detection failure.
sb_shell() {
    printf '%s\nif true; then echo $HOME; fi\n' "$1" > "$TMPDIR/sb_fixture"
    "$BIN" "$TMPDIR/sb_fixture" > "$TMPDIR/sb.ndjson" 2> "$TMPDIR/sb.err" \
        || fail "shebang '$1': exit non-zero (stderr: $(cat "$TMPDIR/sb.err"))"
    head -1 "$TMPDIR/sb.ndjson" | grep -q '"kind":"preprocessor","start":0' \
        || fail "shebang '$1': first token not preprocessor@0 ($(head -1 "$TMPDIR/sb.ndjson"))"
    grep -q '"kind":"error"' "$TMPDIR/sb.ndjson" \
        && fail "shebang '$1': error tokens present — misrouted, not shell"
    return 0
}
sb_python() {
    printf '%s\ndef f(): pass\n' "$1" > "$TMPDIR/sb_fixture"
    "$BIN" "$TMPDIR/sb_fixture" > "$TMPDIR/sb.ndjson" 2> "$TMPDIR/sb.err" \
        || fail "shebang '$1': exit non-zero (stderr: $(cat "$TMPDIR/sb.err"))"
    head -1 "$TMPDIR/sb.ndjson" | grep -q '"kind":"preprocessor","start":0' \
        || fail "shebang '$1': first token not preprocessor@0 ($(head -1 "$TMPDIR/sb.ndjson"))"
    grep -q '"kind":"keyword","len":3' "$TMPDIR/sb.ndjson" \
        || grep -q '"kind":"keyword"' "$TMPDIR/sb.ndjson" \
        || fail "shebang '$1': no keyword token — 'def' did not route to python"
}
sb_shell  '#!/bin/bash -e'
sb_shell  '#!/bin/sh -eu'
sb_shell  '#!/usr/bin/env -i sh'
sb_shell  '#!/bin/bash'
sb_python '#!/usr/bin/python3 -u'
sb_python '#!/usr/bin/env -S python3 -u'
sb_python '#!/usr/bin/env python3'
# 2.5.1: whitespace between `#!` and the interpreter, which the
# kernel skips. 2.3.4's fix read the empty word before the space,
# so 2.3.4 through 2.5.0 exited 4 ("no grammar matched") on both.
sb_shell  '#! /bin/sh'
sb_python "#!$(printf '\t')/usr/bin/env python3"

# ── Oversize input must FAIL LOUDLY, never truncate silently ──
# Regression for the 2.3.4 audit finding. Through 2.3.3, `vyk` on a
# file at/over VYK_SRC_CAP (1 MiB) read only the prefix, tokenized
# it, and exited 0 with nothing on stderr — the coverage invariant
# quietly stopped holding at the cut point. The small corpora above
# never approach the cap, which is exactly why it survived twelve
# releases. Assert the loud-failure behaviour directly.
BIG_FIXTURE="$TMPDIR/oversize.sh"
awk 'BEGIN { for (i = 0; i < 120000; i++) print "echo hello_" i }' \
    > "$BIG_FIXTURE"
big_bytes=$(wc -c < "$BIG_FIXTURE" | tr -d ' ')
[ "$big_bytes" -gt 1048574 ] \
    || fail "oversize fixture is only $big_bytes bytes; needs > 1048574"
set +e
"$BIN" "$BIG_FIXTURE" > "$TMPDIR/big.ndjson" 2> "$TMPDIR/bigerr"
big_rc=$?
set -e
[ "$big_rc" = "3" ] \
    || fail "oversize input: exit $big_rc (expected 3); silent truncation regression?"
grep -q "file too large" "$TMPDIR/bigerr" \
    || fail "oversize input: no 'file too large' diagnostic (stderr: $(cat "$TMPDIR/bigerr"))"
[ -s "$TMPDIR/big.ndjson" ] \
    && fail "oversize input: emitted tokens despite being over the cap"

# The largest accepted size must still tokenize with the coverage
# invariant intact — proves the guard rejects only the unsafe side.
OK_FIXTURE="$TMPDIR/atcap.sh"
awk 'BEGIN { for (i = 0; i < 60000; i++) print "echo ok_" i }' > "$OK_FIXTURE"
ok_bytes=$(wc -c < "$OK_FIXTURE" | tr -d ' ')
[ "$ok_bytes" -le 1048574 ] \
    || fail "under-cap fixture is $ok_bytes bytes; must be <= 1048574"
"$BIN" "$OK_FIXTURE" > "$TMPDIR/atcap.ndjson" 2> "$TMPDIR/err" \
    || fail "under-cap input: exit non-zero (stderr: $(cat "$TMPDIR/err"))"
ok_sum=$(grep -oE '"len":[0-9]+' "$TMPDIR/atcap.ndjson" | cut -d: -f2 \
    | awk '{s+=$1} END {print s+0}')
[ "$ok_sum" = "$ok_bytes" ] \
    || fail "under-cap coverage: token len sum $ok_sum != file bytes $ok_bytes"

# ── 2.5.2 audit regressions ──
# Terminal safety (P1-1): source bytes reach the terminal under
# --theme, and through 2.5.1 they went out raw — a file holding an OSC
# title-set and a screen clear took over the terminal under every
# theme, `none` included. Control bytes must now arrive as visible
# escapes, and `none` must emit no ESC at all.
printf '# t \033]0;PWNED\007\033[2J x\n' > "$TMPDIR/inj.sh"
"$BIN" --theme=none "$TMPDIR/inj.sh" > "$TMPDIR/inj.none" 2> "$TMPDIR/err" \
    || fail "--theme=none on control bytes: exit non-zero"
if grep -q "$(printf '\033')" "$TMPDIR/inj.none"; then
    fail "--theme=none passed a raw ESC from the source to the terminal"
fi
grep -q '\^\[\]0;PWNED\^G' "$TMPDIR/inj.none" \
    || fail "--theme=none did not render the OSC sequence as visible escapes"
"$BIN" --theme=default "$TMPDIR/inj.sh" > "$TMPDIR/inj.def" 2> "$TMPDIR/err" \
    || fail "--theme=default on control bytes: exit non-zero"
if grep -q "$(printf '\033]0;')" "$TMPDIR/inj.def"; then
    fail "--theme=default passed the source's OSC title-set through raw"
fi
# Valid UTF-8 must pass untouched (its continuation bytes include the
# 0x80-0x9F range a naive C1 filter would mangle: `€` is E2 82 AC).
printf 'x = "\342\202\254 \303\251 \346\274\242"\n' > "$TMPDIR/utf8.py"
"$BIN" --theme=none "$TMPDIR/utf8.py" > "$TMPDIR/utf8.out" 2> "$TMPDIR/err" \
    || fail "--theme=none on UTF-8: exit non-zero"
cmp -s "$TMPDIR/utf8.py" "$TMPDIR/utf8.out" \
    || fail "--theme=none altered valid UTF-8 (must be byte-identical)"
# JSON decimals (P1-5): `.` emitted TK_ERROR, so any JSON with a
# fraction exited 1.
printf '{"t": 0.1, "p": 99.95}\n' > "$TMPDIR/f.json"
"$BIN" "$TMPDIR/f.json" > /dev/null 2> "$TMPDIR/err" \
    || fail "JSON with decimal numbers: exit non-zero (error tokens?)"
# CYML multi-line strings (P2-8): vidya's field notes keep bodies in
# `content = """…"""`; seven of them exited 1 through 2.5.1.
printf '[[entries]]\nname = "a"\ncontent = """\nsay "hi" \\"quoted\\" $x\n"""\n' > "$TMPDIR/t.cyml"
"$BIN" "$TMPDIR/t.cyml" > /dev/null 2> "$TMPDIR/err" \
    || fail "CYML with a \"\"\" string: exit non-zero (error tokens?)"
# `.zsh` (P3-b): exited 4 "no grammar matched".
printf 'alias ll="ls -l"\n' > "$TMPDIR/rc.zsh"
"$BIN" "$TMPDIR/rc.zsh" > /dev/null 2> "$TMPDIR/err" \
    || fail ".zsh file not detected as shell (stderr: $(cat "$TMPDIR/err"))"
# --handcoded must cover bytes after a NUL (P3-d): it used strlen.
printf 'echo a\000b c\n' > "$TMPDIR/nul.sh"
hc_sum=$("$BIN" --handcoded "$TMPDIR/nul.sh" | grep -oE '"len":[0-9]+' | cut -d: -f2 \
    | awk '{s+=$1} END {print s+0}')
[ "$hc_sum" = "11" ] || fail "--handcoded covered $hc_sum of 11 bytes (stops at NUL?)"

# ── 2.6.0 shell correctness ──
# Heredoc bodies are one string token (ADR 0023): in the vidya-synced
# corpus the body of `cat > ... <<'EOF'` opens with `# math_lib.sh`,
# which through 2.5.2 came back as a COMMENT (the body was lexed as
# shell code). It must now sit inside a string token.
"$BIN" tests/corpus/shell_modules.sh > "$TMPDIR/sm.ndjson" 2> "$TMPDIR/err" \
    || fail "shell_modules.sh: exit non-zero"
hd_off=$(grep -bo '# math_lib.sh' tests/corpus/shell_modules.sh | head -1 | cut -d: -f1)
if grep -q "\"kind\":\"comment\",\"start\":$hd_off," "$TMPDIR/sm.ndjson"; then
    fail "heredoc body lexed as code: '# math_lib.sh' at $hd_off is a comment token"
fi
# `#` mid-word is not a comment (ADR 0022): `tests/corpus/shell.sh`
# line 49 `len=${#input}` — through 2.5.2 `#input}` was a comment.
"$BIN" tests/corpus/shell.sh > "$TMPDIR/sh.ndjson" 2> "$TMPDIR/err"
hw_off=$(grep -bo 'len=${#input}' tests/corpus/shell.sh | head -1 | cut -d: -f1)
hw_off=$((hw_off + 6))
grep -q "\"kind\":\"operator\",\"start\":$hw_off,\"len\":1" "$TMPDIR/sh.ndjson" \
    || fail "'\${#input}': the # at $hw_off is not a 1-byte operator (comment again?)"

# ── 2.6.1 CLI hardening ──
# exp_rc CODE "LABEL" CMD... — run CMD, require exit CODE.
exp_rc() {
    want="$1"; label="$2"; shift 2
    set +e
    "$@" > "$TMPDIR/cli.out" 2> "$TMPDIR/cli.err"
    got=$?
    set -e
    [ "$got" = "$want" ] \
        || fail "$label: exit $got, expected $want (stderr: $(head -2 "$TMPDIR/cli.err"))"
}
# Write failures exit 3 — through 2.6.0 they exited 0 with nothing written.
if [ -w /dev/full ]; then
    set +e
    "$BIN" tests/corpus/rust.rs > /dev/full 2> "$TMPDIR/cli.err"; rc=$?
    set -e
    [ "$rc" = "3" ] || fail "output to /dev/full: exit $rc, expected 3"
    grep -q "^vyk: write error on standard output" "$TMPDIR/cli.err" \
        || fail "output to /dev/full: no write-error message"
    set +e
    "$BIN" --export-theme=vscode > /dev/full 2> /dev/null; rc=$?
    set -e
    [ "$rc" = "3" ] || fail "--export-theme to /dev/full: exit $rc, expected 3"
fi
set +e
"$BIN" tests/corpus/rust.rs >&- 2> /dev/null; rc=$?
set -e
[ "$rc" = "3" ] || fail "closed stdout: exit $rc, expected 3"
# Flag values: missing / invalid are usage errors (2), each named.
exp_rc 2 "--language= (empty)" "$BIN" --language= tests/corpus/shell.sh
grep -q "^vyk: missing value for --language=" "$TMPDIR/cli.err" || fail "--language=: no missing-value message"
exp_rc 2 "--theme= (empty)" "$BIN" --theme= tests/corpus/shell.sh
exp_rc 2 "--export-theme= (empty)" "$BIN" --export-theme=
exp_rc 2 "--language=bogus" "$BIN" --language=bogus tests/corpus/shell.sh
grep -q "^vyk: invalid value for --language=bogus" "$TMPDIR/cli.err" || fail "--language=bogus: wrong message"
# --export-theme sees --theme on either side; refuses a FILE.
exp_rc 0 "--export-theme=vscode --theme=dark" "$BIN" --export-theme=vscode --theme=dark
grep -q '"type": "dark"' "$TMPDIR/cli.out" || fail "--theme=dark AFTER --export-theme was ignored"
exp_rc 2 "--export-theme with FILE" "$BIN" --export-theme=vscode tests/corpus/shell.sh
# --handcoded is shell-only: a usage error, not "no grammar matched".
exp_rc 2 "--handcoded on python" "$BIN" --handcoded tests/corpus/python.py
# `-` is stdin; `--` ends options.
set +e
"$BIN" --language=python - < tests/corpus/python.py > "$TMPDIR/stdin.ndjson" 2> "$TMPDIR/cli.err"; rc=$?
set -e
[ "$rc" = "0" ] || fail "stdin with --language=python: exit $rc"
"$BIN" tests/corpus/python.py > "$TMPDIR/file.ndjson"
cmp -s "$TMPDIR/stdin.ndjson" "$TMPDIR/file.ndjson" || fail "stdin tokens differ from the same file's"
cp tests/corpus/shell.sh "$TMPDIR/-dash.sh"
(cd "$TMPDIR" && "$ABS_BIN" -- -dash.sh > /dev/null 2>&1) || fail "'vyk -- -dash.sh' did not read the file"
exp_rc 2 "dash-named file without --" "$BIN" -dash.sh

# ── 2.6.2 detection from grammar data (ADR 0025) ──
# Every route compiled into src/detect.cyr is declared by its grammar;
# the tcyr suite checks the other direction.
cd_out=$(sh scripts/check-detect.sh 2>&1) || fail "$cd_out"
# Routes that were declared but dead through 2.6.1, end to end.
mkdir -p "$TMPDIR/routes"
printf 'FROM scratch\n' > "$TMPDIR/routes/Dockerfile.dev"
printf 'all:\n\ttrue\n' > "$TMPDIR/routes/Makefile.am"
printf 'a=1\n' > "$TMPDIR/routes/rules.mk"
printf 'key = value\n' > "$TMPDIR/routes/app.properties"
printf 'int x;\n' > "$TMPDIR/routes/a.hh"
for f in Dockerfile.dev Makefile.am rules.mk app.properties a.hh; do
    exp_rc 0 "route $f" "$BIN" "$TMPDIR/routes/$f"
done
# `.asm` routes to nasm since 2.9.9 (2.6.2 – 2.9.8 left it unrouted:
# GAS read NASM's `;` comments as code). Its `;` line is one comment.
printf 'mov eax, 1 ; c\n' > "$TMPDIR/routes/a.asm"
exp_rc 0 ".asm (nasm)" "$BIN" "$TMPDIR/routes/a.asm"
"$BIN" "$TMPDIR/routes/a.asm" | grep -q '"kind":"comment","start":11,"len":3' \
    || fail ".asm: the ; comment is not one comment token (nasm not chosen?)"
# A node script detected by its shebang tokenizes the shebang as one
# token (javascript gained shebang = true).
printf '#!/usr/bin/env node\nx;\n' > "$TMPDIR/routes/tool"
exp_rc 0 "node shebang script" "$BIN" "$TMPDIR/routes/tool"
head -1 "$TMPDIR/cli.out" | grep -q '"kind":"preprocessor","start":0,"len":19' \
    || fail "node shebang line is not one preprocessor token: $(head -1 "$TMPDIR/cli.out")"
# 2.6.x audit: a real file named `<stdin>` is read (2.6.1 took the name
# for its stdin marker: exit 0, no tokens); a closed stdin says so; a
# space instead of `=` names the wanted form.
printf 'echo hi\n' > "$TMPDIR/routes/<stdin>"
(cd "$TMPDIR/routes" && "$ABS_BIN" --language=shell '<stdin>' > "$TMPDIR/stdin-named.out" 2>&1) \
    || fail "a file named <stdin>: non-zero exit"
[ "$(wc -l < "$TMPDIR/stdin-named.out")" -eq 4 ] || fail "a file named <stdin> was not read"
set +e
"$BIN" - <&- > /dev/null 2> "$TMPDIR/cli.err"; rc=$?
set -e
[ "$rc" = "3" ] || fail "closed stdin: exit $rc, expected 3"
grep -q "^vyk: cannot read standard input" "$TMPDIR/cli.err" || fail "closed stdin: wrong message"
exp_rc 2 "--language shell (space)" "$BIN" --language shell tests/corpus/shell.sh
grep -q "^vyk: missing value for --language=" "$TMPDIR/cli.err" || fail "--language without = : wrong message"

# ── 2.7.0 number literals (ADR 0026) ──
# A float, a separated integer and a datetime are each one number token.
printf '{"a": 1.5e-3}' > "$TMPDIR/n.json"
"$BIN" "$TMPDIR/n.json" | grep -q '"kind":"number","start":6,"len":6' \
    || fail "json 1.5e-3 is not one number token"
printf 'x = 1_000_000\n' > "$TMPDIR/n.py"
"$BIN" "$TMPDIR/n.py" | grep -q '"kind":"number","start":4,"len":9' \
    || fail "python 1_000_000 is not one number token"
printf 'd = 1979-05-27T07:32:00Z\n' > "$TMPDIR/n.toml"
"$BIN" "$TMPDIR/n.toml" | grep -q '"kind":"number","start":4,"len":20' \
    || fail "toml datetime is not one number token"
printf 'for i in 0..10 {}\n' > "$TMPDIR/n.rs"
"$BIN" "$TMPDIR/n.rs" | grep -q '"kind":"number","start":9,"len":1' \
    || fail "rust 0..10 is no longer a range"

# ── 2.7.1 grammar polish (ADR 0027) ──
printf 'x = f"{a}"\n' > "$TMPDIR/p.py"
"$BIN" "$TMPDIR/p.py" | grep -q '"kind":"string","start":4,"len":6' \
    || fail "python f-string prefix is not part of the string"
printf '<?php\n#[Route("/x")]\n' > "$TMPDIR/p.php"
"$BIN" "$TMPDIR/p.php" | grep -q '"kind":"punctuation","start":6,"len":2' \
    || fail "php #[ attribute is not punctuation"
printf '#ifdef X\n' > "$TMPDIR/p.cyr"
"$BIN" "$TMPDIR/p.cyr" | grep -q '"kind":"preprocessor","start":0,"len":8' \
    || fail "cyrius #ifdef is not a preprocessor line"
printf 'cat <<"E"OF\nit'"'"'s\nEOF\n' > "$TMPDIR/p.sh"
"$BIN" "$TMPDIR/p.sh" | grep -q '"kind":"string","start":12,"len":8' \
    || fail "shell <<\"E\"OF heredoc is not one string"

# ── 2.10.2 ──
# Out of memory: exit 3, a message and no output. Through 2.10.1 vyk
# printed the tokens it had room for and exited 0. A token takes 12 bytes
# and the buffer doubles on a heap that frees nothing: this input's 1,000,000
# need 25 MB, and there are 24,000 KB of address space.
awk 'BEGIN { for (i = 0; i < 500000; i++) printf "[," }' > "$TMPDIR/many.json"
set +e
(ulimit -v 24000 && "$BIN" "$TMPDIR/many.json") > "$TMPDIR/oom.out" 2> "$TMPDIR/oom.err"; rc=$?
set -e
[ "$rc" = "3" ] || fail "out of memory: exit $rc"
[ ! -s "$TMPDIR/oom.out" ] || fail "out of memory: a partial document"
grep -q '^vyk: out of memory: .*/many\.json$' "$TMPDIR/oom.err" \
    || fail "out of memory: the message is '$(cat "$TMPDIR/oom.err")'"
# A control byte as its stand-in: a C0, DEL, and a C1 written in UTF-8.
printf '# \033 \177 \302\233 x\n' > "$TMPDIR/ctl.sh"
[ "$("$BIN" --theme=none "$TMPDIR/ctl.sh")" = '# ^[ ^? \x9b x' ] \
    || fail "--theme=none does not write ESC, DEL and U+009B as ^[, ^? and \\x9b"
# A lead byte no UTF-8 decoder takes on (a surrogate's, one past U+10FFFF)
# does not shield the C1 bytes after it: `\233` is CSI.
printf '# \364\233\200\200 2J \355\240\233 2J\n' > "$TMPDIR/bad8.sh"
"$BIN" --theme=none "$TMPDIR/bad8.sh" > "$TMPDIR/bad8.out" || fail "--theme=none on invalid UTF-8: exit non-zero"
[ "$(LC_ALL=C tr -d '\000-\177\240-\377' < "$TMPDIR/bad8.out" | wc -c)" -eq 0 ] \
    || fail "--theme=none let a raw C1 byte through after a byte that starts no UTF-8 character"
# A character whose bytes are tokens of their own goes out whole: a colour
# code between them left three stray bytes on the screen.
printf 'x \342\233\224 y\n' > "$TMPDIR/cut.cyr"
"$BIN" --theme=dark "$TMPDIR/cut.cyr" > "$TMPDIR/cut.out" 2> /dev/null || true
LC_ALL=C grep -q "$(printf '\342\233\224')" "$TMPDIR/cut.out" \
    || fail "--theme=dark cut a UTF-8 character with a colour code"
# version-bump.sh refuses what is no version, and a CHANGELOG with no
# `## [Unreleased]` line, before it writes anything. Through 2.10.1
# `--help` became the version, and the second try at a failed bump
# reported success.
mkdir -p "$TMPDIR/vb/scripts" "$TMPDIR/vb/src"
cp scripts/version-bump.sh "$TMPDIR/vb/scripts/"
echo 1.2.3 > "$TMPDIR/vb/VERSION"
printf '# Changelog\n\n## Unreleased\n\n## [1.2.3]\n\nsee ## [1.2.4]\n' > "$TMPDIR/vb/CHANGELOG.md"
for v in --help v1.2.4 1.2 '1.2.4 beta' '1.2.4"; var X = "1' 1.2.4 1.2.4; do
    set +e
    sh "$TMPDIR/vb/scripts/version-bump.sh" "$v" > /dev/null 2>&1; rc=$?
    set -e
    [ "$rc" != "0" ] || fail "version-bump.sh accepted '$v'"
    [ "$(cat "$TMPDIR/vb/VERSION")" = "1.2.3" ] || fail "version-bump.sh '$v' failed after writing VERSION"
done
sed -i 's/^## Unreleased$/## [Unreleased]/' "$TMPDIR/vb/CHANGELOG.md"
sh "$TMPDIR/vb/scripts/version-bump.sh" 1.2.4 > /dev/null || fail "version-bump.sh 1.2.4 failed"
grep -q '^## \[1\.2\.4\] ' "$TMPDIR/vb/CHANGELOG.md" || fail "version-bump.sh added no CHANGELOG header"
grep -q '"vyk 1\.2\.4"' "$TMPDIR/vb/src/version_str.cyr" || fail "version-bump.sh did not write version_str.cyr"

echo "smoke: OK ($v_long) — M0 + M1 + M2 + M3 gates passing"
