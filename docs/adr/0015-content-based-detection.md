# 0015 — Content-based language detection

- **Status:** Accepted (the assembler vote rewritten in 2.10.2, amended below)
- **Date:** 2026-05-08
- **Deciders:** RM (1.11.2 cut)
- **Relates to:** ADR 0001 (extension-based dispatch as the
  starting contract — *amended 2.9.1: ADR 0001 is the corpus sync
  policy and says nothing about dispatch*), `src/detect.cyr`, `src/main.cyr` `main()`,
  `tests/vyakarana.tcyr` "1.11.2 content-based language detection",
  the `.s` / `.S` ambiguity carried since 1.2.3

## Context

Through 1.11.1 the only public dispatch was `detect_language(path)`
— pure suffix matching. That covered the well-named majority but
left three classes of input wrong:

1. **Asm flavour split.** `.s` and `.S` extensions are shared
   between GAS-style x86_64 (Intel or AT&T syntax) and ARM
   AArch64. The grammar surface is similar enough that picking
   the wrong flavour produces a tokenization full of `TK_ERROR`
   spans (the wrong line-comment marker, the wrong directive
   prefix). Through 1.11.1 the only mitigation was
   `--language=asm_aarch64` on the command line — discoverable
   only by reading the asm grammar headers.
2. **Extensionless files.** `bin/install`, `scripts/deploy`,
   `bootstrap` — Unix files with shebang lines but no extension.
   The path dispatch returned 0; vyk emitted `EXIT_NO_GRAMMAR`.
3. **Format-by-magic files.** `<?xml`-led files saved without
   an extension; HTML pages saved as plain `index`. Same
   no-grammar result.

vidya hadn't asked for this yet, but the LSP bridge (1.11.0) and
theme export (1.11.1) put vyakarana on the path of being adopted
as a renderer by tools that *will* throw extensionless or
unannotated input at it. Better to fix this before consumers ship
a workaround.

## Decision

**Add a byte-pattern content sniff and an extension-vs-content
combiner alongside the path dispatch. Three entry points, all
public.**

- `detect_language(path)` — unchanged shape; suffix match,
  returns name or 0. Moved from `src/main.cyr` to
  `src/detect.cyr`.
- `detect_language_from_content(src, src_len)` — new. Strips a
  UTF-8 BOM, then runs:
  1. Shebang sniff. `#!` on the first line; the interp name
     is the last slash-separated component (with `env` skipped
     so `#!/usr/bin/env python3` resolves to `python3`).
     Matched as a prefix so version suffixes (`python3`,
     `bash5`) work. Today: `bash` / `zsh` / `dash` / `sh` →
     `shell`; `python*` → `python`; `node*` → `javascript`;
     `ruby*` → `ruby`; `lua*` → `lua`; `php*` → `php`. Other
     interps (perl, awk, etc.) return 0.
  2. Signature peek. Fixed prefixes after the BOM:
     `<?xml` → `xml`, `<!DOCTYPE html` (any case) and
     `<html` → `html`, any other `<!DOCTYPE …` → `xml`.

  *(Amended 2.9.2: the sniff has moved on. The BOM is skipped for
  the signature peek only — a BOM before `#!` is no shebang; the
  kernel would not run it as one (2.5.2). The interpreters grew
  `pwsh` / `powershell` → `powershell` and `julia` → `julia` (2.6.2),
  and each must be declared in its grammar's `shebangs` (ADR 0025);
  `sh` matches only up to three bytes, so `shellcheck` is no shell;
  blanks after `#!` and `env`'s own options are skipped. "Any case" is three
  spellings — `<!DOCTYPE html`, `<!DOCTYPE HTML`, `<!doctype html`;
  `<!doctype HTML` detects as nothing.)*
- `detect_language_combined(path, src, src_len)` — new. Path
  dispatch first; if the result is `asm_x86_64` (the default
  for `.s` / `.S`) the asm flavour is rescored from content
  signals. If path returns 0, falls through to the content
  sniff. This is what `vyk` calls.

Asm flavour scoring (`_detect_asm_flavor`): scan first 4KB,
count weighted hits.

- ARM signals (any → +1, except `.arch armv*` → +5,
  `b.eq`/`b.ne` → +3, `ldp`/`stp` → +2): `.arch armv8`,
  `.arch armv7`, `b.eq`, `b.ne`, `ldp `, `stp `, ` x0,`,
  ` x1,`, ` w0,`, ` w1,`, `xzr`, `wzr`.
- x86_64 signals (`.intel_syntax`/`.att_syntax` → +5, others
  → +1): `.intel_syntax`, `.att_syntax`, ` rax`, ` rdi`,
  ` rsi`, ` rsp`, ` rbp`, `syscall`, `xmm0`.

Higher score wins. Tie / no-signal defaults to `asm_x86_64`
(preserves the 1.0–1.11.1 behaviour for unannotated asm). *(The signal
list and the window are 2.10.2's now: last section.)*

The `vyk` CLI now reads the file once, then calls
`detect_language_combined`. `tokenize_file` was renamed
`tokenize_buf` to take a pre-read buffer + length.

`src/detect.cyr` joins `[lib] modules` so `dist/vyakarana.cyr`
exposes the byte API to downstream consumers (along with the
existing `tokenize_source` / `lsp_kind_*` surfaces). *(Amended 2.10.0:
`tokenize_source` was removed in 2.0.0 — ADR 0017; the bundle tokenizes
through the streaming API.)*

## Consequences

### Positive

- **Asm corpus auto-detects.** `vyk tests/corpus/asm_aarch64.s`
  no longer produces `TK_ERROR` for every `//` comment. The
  smoke script verifies both flavours auto-route correctly with
  zero error tokens.
- **Extensionless scripts work.** A file with
  `#!/usr/bin/env python3` and no extension tokenizes as
  Python. Probe in `tests/vyakarana.tcyr` covers env / direct
  / unknown shebangs across six interp families.
- **Magic-byte formats work.** `<?xml` / `<!DOCTYPE html` /
  `<html` resolve when extension isn't there.
- **Public byte API.** Consumers that already have bytes (vidya
  rendering an inline snippet, an LSP plugin handling
  `didOpen`) can call `detect_language_from_content` directly
  without inventing a path.
- **Fully back-compatible.** Path dispatch unchanged; combined
  entry only refines `asm_x86_64` and only when path returned 0
  in the first place.

### Negative

- **A second public surface to keep stable.** `detect_language`
  was already documented as the shape consumers depend on. Now
  there's `detect_language_from_content` and
  `_combined` too — three entries, three bodies of stability
  promise. Mitigated by keeping each one narrow (no
  cross-cutting state, pure functions, no global registry).
- **The asm scoring is heuristic.** A file with only `mov rax,
  1` — no syntax pragma, no other registers — gets a score of
  +1 for x86 vs 0 for ARM, picks x86_64. Defensible. But a
  file with a stray `b.eq` in an ARM-style label (rare) would
  tip the vote. Documented the score table explicitly so
  future contributors can adjust without reverse-engineering.
- **Reads happen earlier.** `vyk` used to lazy-read the file
  inside `tokenize_file`; now `main` reads up front so detect
  has bytes to work with. For a no-grammar path that wouldn't
  have tokenized anyway, that's a wasted 1MB read. Acceptable
  — `EXIT_NO_GRAMMAR` was already a hot-path-cold result and
  vyk's `VYK_SRC_CAP` allocation stayed the same.
- **Shebang interp list is closed.** Every new interp (R, Tcl,
  Julia, Crystal, …) needs a new conditional. Each is a
  one-line change and the worst failure mode is fall-through
  to 0; not a refactor pressure point.

### When to revisit

- A consumer asks for **content-based detection on path-known
  extensions** (e.g. a `.txt` that's secretly Markdown). Today
  the combined entry trusts the extension when it produces a
  non-asm result. Adding an `--detect=content` mode that always
  runs the content sniff first is a small additive change.
- A grammar arrives whose canonical files have **neither
  extension nor shebang nor magic bytes** (e.g. a domain-
  specific config without a header). Then we'd need a real
  fingerprinting pass — keyword-density vote, n-gram model,
  or a corpus-trained classifier. Out of scope for 1.x; that's
  a 2.x conversation.
- The asm flavour vote misroutes a real corpus. The fix is
  data-driven: extend the signal lists, possibly add a strong
  arch-directive override (e.g. seeing `.arch armv9-a`
  short-circuits the score). Don't rewrite the structure.
- We add a streaming API (2.0.0). Detection then has to work
  on a smaller window than the full file — the current 4KB cap
  on the asm scan is already close, but shebang and signature
  paths need explicit "first N bytes" contracts. *(Amended 2.9.2:
  2.0.0 shipped without them. The three entry points still take a
  buffer, and a streaming caller passes what it has — the asm vote
  reads at most the first 4 KB, the shebang sniff the first line,
  the signature peek the first bytes after a BOM.)*

## Amendment 2.9.9 — `.asm`

`.asm` routes to the new nasm grammar (path dispatch), and
`detect_language_combined` lets content vote it back: GAS signals in the
first 4 KB (`.intel_syntax`, `.globl`, `.section`, `.type`, AT&T
`%rax` / `%rsp`, `.arch armv8`) against NASM's (`section .`, `%define`,
`%include`, `%macro`, `bits 64`, `default rel`, a line-start `global`,
`resb`, `db`, `;` lines). GAS has to win outright — `.asm` is NASM's
by default — and then the asm flavour vote above picks x86-64 or
AArch64. All 81 `.asm` files on the dev host (ring's pregenerated
NASM, aom's) stay nasm. `_detect_gas_or_nasm` is a content sniff, like
`_detect_asm_flavor`, so `scripts/check-detect.sh` lets it return a
name. *(Amended 2.9.12: NASM's `section .` was searched anywhere, so GNU
as's own `.section .text` scored it, and `.global` counted for nothing —
503 of one machine's 1,417 GNU as files voted NASM as `.asm` (the 2.9.12
audit, reviewer D). The vote now counts line starts: a `.directive` line
(not a `.label:`) for GNU as against NASM's `section`, `segment`,
`global`, `extern`, `bits`, `default`, `align` and `%` lines, beside the
strong substrings. 66 of the 1,417 still vote NASM, files with nothing
decisive in them; all 83 NASM `.asm` files stay nasm. And
`check-detect.sh` now lets each sniff return only the grammars it
decides between.)*

## Amendment 2.10.2 — the assembler vote counts words

The vote was 21 substring searches, each counted once. A signal began
with a blank, so a tab-indented file — most of them — had none, and
`fstp` voted for AArch64 as `stp`. On 2,419 distinct `.s` / `.S` files,
labelled by path and checked with GNU as for both machines, 108 of 672
AArch64 files and 10 of 864 x86 ones went to the wrong grammar.

It is one pass over the words now. A tab equals a blank, a word is matched
from its start, and every occurrence votes:

- **AArch64** — `.arch armv8` +5; +1 for `x0` – `x30` and `w0` –
  `w30` as operands, `xzr`, `wzr`, vector registers (`v0.16b`), `ldp`,
  `stp`, `adrp` and the `b.` conditions.
- **Not AArch64** — `.intel_syntax`, `.att_syntax` −5; −1 for the `rax` and
  `eax` families, `%`-prefixed or not, `xmm0`, `ymm0`, `zmm0`, and for
  `ld`, `sd`, `li`, `la`, `addi`: RISC-V has registers called `x0` – `x31`.
- No longer signals: `syscall` (mostly in AArch64 comments) and
  `.arch armv7` (32-bit ARM is not AArch64).

A tie goes to `asm_x86_64` as before. The vote reads the first 4 KB, and
goes on to 16 KB only while nothing has voted: a long licence header used
to hide the code. AArch64: 564 → 668 of 672 right; x86: 854 → 864 of 864.
The four misses rename every register with `#define`.

The `.asm` vote (GNU as or NASM) still reads 4 KB. A `.word` at a line's
start counts for GNU as unless the whole word (letters, digits, `.`, `_`) is
followed by `:`, or by a NASM data word and a blank: `.next_1:` is a NASM
local label and `.x resd 1` a `struc` field. A `.model` line, or a `.code`
line with no number after it, is MASM, whose `;` comments are NASM's, and
decides for NASM; `.code 16` and `.code 32` are 32-bit ARM. All 234 real
`.asm` files on the development host vote NASM. Of 3,625 GNU as files
renamed to `.asm`, 195 still do, as before.
