# Contributing to vyakarana

Thanks for wanting to help vyakarana see more grammar.

## Prerequisites

- Cyrius toolchain at the version pinned in `cyrius.cyml`'s
  `[package].cyrius` field (currently `6.7.24`; check the file —
  the pin moves faster than this sentence). Run
  `cyriusly use 6.7.24` if the active toolchain doesn't match.
  The pin is authoritative: match your toolchain to it, never
  edit it to match your toolchain. `cyrius` must be on `$PATH` —
  <https://github.com/MacCracken/cyrius>
- A POSIX-ish host (Linux primary; macOS best-effort). vyakarana targets
  AGNOS long-term, but the development shape is portable.

## Development Workflow

1. Fork and clone
2. `cyriusly use "$(sed -n 's/^cyrius = "\(.*\)"/\1/p' cyrius.cyml)"` —
   take the pin from the file, not from memory; match it before
   anything else
3. `cyrius deps` — vendors stdlib into `lib/`. If `lib/` is
   already on disk from an older pin, `rm -rf lib && cyrius deps`
   instead. Before cyrius 6.6.20 an already-present
   `lib/<mod>.cyr` counted as satisfied and was never refreshed,
   so a stale tree survived a pin bump in silence (6.6.20 and
   later refresh it). That is exactly how 2.2.3 built against a
   6.0.x-vintage stdlib while claiming 6.1.24: the tree that
   `cyrius deps` laid down at 2.2.2 (pin 6.0.3) survived the next
   bump untouched, and nothing caught it until 2.3.0.
4. `sh scripts/embed-grammars.sh` — generates the gitignored
   `src/grammar_blobs.cyr`, each grammar compacted (comments and
   blanks dropped); a fresh checkout will not build without it
   (ADRs 0014, 0029)
5. Branch from `main`
6. Make your change
7. Run every gate below before opening a PR — CI runs the same
   set, in the same order
8. Reference the roadmap release your change belongs to, if it has
   one

## Bumping the version

`sh scripts/version-bump.sh <new-version>` is the only supported
way to move the version. It writes exactly three things:

- **`VERSION`** — the source of truth.
- **`src/version_str.cyr`** — regenerated unconditionally, even
  on a same-version run
  (`sh scripts/version-bump.sh "$(cat VERSION)"` is the
  documented regenerate-without-bumping path). A drifting
  `vyk --version` literal is how the 1.0.3 cut nearly shipped
  reporting 1.0.2.
- **`CHANGELOG.md`** — a `## [X.Y.Z] — <today>` header, and only
  the header.

Everything else is manual: the CHANGELOG body, the cyrius
toolchain pin in `cyrius.cyml`'s `[package].cyrius` (independent
of vyakarana's own version — the two move on separate clocks),
`docs/development/state.md` if the status shifted, the version
and date on the `.TH` line of `docs/man/vyk.1`, and
`dist/vyakarana.cyr` via `cyrius distlib`. `cyrius.cyml`'s
`version` field needs no touch; it resolves `${file:VERSION}`.
Run `sh scripts/embed-grammars.sh` *before* `cyrius distlib` —
since 6.2.52 distlib exits 1 on a `[lib]` modules entry it can't
read, and `src/grammar_blobs.cyr` is gitignored.

**Known wart — read the CHANGELOG diff after every bump.** The
insert is an anchored `sed` append on the literal `## [Unreleased]`
line, which knows nothing about where that section ends. Whatever
`[Unreleased]` was holding — a real entry you hadn't filed yet, or
the `_No unreleased changes._` placeholder — lands *below* the new
header and is therefore misfiled under the new version:

```text
## [Unreleased]

## [2.4.0] — 2026-07-31

_No unreleased changes._      <- still belongs to [Unreleased]
```

Move it back by hand before committing.

See cyim's and cyrius's `version-bump.sh` for the canonical
pattern this script follows.

## Gates

CLAUDE.md's gates, unrolled — CI's steps, in the order CI runs
them. All must be green before a PR merges:

```sh
cyrius deps                             # vendors stdlib into lib/
sh scripts/embed-grammars.sh            # regenerates src/grammar_blobs.cyr
cyrius build src/main.cyr build/vyk
sh scripts/lint-fmt.sh                  # lint + fmt --check, and sh -n of every script
cyrius test tests/vyakarana.tcyr
sh scripts/smoke.sh build/vyk
sh scripts/check-size.sh                # the shipped (DCE) binary's size, reported
cyrius build scripts/audit/harness.cyr build/vyk-audit \
    && build/vyk-audit auto tests/corpus/openqasm.qasm every
cyrius fuzz                             # the harnesses in fuzz/*.fcyr
cyrius distlib --check                  # dist/vyakarana.cyr current; exit 1 if stale
```

Lint and fmt are not optional — CI gates both, and either one
failing blocks the tag. `lint-fmt.sh` covers `src/`, the audit
harness in `scripts/audit/`, `fuzz/` and `tests/bcyr/`, and checks every
script's syntax. It skips `src/grammar_blobs.cyr`, whose long
string-literal lines are generated on purpose, and
`tests/vyakarana.tcyr`; do not run `cyrius fmt` on that one, it rewrites
the whole file.

`check-size.sh` builds the `CYRIUS_DCE=1` binary that releases
ship and prints its size. There is no hard limit on it (ADR 0029,
amended 2.9.8) — but say in the CHANGELOG what a change costs, as
each release's entry does.

The audit-tools line builds and runs the harness of the sweeps that
audits run by hand (`scripts/audit/` — see its README), so it cannot rot
between audits. `cyrius distlib --check` fails
when the committed `dist/vyakarana.cyr` is not what `cyrius distlib`
would write; it only compares, so CI then runs `cyrius distlib`, which
fails on a bundle that does not compile. If your
change touches a module named in `cyrius.cyml`'s `[lib]` block, run
`sh scripts/embed-grammars.sh && cyrius distlib` and commit the
regenerated bundle.

At 2.10.2 green means 2910 test assertions and 8/8 fuzz
harnesses. Run the gates yourself rather than trusting a doc that
says "green" — 2.2.3 shipped with a test suite that did not
compile, and nobody noticed because nobody re-ran it.

There is no Makefile — `cyrius <subcommand>` is the whole build system.
Never shell out to the compiler (`cycc`) directly.

## Token-kind palette is stable

The ten token kinds in `src/token.cyr` are load-bearing for downstream
consumers and for every grammar author. **Do not add new kinds in a
patch release.** If a grammar cannot express what it needs with the
existing ten, open an issue describing the missing distinction before
opening a PR — the answer is often "the theme renderer can distinguish
that; the tokenizer should not."

## Grammar format decisions

vyakarana grammars are CYML, not TextMate / Sublime / tree-sitter.
Design reasoning lives in `docs/development/vyakarana-design-spec.md`. When adding a new
bundled grammar, start from the bundled grammar closest to the new
language and copy its shape — `grammars/json.cyml` is the plainest,
`grammars/shell.cyml` the most specialised (heredocs, `start_after`).
Don't invent a new structure ad-hoc.

**Detection routes are declared twice, on purpose** (ADR 0025). A new
extension, filename or shebang interpreter goes in the grammar's
`[grammar]` table (`extensions`, `filenames`, `shebangs`) *and* as a
route in `src/detect.cyr`. `cyrius test` fails if a declared entry does
not route; `sh scripts/check-detect.sh` (run by smoke) fails if a route
is not declared. A grammar with `shebangs` needs `shebang = true`.

## Zero-copy discipline

Tokens are `(kind, start, len)` into the caller's source buffer. No
token may own an allocated string — if your grammar needs to
normalize (lowercase keywords, strip quotes, resolve escapes) that's
the consumer's job, not vyakarana's. This is non-negotiable for
streaming tokenization.
