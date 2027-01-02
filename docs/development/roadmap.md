# vyakarana — Roadmap

**Future work only.** What has shipped is in
[`CHANGELOG.md`](../../CHANGELOG.md); where the project stands now is
[`state.md`](./state.md); why things are the way they are is in the
[ADRs](../adr/README.md). When a release ships, its entry is deleted
from this file.

---

## How releases are planned

- **Evidence first.** Each release below is defined by defects and gaps
  already found and reproduced — by an audit, a real-file sweep, a
  consumer — not by guesses at future demand. The closeout audits ([2.5.x](../audit/2026-10-20-2.5.x-closeout-audit.md),
  [2.6.x](../audit/2026-10-20-2.6.x-closeout-audit.md),
  [2.9.x](../audit/2026-10-21-2.9.x-closeout-audit.md),
  [2.9.12](../audit/2026-10-27-2.9.12-closeout-audit.md),
  [2.10.2](../audit/2026-12-24-2.10.2-hardening-audit.md)) are the main
  source.
- **Versioning.** The 2.9.x arc shipped the former backlog as patches, as
  2.5.2, 2.6.2 and 2.7.1 shipped token-boundary changes: each entry's
  CHANGELOG lists what tokens change, and new public API still needs
  an ADR. Outside an arc: a minor when token boundaries change for some
  input or a feature lands, a patch otherwise. The CLAUDE.md hardening
  step runs as a closeout patch at the end of each arc, with the sweeps
  from `scripts/audit/`.
- **Toolchain catch-ups** are user-directed patch releases at any point
  in the train (pin → re-vendor → gates → byte-identical output A/B).
  They carry other work only when the user asks for both, and then the
  A/B runs on the pin move alone, before anything else changes.
- **Standing constraints.** The ten-kind palette, the `Token` layout
  and the streaming API change only with an ADR (CLAUDE.md §Do not).
  No regex rule type unless a grammar genuinely cannot be expressed
  without one ([ADR 0005](../adr/0005-m2-rule-type-scope.md)).
  vyakarana stops at tokens; parsing belongs to a parser library.

---

## Scheduled

Nothing, and no issue is open: a file directly under
[`issues/`](./issues/) is an open one, and resolved ones move to
[`issues/archived/`](./issues/archived/). An
entry goes here when the user schedules one, and each ships only when the
gates are green and, where it adds a gate, that gate is shown to fail on
the release before.

---

## Candidates

Known limits ([`state.md`](./state.md)) for which the 2.10.2 audit
measured the damage and worked out the smallest repair. None is scheduled.
Each adds a key or a rule type, so each needs an ADR.

| Limit | Damage measured on real files | Smallest repair |
|---|---|---|
| Regex literals in javascript, typescript, ruby: a quote inside one opens a string over the code after it | 43 of 1,453 JavaScript files, 22 of 1,394 TypeScript | A rule `match = "slash"`: opens only when the token before it is not a value; `[…]` hides the closer; no line break. That test found 2,015 of 2,015 regexes and misjudged 0 of 751 divisions. A stream must carry "the last token was a value". Not a regex rule type (ADR 0005) |
| Markdown code spans of two or more backticks, and a stray backtick after a blank | 524 of 165,429 spans missed | Closer = a run of the same length, bounded by the blank line; an unmatched run is an operator |
| Fences that open after a blank in mid-sentence | not counted | Openers at a line's start only, inside containers |
| Nix `''${` and `'''`; the doubled quote of SQL, PowerShell and YAML, which splits one string in two | 0 of 15 nix files; cosmetic in the others | Pair-rule key `end_unless = "BYTES"`: an end followed by one of these does not close |
| TOML / CYML strings that end in a quote of their own | 0 of 2,354 strings, one fixture | Pair-rule key `end_extra = 2`; the same hold in the drain as the row above, so both together |
| PowerShell `$i--`, `$i-1` | one token a use; nothing runs on | A second identifier shape chosen by its first byte: `ident_sigil`, `ident_sigil_cont` |
| Elixir sigils, ruby and crystal percent literals | elixir not counted; 12 literals in 205 ruby files | No scanner change: pair rules by letter and bracket, about 10 KB of grammar for elixir; or one key that lists the brackets |
| PHP's HTML outside `<?php … ?>` | not counted | A `compose_region`, or php inside html |
| Unicode brackets join the name beside them: `⦃m` and `«in»` in antt and rattle, `⟨fun` in lean | 178,980 of 182,952 `⦃` and `⦄` in 110 MB of AnTT (2.12.0); boundaries only, nothing runs on | A key that lists the characters no identifier holds: `ident_stop = ["⦃", "⦄", "«", "»"]` |
| Hex floats `0x1.8p3` | 13 literals in 600 Go files | One more number flag |

---

## Not planned

- **A regex rule type** — only if a grammar genuinely cannot be
  expressed without one (ADR 0005).
- **3.0.0** — only for a consumer-driven contract break (token kinds,
  the `Token` layout, the streaming API).
- **Parsing** — vyakarana stops at tokens.

---

## Risks

| Risk | Mitigation |
|---|---|
| A grammar needs a distinction the ten kinds cannot express | Defer adding a kind; check whether a theme can distinguish by token text first |
| Consumers want parsing, not tokens | Point them at a parser library; vyakarana stops at tokens |
| Streaming complexity keeps concentrating in the drain (holds, watches, groups, the marker window) | Every drain decision reads scanner-reported state (ADR 0028); every drain change is gated by `fuzz/chunk_invariance.fcyr` (all 55 corpora at 8 chunk sizes and two-feed splits every 37 bytes, 108 shapes at every offset, on new streams and on one reset between them) and `fuzz/consumer_grammar.fcyr` (generated grammars), and swept by `stream-sweep.sh`'s every-offset split of every corpus at each audit |
| Gates that pass on inputs too narrow to fail — the recurring theme of the 2.3.4, 2.5.2, 2.6.x, 2.9.x, 2.9.12 and 2.10.2 audits | Every new gate is shown to fail against the previous release before it ships, and against deliberately broken code |
| A change that reads a construct further than before — to the end of the input — swallows real documents without an error token (2.9.10's fences, the 2.9.12 audit) | `scripts/audit/ab-sweep.sh` over real files before it ships, read by largest token, not only by error count |
| Public API added in patches (2.9.8, 2.9.11, 2.10.1) | Additive only, each behind an ADR; a contract break is 3.0.0 |
| A per-token cost added for one grammar's feature slows every scan of that grammar (2.9.5's inline rules, found six releases later) | `scripts/bench-paired.sh` against the arc's first tag, not only the last |
