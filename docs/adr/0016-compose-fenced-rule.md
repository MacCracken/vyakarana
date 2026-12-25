# 0016 — `match = "compose_fenced"` rule type for markdown fences

- **Status:** Accepted — an unclosed fence's reading amended by [ADR 0032](0032-resumable-compose-regions.md) (2.9.10), reverted in 2.9.12; where a fence opens amended in 2.10.2
- **Date:** 2026-05-08
- **Deciders:** RM (1.13.2 cut)
- **Relates to:** [ADR 0013](0013-grammar-composition-rule.md)
  (compose rules for HTML `<style>` / `<script>`),
  `src/grammar.cyr`, `src/grammars/default_scanner.cyr`,
  `grammars/markdown.cyml`, `tests/vyakarana.tcyr` 1.13.2
  group

## Context

ADR 0013's `match = "compose"` rule type routes the body bytes
between two **literal** start / end markers through a different
grammar named at grammar-definition time. That works for HTML
(`<style>` always means CSS, `<script>` always means JavaScript)
but doesn't fit Markdown's fenced code blocks:

````
```rust
fn add(x: i64) -> i64 { x + 1 }
```
````

The triple-backtick start marker is the same for every language —
the language tag (`rust`, `python`, `bash`, `c`, …) is captured
from the bytes between the start marker and the next newline (the
"info string" in CommonMark terms). A literal-prefix match can't
bind that capture.

Through 1.13.1 the markdown grammar handled fences with a regular
`match = "pair"` rule that matched everything between two ``` ` ` `
markers as one TK_STRING. That preserved the coverage invariant
but ignored the inner language entirely. Stand-in for the real
behaviour, deferred from ADR 0013's "When to revisit".

## Decision

**Add a new rule type `match = "compose_fenced"` that captures
the language tag from the input bytes between `start` and the
next LF, and routes the body through the grammar named by that
tag.**

Layout of a recognized fence:

```
<start><tag><info-tail>\n<body>\n<end>
```

- `<start>` — literal, e.g. `` ``` ``. Matched at the cursor.
- `<tag>` — `[A-Za-z0-9_+-]+`. The first run of tag-bytes
  immediately after `<start>`. Empty tag is allowed (falls
  through to graceful-degradation; see below).
- `<info-tail>` — bytes from end of `<tag>` to first LF. Ignored
  for grammar lookup. CommonMark allows arbitrary text here
  (e.g. `` ```rust title="add"`` `` for renderer hints).
- `<body>` — bytes routed through the grammar named by `<tag>`.
- `<end>` — literal, e.g. `` ``` ``. Matched at start-of-line
  (after an LF or at body_start). *(Amended 2.9.1: or after a run of
  the rule's optional `end_indent` bytes from the line start —
  markdown sets `" \t>"`, so a fence in a list item or a blockquote
  closes at its own indented or quoted closer. Column 0 only, the
  original rule, stayed in force until then: such a fence ran on to
  the next column-0 fence and took its opener as the close, pairing
  every later fence in the document one off. 830 indented or quoted
  fence lines in 195 of one machine's 7,770 markdown files. The
  candidate positions depend only on the bytes, never on the opener,
  so the no-closer watermark holds. CommonMark allows three spaces
  past the container's indent; with no containers tracked, any run
  counts.)*

Recognition pipeline: new step **0b** in
`tokenize_with_grammar`, immediately after step 0 (compose).
Same rationale as ADR 0013 — outer-grammar tokenization would
otherwise eat the `` ``` `` markers byte-by-byte (matching
inline ``` ` ` ``` pair rules first).

When recognized, emit:
1. `<start><tag><info-tail>\n` as one TK_PUNCTUATION token (the
   open-marker span).
2. Body tokens via the inner grammar, with offsets shifted into
   the outer coordinate system.
3. `<end>` as one TK_PUNCTUATION token.

The tag names a grammar. *(Amended 2.9.1: by name; failing that,
ignoring ASCII case, by name, by an `extensions` entry `.tag` or by a
`shebangs` entry — the detection data of ADR 0025 —
`registry_find_fence_tag`. Through 2.9.0 only an exact name resolved:
the example tag `bash` above never did, and 3,679 of 7,607 tagged
fences on one machine — `sh` 1,936, `bash` 1,204, `cyr` 331 — came
back as one string.)*

Graceful degradation:
- **Empty tag** (` ```\n`) → body emits as one TK_STRING.
- **Unknown tag** (` ```bogus\n`) → body emits as one TK_STRING.
- **Unclosed fence** (no `<end>` before EOF) → step 0b returns 0
  and the rest of the cursor falls through to the regular pair /
  line / words pipeline. The outer grammar eats the bytes; the
  coverage invariant still holds. *(Amended 2.9.10: the body now runs
  to the end of the input with its inner grammar, as CommonMark reads
  it — or as one string, untagged — so a stream can commit it before
  the input ends; ADR 0032.)* *(Amended 2.9.12: reverted — the outer
  grammar's bytes again, ADR 0032 point 1 says why. Also: a tag resolves
  through no extension the content decides between grammars — `asm`,
  since `.asm` is GNU as or NASM by content — so an `asm` fence is one
  string, as through 2.9.8.)*

CYML rule shape:

```toml
[[rules]]
match = "compose_fenced"
start = "```"
end = "```"
```

No `inner` field — the inner grammar is per-fence-instance,
captured from the input bytes.

`Grammar` record gets a new field `compose_fenced_rules` at
offset 168 (`GRAMMAR_SIZE` 168 → 176). New struct
`ComposeFencedRule` (16 bytes: start, end). Loader handles
`match = "compose_fenced"` → mt = 5 in `_gp_close_rule`.
*(Amended 2.9.2: the record is 40 bytes now — a no-closer
watermark at +16 / +24 since 2.5.2, and `end_indent` at +32 since
2.9.1.)*

## Consequences

### Positive

- **Markdown fences route correctly.** ``` ```rust ``` ``` body
  produces TK_KEYWORD for `fn` / `let` / etc. via the Rust
  grammar; ``` ```python ``` ``` produces TK_KEYWORD for `def`.
  Verified by 1.13.2 probes in `tests/vyakarana.tcyr`.
- **Liberal info-string acceptance.** `` ```c++ ``,
  `` ```python3 ``, `` ```rust title="add" `` all work — the
  tag scanner stops at the first non-tag byte, the info-tail
  is ignored.
- **Graceful degradation matches ADR 0013.** When the inner
  grammar isn't loaded or no tag is given, the body emits as
  one TK_STRING — same shape as compose's missing-grammar
  fallback. Coverage invariant holds in every case.
- **Backward-compatible at the CYML surface.** Existing
  `match = "compose"` rules keep working unchanged. Markdown
  switches from a pair rule to compose_fenced; no other grammar
  is affected.

### Negative

- **Two compose-shaped rule types now exist.** `compose` for
  fixed inner; `compose_fenced` for captured tag. They share a
  lot of structure (start / end / body / recursion / fallback)
  but the dispatch is per-rule-type. Future generalization
  could collapse them — e.g. a `compose` with optional
  `inner_capture = true`. Not worth doing today; two rules is
  fewer than the current count of pair / line / words.
- **Tag character class is closed.** `[A-Za-z0-9_+-]` covers
  every grammar name we ship today. CommonMark technically
  allows arbitrary tag bytes up to whitespace, so an exotic
  info-string like `c#` would only see `c` as the tag (since
  `#` isn't in the class) and `#` would land in the info-tail.
  Today's grammar set has no `#`-containing names — fine. If
  a future grammar wants `c#`, extend the class.
- **`compose_fenced` is markdown-driven for now.** The CYML
  rule type is general — any grammar can use it. But
  practically only `grammars/markdown.cyml` adopts it in 1.13.2.
  Other grammars with similar constructs (org-mode source
  blocks, AsciiDoc listing blocks, RST literal blocks) would
  add corresponding grammars + rules in the future.
- **Open-marker token includes the LF.** The TK_PUNCTUATION
  span for the open marker covers `<start><tag><info-tail>\n`.
  Slightly noisier than emitting the LF as TK_WHITESPACE
  separately, but simpler — the tokenizer doesn't have to
  re-discover where the tag ends and the info-tail starts.
  Theme renderers that care can re-pair by token kind +
  position.

### When to revisit

- **Tilde fences** (`~~~rust ... ~~~`). CommonMark also accepts
  `~~~` as the fence marker. Today only `` ``` `` works because
  the rule has a literal `start = "```"`. A second
  `compose_fenced` rule with `start = "~~~"` would handle it,
  at the cost of doubling the matcher. Defer until a real
  consumer asks (not in any vidya corpus today).
- **Variable-length fences** (`````` `` … `` ``````, four or
  more backticks for nesting). CommonMark allows fences of 3+
  backticks, with the close needing ≥ as many as the open.
  Out of scope; today's matcher uses the exact literal. A
  consumer with nested-backtick markdown (rare) would need this.
  *(2.10.2: four and five, below.)*
- **Indented code blocks.** Markdown also recognizes
  4-space-indented code as a code block. Different recognizer
  shape; no language tag; not in scope for this ADR.
- **Generalization with `compose`.** If we add a third
  capture-shaped variant (e.g. capture from balanced
  delimiters), revisit whether the three rule types should
  merge into one with a flag.
- **Markdown fences in non-markdown grammars.** AsciiDoc and
  org-mode have similar source-block constructs. If those
  grammars land in vyakarana, they'll add their own
  `compose_fenced` rules with different start/end markers.

## Amendment — where a fence opens (2.10.2)

The start marker opened a fence wherever it stood. Prose about fences
quotes them, and each such "```" took the next real fence's opener as its
own closer: from there on code was prose and prose was code, with few
error tokens to show it. Two conditions now apply:

- **After a backtick marker, the info string holds no backtick.** A line
  such as `` ``` x ``` `` is a code span (CommonMark 4.5, which restricts
  backtick fences alone). Any other marker's info line stays free text.
- **`start_after`** ([ADR 0022](0022-line-rule-start-after.md)) is valid on
  the rule. markdown and mdx set it to the line break, blank, tab and `>`,
  so a quoted "```" or one after a word opens nothing. It sees one byte
  back, not the line: a "```" after a blank in running text still opens a
  fence when a later line closes it.

Fences of four and five backticks, which show a three-backtick fence, have
a rule each in markdown and mdx: at column 0, closed by a run of as many.
Through 2.10.1 the three-backtick rule read most of them by accident (42 of
50 real ones; 50 now), and the conditions above would have ended that. Six
or more, and long fences in a list or a quotation, are not recognised.

Against micromark over 1,495 files with 165,429 code spans, together with
the grammars' new inline rule: spans missed 14,025 → 524, prose inside a
wrong string 1,160,036 → 10,349 bytes.
