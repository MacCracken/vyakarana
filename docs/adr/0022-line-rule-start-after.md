# 0022 — `start_after`: a line rule that only opens at a word boundary

- **Status:** Accepted (amended 2.10.2: pair rules and fences too)
- **Date:** 2026-10-20
- **Deciders:** 2.6.0 shell-correctness work (proposed) / user (accepted
  via the pinned 2.6.0 roadmap entry)
- **Relates to:** [ADR 0005](0005-m2-rule-type-scope.md) (rule types),
  [ADR 0017](0017-streaming-api.md) (streaming), `src/grammar.cyr`,
  `src/grammars/default_scanner.cyr`, `src/tokenize.cyr`,
  `src/grammars/shell.cyr`, `grammars/shell.cyml`,
  `tests/corpus/shell.sh` line 49,
  [2.5.2 audit](../audit/2026-10-20-2.5.x-closeout-audit.md) §Scheduled

## Context

A `line` rule fires wherever its start marker appears. That is right
for most comment syntaxes — `//`, `--`, `;`, and `#` in python, ruby,
toml — but not for shell. In bash a `#` begins a comment only when it
begins a word: at the start of input or right after a metacharacter
(space, tab, newline, `;` `&` `|` `(` `)` `<` `>`). Everywhere else it
is ordinary text: `${#arr[@]}` (length), `${x#p}` / `${x##*/}`
(prefix strip), `a#b`.

Through 2.5.2 shell's `#` rule fired on every `#`, so each of those
swallowed the rest of its line as a comment. The bundled corpus — a
vidya snapshot — has one (`len=${#input}`, line 49); the gates passed
because the coverage invariant holds either way and the hand-coded
oracle made the identical mistake.

`special_vars` already rescued `$#`, but only because `$#` is two bytes
the scanner reaches at the `$`. `${#` puts a `{` in between, and no
existing rule type can say "this marker counts only after these bytes".

## Decision

Add an optional `start_after` key to `match = "line"` rules: a string
of bytes. When present, the rule's start marker matches only at the
start of input or when the byte immediately before it is one of those
bytes. When absent, behaviour is unchanged. Shell uses
`start_after = " \t\n\r;&|()<>"` (bash's metacharacters plus CR), and
adds `#` to its operators so a declined `#` is a 1-byte operator, not
`TK_ERROR`.

**Streaming.** The decision reads the byte BEFORE the cursor. Inside a
buffer that is `src[i-1]`; at `i == 0` of a mid-stream buffer that
byte was committed and compacted away. The drain therefore records the
last byte it removes from the buffer (stream record `+96`, both
compaction sites) and hands it to the scanner as a one-shot
(`_ds_buf_prev`), as 2.5.2's `_ds_not_file_start` does for shebangs.
Compose bodies tokenized recursively see `-1` — their own start.

**Scope.** Line rules only; `_gp_close_rule` rejects `start_after` on
any other match type and rejects an empty value. Only shell uses it in
2.6.0. The hand-coded oracle (`src/grammars/shell.cyr`) implements the
same boundary so the smoke M1/M2 byte-identical check keeps holding.

## Consequences

### Positive

- `tests/corpus/shell.sh`: `len=${#input}` is `$` `{` `#` `input` `}`
  instead of `$` `{` + a 7-byte comment. A synthetic shapes file
  (`${#v}`, `${p##*/}`, `${y#pre}`, `a#b`, `;#c`, `(# c`, ` #c`) is
  correct and identical through M1 and M2.
- Chunk-invariant: the every-offset two-feed split is clean on the
  shapes file, `tests/corpus/shell.sh` and vidya's
  `module_systems/shell.sh`. With the drain's byte record disabled the
  same split fails at 7 offsets — the mechanism is load-bearing, and
  `fuzz/chunk_invariance.fcyr` now covers it.

### Negative

- Shell token boundaries change wherever a mid-word `#` appears — a
  minor-release change (2.6.0).
- The stream record grows 8 bytes; one more one-shot global between
  the drain and the scanner.

### When to revisit

- Another grammar whose comment marker is word-scoped (Dockerfile's
  `#` is a comment only at line start: `start_after = "\n"` would
  express it) — adopt per grammar, no scanner change needed.
- If a pair rule ever needs the same condition, extend the key to pair
  rules rather than adding a second mechanism. *(Done in 2.10.2, below.)*

## Amendment — pair rules (2.10.2)

An apostrophe in ordinary text opened a string in html, xml, vue, svelte,
yaml and ini: `<p>it's</p>` read everything up to the next `'` as one
string, tags included, with no error token to show it. In those formats a
quote delimits a string only in a few places — after an attribute's `=`,
after a key's `:` — which is the condition this key states.

`start_after` is therefore also valid on `match = "pair"`, with the same
meaning: the pair opens at the start of the input or right after one of
those bytes. Two points are particular to pairs:

- A string right after its declared prefix (`f"…"`, ADR 0027) opens
  whatever the byte before it; the condition is about the token's start,
  and that is the prefix.
- The drain asks the same question when it decides whether a trailing
  token is a pair still open, so both use one function
  (`_ds_pair_opens`). A quote that did not open a string must not make
  the stream wait for its closer.

`compose_region` has had the key since 2.9.9 (ADR 0019), and
`compose_fenced` has it since 2.10.2 (ADR 0016's amendment).

**Who uses it.** On quotes: html, xml, vue, svelte, yaml, ini. On the
backtick of a code span: markdown, mdx. On ruby's `=begin`, which counts
only at a line's start. On line comments, beside shell and cyrius:
dockerfile's and yaml's `#`, scss's `//` (`url(//host)` is no comment; a
second rule takes a `//` glued to a value when a blank follows it, by
`followed_by`, ADR 0027). On powershell's here-strings, which open after a
blank, a line break or one of `([{,;|&+!]`, and after `=` or `:` only when
their line break follows: `curl -F file=@"$path"` ran to the end of the file.

**The set is a measurement, not a guess.** Which bytes may come before a
quote differs by grammar and by quote, and each set was chosen by scoring
candidates against a parser over real files. In html, `'` opens only after
`=`, `(`, `[` and `,`: allowing a blank as well (`rock 'n' roll`, a Rust
lifetime on a documentation page) left 5,688 tags inside a wrong string
over 2,815 files, against 3,036 (1,717 with the entries below). Vue and Svelte put expressions in
attributes (`ok ? 'a' : 'b'`), so theirs allow the blank. Listing `'` as a
byte that continues an identifier was measured too: 132,683 tags.

| Inside a wrong string | files | 2.10.1 | 2.10.2 |
|-----------------------|------:|-------:|-------:|
| html tags             | 2,815 | 449,256 | 1,717 |
| xml tags              | 2,227 | 117,188 | 260 |
| yaml keys             |   928 | 11,417 | 0 |
| ini-family keys       | 1,679 | 2,318 | 51 |

**What it costs.** A string glued to a word opens nothing: `-F','` in a
YAML scalar, `index"0"` in an ALSA file. Its closing quote can then open
one, if the byte before that is in the set.

**The closing partner.** Where that happens often, the quote and its
neighbour are one punctuation token, which opens nothing: `'='` and `", "`
in html and xml, `," ` at the end of quoted speech in html, vue and svelte,
and in yaml and ini a blank, `,`, `:` or `=` in single quotes (`cut -d','`).
Such an entry must not be a separator that stands between two strings of an
embedded language: with `","` listed, one string that is not read in a
script or in JSON costs every string after it.

In html the price would be paid in scripts whose tag has attributes, which
the outer grammar read: it finds about 55 % of the single-quoted strings in
them, against 89 % in 2.10.1. So the usual ones, with a `type` and nothing
else, go to javascript and css since 2.10.2 (ADR 0013). Over 533 distinct
script and style bodies, against acorn and css-tokenizer, 11,560 of 12,723
strings are right (2.10.1: 10,605); in the 419 bodies the new rules take,
4,550 of 4,619 (3,486). What is left to html is a body whose tag has any
other attribute, such as an `id`.
