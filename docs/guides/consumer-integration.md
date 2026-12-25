# Consumer integration guide

How to integrate vyakarana into a downstream Cyrius project
(owl, cyim, vidya, or anything else that needs to tokenize
source code).

> **Last updated:** 2026-12-25 (2.10.2)
>
> Audience: implementers writing the *renderer*, *editor*,
> *theme*, or *content pipeline* that sits on top of vyakarana.
> If you're authoring a new grammar, see
> [docs/architecture/overview.md](../architecture/overview.md)
> instead.

---

## What you depend on

vyakarana ships a single concatenated distfile,
`dist/vyakarana.cyr`, that bundles the public API **and the 49
grammars themselves** (inlined as Cyrius string literals — see
[ADR 0014](../adr/0014-embedded-grammar-blobs.md)). Add to your
project's `cyrius.cyml`:

```toml
[deps.vyakarana]
git     = "https://github.com/MacCracken/vyakarana.git"
tag     = "2.10.2"
modules = ["dist/vyakarana.cyr"]
```

`cyrius deps` will fetch the tag and copy the bundle in as
`lib/vyakarana.cyr`. The bundle `include`s the four stdlib modules
it needs (`alloc`, `string`, `vec`, `io`), which the
`dist/vyakarana.deps` sidecar names for `cyrius deps`. Pin to a
tag, not a branch — the bundle changes per release. Moving a 2.x
pin up changes what your renderer shows (tokenization fixes), not
the API; [state.md](../development/state.md)'s Consumers section
records each consumer's pinned tag and whether it builds against
the current bundle.

One adjacent trap, surfaced while cutting 2.3.0 (cyrius 6.5.4):
`cyrius deps` unlinks and re-copies *dep* modules like `lib/vyakarana.cyr` on
every run, but it treated an already-present *stdlib* module of
the same size as satisfied and never refreshed it. So bumping
the vyakarana tag did pick up the new bundle, while bumping
your own `cyrius = "X.Y.Z"` pin silently left `lib/alloc.cyr`
and friends at their old vintage — vyakarana's own tree ran on
a 6.0.x-vintage `lib/` from 2.2.2 until that cut caught it.
By cyrius 6.6.20 a plain `cyrius deps` refreshes a stale `lib/`
(CHANGELOG 2.4.3; re-checked at 6.7.24). On an older pin,
re-vendor with `rm -rf lib && cyrius deps`.

> **1.11.0 and earlier are broken.** Through 1.11.0 the bundle
> tried to read `grammars/<name>.cyml` from disk at runtime, but
> `cyrius deps` only vendors the bundle file. Pin **1.11.1 or
> later** for a working integration. Older tags will silently
> register zero grammars and return empty tokenbufs.
>
> **1.x → 2.x is a breaking change.** The synchronous
> `tokenize_source(src, lang)` entry was removed in 2.0.0 in
> favor of the streaming primitive. See
> [ADR 0017](../adr/0017-streaming-api.md) for the design and
> migration recipe. 1.x consumers can stay pinned to 1.13.3
> indefinitely; 2.x consumers update one function call.

## What you get

Once the dep resolves, your project has access to:

### Public API surface

```cyrius
# Streaming tokenizer (2.0+). Push chunks of bytes; drain
# tokens. Replaces the 1.x `tokenize_source` synchronous entry.
# See ADR 0017 for the design and migration recipe.
fn tokenize_stream_new(lang)            -> stream_handle  # 0 if grammar unknown
fn tokenize_stream_feed(s, chunk, n)    -> i64            # VYK_OK / VYK_ERR_*
fn tokenize_stream_drain(s, out_tb)     -> i64            # tokens appended this call
fn tokenize_stream_finish(s, out_tb)    -> i64            # final drain
fn tokenize_stream_reset(s, lang)       -> i64            # 2.10.1+; a new input on the same buffers:
                                                          # 1, or 0 if grammar unknown or `s` freed
fn tokenize_stream_free(s)                                # ends the stream; gives no memory back

# Pull adapter (2.0.2+). Iterator over the same stream;
# pass 0 as out_tb to drain/finish to route into the
# stream's internal staging tokenbuf, then walk it via
# tokenize_stream_next. On long-running streams call
# _discard_consumed periodically — the staging grows
# monotonically otherwise.
fn tokenize_stream_next(s)              -> i64            # 1 advanced, 0 exhausted
fn tokenize_stream_kind(s)              -> i64            # current token's kind
fn tokenize_stream_start(s)             -> i64            # current token's start
fn tokenize_stream_len(s)               -> i64            # current token's len
fn tokenize_stream_discard_consumed(s)  -> i64            # 2.1.4+; tokens dropped

# Documents (2.9.11+): incremental retokenization for editors.
# Keeps a text's tokens; an edit re-tokenizes only what it can
# affect, and the result is always the edited text's tokens from
# scratch. See "Editing" below and ADR 0033.
fn tokenize_doc_new(lang)               -> doc            # 0 if grammar unknown
fn tokenize_doc_set(d, src, n)          -> i64            # token count, or VYK_ERR_OVERFLOW: then the document is empty until the next set
fn tokenize_doc_edit(d, src, n, at, removed, inserted) -> i64   # same
fn tokenize_doc_tokens(d)               -> tokenbuf       # the document's tokens
fn tokenize_doc_changed_first(d)        -> i64            # first changed token index
fn tokenize_doc_changed_old(d)          -> i64            # old tokens it replaced
fn tokenize_doc_changed_new(d)          -> i64            # new tokens in their place
fn tokenize_doc_free(d)

fn has_grammar(name) -> i64                # 1 if known, 0 otherwise
fn list_languages_into(out_vec) -> i64     # populates a vec of cstr names
fn bootstrap_grammars()                    # explicit load (see Lazy loading)

# Your own grammars (see "Routing your own grammars" below).
fn grammar_load(path)           -> grammar  # parse a .cyml; 0 if invalid
fn grammar_is_bundled(path)     -> i64      # 2.10.1+; 1 if grammar_load reads the embedded copy, not the file
fn registry_init()              -> vec      # the registry; idempotent
fn registry_add(g)                          # register it (first wins a name); 0 is ignored
fn registry_find_by_name(name)  -> grammar  # 0 if not registered

# Language detection (1.11.2+). All four return a language
# name (cstr) suitable for tokenize_stream_new, or 0 if no match.
fn detect_language(path) -> cstr                    # extension + basename suffix match
fn detect_language_from_content(src, src_len) -> cstr   # BOM/shebang/signature sniff
fn detect_language_combined(path, src, src_len) -> cstr # path first, content fallback + asm flavour vote
# 2.9.8+: routes by the REGISTRY's declared extensions / filenames /
# shebangs, so grammars you registered route too; src may be 0.
fn detect_language_registered(path, src, src_len) -> cstr

# LSP semantic-tokens bridge (1.11.0+). Maps LSP's standard
# token-type taxonomy onto vyakarana's 10 TK_* kinds.
fn lsp_kind_from_token_type(name) -> i64       # by name (one of LSP's 23 standard types)
fn lsp_kind_from_standard_index(idx) -> i64    # by integer index in LSP 3.17 legend
```

These, the tokenbuf functions and the kind helpers below are the
**stable** entry points. Their names and arg order do not change
across the 2.x line — see
[docs/architecture/overview.md](../architecture/overview.md)
"Frozen public contracts." The header of `src/tokenize.cyr` is
the authoritative list.

### Routing your own grammars

A grammar you load and register — `registry_add(grammar_load(path))`,
as owl's user overlay and cyim's loader do — declares its routes in its
`[grammar]` table: `extensions = [".foo"]`, `filenames = ["Foofile"]`,
`shebangs = ["foo"]` (ADR 0025). `detect_language_registered(path, src,
src_len)` routes by those declarations across the whole registry, so you
need no routing table of your own ([ADR 0031](../adr/0031-detect-language-registered.md)):

- the longest declared extension the path ends with, case-sensitive;
- else a declared filename (`Foofile`, `ci/app.Foofile`, `Foofile.dev`);
- else, when `src` is given, the `#!` line's interpreter (after `env`,
  its options with their arguments, and `NAME=value` words), prefix-matched against declared shebangs.

Ties go to the **first registered** grammar, as name lookup does. The
function bootstraps the bundled grammars itself, as `has_grammar` does.

### Overriding a bundled grammar

Register yours first, then bootstrap:

```cyrius
registry_add(grammar_load("/home/u/.config/app/grammars/rust.cyml"));
bootstrap_grammars();      # appends the bundled 49; yours is found first
```

Four properties make that work, and are a contract since 2.10.1
([ADR 0034](../adr/0034-reusing-streams-and-registry-order.md)):

- `registry_init()` is idempotent;
- a `registry_add()` before `bootstrap_grammars()` is kept;
- `bootstrap_grammars()` appends the bundled grammars after whatever is
  registered, once;
- a name finds the **first** grammar registered with it.

There is no need to touch `_grammars_bootstrapped` or to load the bundled
grammars from disk. A file that does not load is skipped
(`registry_add(0)` adds nothing; through 2.10.0 it crashed the next
lookup), and `grammar_load` prints no message for it, so tell your user when
it returns 0. It returns 0 for a file with a syntax error or a rule that
cannot work; keys and sections it does not know, and everything after a
`---` line up to the next header, are ignored. `list_languages_into` lists an overridden name twice.

`grammar_load` reads the embedded copy for the exact string
`grammars/<name>.cyml` of a bundled grammar, and the file for any other
path. `grammar_is_bundled(path)` tells you which.

The compiled three stay pure and know only the bundled grammars; they
also carry what declarations cannot say — the `.s` / `.S`, `.asm` and
`.nasm` content votes and the `<?xml` signature sniff
(`detect_language_combined`). For the bundled grammars the two paths
agree on every declared route, and differ by design wherever content
decides:

- the asm votes: `detect_language_combined` reads the content of a
  `.s` / `.S` (AArch64 code goes to `asm_aarch64`) and of an `.asm` /
  `.nasm` (GNU as goes to the asm grammars), where
  `detect_language_registered` takes the declaration — `asm_x86_64`,
  registered first, for `.s` / `.S`, and `nasm` for `.asm` / `.nasm`;
- the signature sniff: an extensionless file starting `<?xml` is `xml`
  through `detect_language_combined` and unrouted through
  `detect_language_registered`;
- a declared shebang is a plain prefix (`#!/usr/bin/shellcheck` routes
  to shell), where the compiled sniff bounds `sh` to three bytes.

### Tokenbuf accessors

```cyrius
fn tokenbuf_new()        -> tokenbuf  # 0 if the allocation failed
fn tokenbuf_push(tb, kind, start, len)  # used by the scanner; yours to call too
fn tokenbuf_reset(tb)                   # 2.10.1+; empty it, keep its capacity
fn tokenbuf_count(tb) -> i64
fn tokenbuf_kind(tb, i)  -> i64    # one of TK_* (see src/token.cyr)
fn tokenbuf_start(tb, i) -> i64    # byte offset into your `src`
fn tokenbuf_len(tb, i)   -> i64    # byte length
```

`tokenbuf` is opaque — treat it as a handle. The accessors are
zero-allocation and inline-friendly per
[ADR 0002](../adr/0002-token-storage-layout.md).

### Token-kind constants

```cyrius
var TK_IDENT        = 0;
var TK_KEYWORD      = 1;
var TK_STRING       = 2;
var TK_NUMBER       = 3;
var TK_COMMENT      = 4;
var TK_OPERATOR     = 5;
var TK_PUNCTUATION  = 6;
var TK_WHITESPACE   = 7;
var TK_PREPROCESSOR = 8;
var TK_ERROR        = 9;
var TK_COUNT        = 10;
fn kind_name(k)     -> cstr;       # "ident" / "keyword" / ...
fn kind_is_valid(k) -> i64;        # 1 for 0 .. TK_COUNT - 1
```

The integer values, the string names, and the count of 10 are
all stable across 1.x and 2.x — the 2.0.0 break was the entry
point only, and the palette hasn't moved since. See
[architecture note 004](../architecture/004-theme-palette-contract.md).

## How to render

Drive the streaming primitive (push bytes, drain tokens), then
walk the resulting tokenbuf. For each token, slice
`src[start..start+len]` and apply your renderer's mapping for
that kind. Pseudocode:

```cyrius
var s = tokenize_stream_new("rust");
if (s == 0) { return 0; }      # unknown grammar
var tb = tokenbuf_new();
tokenize_stream_feed(s, src, strlen(src));
tokenize_stream_finish(s, tb);
tokenize_stream_free(s);

var n = tokenbuf_count(tb);
var i = 0;
while (i < n) {
    var k = tokenbuf_kind(tb, i);
    var s = tokenbuf_start(tb, i);
    var l = tokenbuf_len(tb, i);

    # Look up the colour / style for this kind name.
    var style = your_theme_lookup(kind_name(k));

    # Emit the styled bytes.
    your_renderer_write_styled(style, src + s, l);

    i = i + 1;
}
```

Or with the **pull adapter** (2.0.2+) — same end result, no
intermediate tokenbuf to manage:

```cyrius
var s = tokenize_stream_new("rust");
if (s == 0) { return 0; }      # unknown grammar
tokenize_stream_feed(s, src, strlen(src));
tokenize_stream_finish(s, 0);   # 0 = drain into internal staging

while (tokenize_stream_next(s) == 1) {
    var k = tokenize_stream_kind(s);
    var p = tokenize_stream_start(s);
    var l = tokenize_stream_len(s);

    var style = your_theme_lookup(kind_name(k));
    your_renderer_write_styled(style, src + p, l);
}
tokenize_stream_free(s);
```

For interleaved feed + iterate (the actual streaming use case),
call `_next` in a loop between feeds — drain refills the
staging incrementally, `_next` returns 0 when no more tokens
are available right now, and you continue feeding.
`tokenize_stream_discard_consumed` drops the current token along with
those before it: read it first, for after the call `_kind`, `_start` and
`_len` return 0 until the next `_next`.

### Many inputs in one process

Cyrius's default allocator frees nothing on its own, so neither does
`tokenize_stream_free`: a new stream for each file leaves about 10 times
the file's size on the heap every time (a 96 KB Rust file, 0.9 MB). Keep
one stream and one tokenbuf, and reset them between inputs (2.10.1,
[ADR 0034](../adr/0034-reusing-streams-and-registry-order.md)):

```cyrius
var s = 0;
var tb = tokenbuf_new();
# ... for each file:
if (s == 0) { s = tokenize_stream_new(lang); }
else { if (tokenize_stream_reset(s, lang) == 0) { return 0; } }   # unknown grammar
if (s == 0) { return 0; }                                         # unknown grammar
tokenbuf_reset(tb);
tokenize_stream_feed(s, src, n);
tokenize_stream_finish(s, tb);
```

A reset works from any state, finished or not, and into any grammar.
After it the stream behaves as a new one, and the heap grows only when an
input has more bytes, or more tokens, than every one before it. A document
(below) already reuses its buffers across `tokenize_doc_set`.

Do not try to win the memory back with an arena. The scanner's scratch
buffers and the grammar registry live as long as the process, and
whichever call first needs one allocates it from the allocator in force at
that moment: reset or free an arena that was pushed (`alloc_push`) while
any vyakarana function ran, and a later call reads freed memory.

### The theme contract

Themes index the palette by **kind name string** (the value of
`kind_name(k)`), not by integer. This is a deliberate
indirection: it means a theme that's been written and tested
against one project's vyakarana version will keep working when
the integer values shuffle (they won't, but the indirection
removes the temptation).

The contract is documented in
[architecture note 004](../architecture/004-theme-palette-contract.md).

vyk's own themes (`src/theme.cyr`, `vyk --theme=default`) key by the
`TK_*` values internally, since they ship in the same binary; owl's
`src/theme.cyr` is the reference reader that keys by `kind_name`.

### Zero-copy

The `(start, len)` pair indexes into the **caller's** source —
offsets from the first byte fed to the stream. `tokenize_stream_feed`
copies each chunk into the stream's own rolling buffer to scan it
([ADR 0017](../adr/0017-streaming-api.md)), but no token points
there: slice your own bytes to render, and don't free `src` until
you're done reading the tokens.

## Editing

A live editor keeps one document per buffer. Give it the whole
text once; after each change, give it the whole edited text and
where the change was. It re-tokenizes from the last checkpoint
(every `VYK_DOC_INTERVAL`, 4096 bytes) before the edit to the
first one after it whose state matches, and keeps the rest:

```cyrius
var d = tokenize_doc_new("rust");
tokenize_doc_set(d, text, len);
# ... the user replaced `removed` bytes at `at` with `inserted` new
# ones; `text` / `len` now hold the edited buffer:
tokenize_doc_edit(d, text, len, at, removed, inserted);
var tb = tokenize_doc_tokens(d);           # all tokens, edited text
var first = tokenize_doc_changed_first(d); # repaint tokens
var nnew = tokenize_doc_changed_new(d);    #   [first, first + nnew)
tokenize_doc_free(d);
```

- The tokens always equal tokenizing the edited text from scratch
  — including tokens before the edit that it changed (a heredoc
  terminator typed far below its opener).
- Bytes outside the edit must be unchanged; only the lengths are
  checked. A description the lengths cannot match tokenizes the
  whole text.
- The text must be contiguous for the call, and the document does
  not keep it.
- A text whose stream passes a hold's bound (a heredoc group over
  1 MiB; a fence awaiting its closer, a one-token compose body or an
  inline literal over 8 MiB) is tokenized in one feed on each set and
  edit, so the result still equals tokenizing from scratch, at the
  cost of the whole text (2.9.12) — for a text of up to
  `VYK_STREAM_CAP` (16 MiB); past that the streamed tokens stand.
- A one-byte edit costs about one interval re-scanned either side
  (about 1.6 ms on average, 2.5 ms at most, on a 937 KB C file,
  against 226 ms for the whole file). Moving the tokens after the
  edit is linear in their number: an insert at the start of that
  file costs 4.9 ms. An edit that changes the rest of the text, such
  as an opened comment, re-scans the rest.

## Lazy loading

Grammars are loaded the first time `tokenize_stream_new`,
`has_grammar`, `detect_language_registered` or `tokenize_doc_new` is
called. `list_languages_into` does not load them: before that it lists
only what you registered yourself. If your renderer
wants to pre-load the registry at startup (e.g., to validate
that `--language=foo` will work later), call:

```cyrius
bootstrap_grammars();        # loads all 49 bundled grammars
```

Then `has_grammar("foo")` and `list_languages_into(vec)` give
you the registry contents.

## Error handling

`tokenize_stream_new` returns `0` if the language name doesn't
match any registered grammar. Check before feeding.

```cyrius
var s = tokenize_stream_new("unknown-lang");
if (s == 0) {
    # No grammar matched. Render `src` as plain text.
    your_renderer_write_plain(src, strlen(src));
    return 0;
}
```

`tokenize_stream_feed` returns:
- `VYK_OK` (0) — bytes accepted.
- `VYK_ERR_OVERFLOW` (-1) — memory was refused, the chunk was a null
  pointer with a length, or the buffer cap (`VYK_STREAM_CAP`,
  16 MiB) would be exceeded. A feed only appends; the rolling
  buffer (2.0.1) compacts on drain. So when you drain (or `_next`)
  between feeds, this bounds the longest *in-progress* span — one
  block comment, string, or held fence — not the total bytes you
  feed; feed without draining and it caps the total input. Total input is capped at
  4 GiB per stream (`VYK_OFFSET_CAP`, 2.3.4,
  [ADR 0021](../adr/0021-token-span-width-ceiling.md)): past it
  `feed` returns this code rather than wrap token offsets. A
  still-open heredoc group is held for at most
  `VYK_HEREDOC_HOLD_MAX` (1 MiB) before its bytes commit
  ([ADR 0028](../adr/0028-streaming-holds-watches-groups.md);
  state.md has the exact bounds). A still-open `<style>`, `<script>`,
  cyml or MDX body with an inner grammar is not held: it streams as
  that grammar's own, so its live buffer is the inner grammar's (2.9.10,
  [ADR 0032](../adr/0032-resumable-compose-regions.md)). A markdown
  fence, tagged or not, is held until its closer arrives (2.9.12), as
  is a body that is a single token — each for at most
  `VYK_COMPOSE_HOLD_MAX` (8 MiB).
- `VYK_ERR_FINISHED` (-2) — `tokenize_stream_finish` already
  ran on this stream; `tokenize_stream_reset` it for new input.

Per the **coverage invariant** ([architecture note
001](../architecture/001-coverage-invariant.md)),
`tokenize_stream_finish` produces a tokenbuf where every byte
fed into the stream is accounted for in exactly one token.
There is no partial-tokenization state to worry about. `error`
tokens (`TK_ERROR`) cover bytes the
grammar couldn't classify but the buffer is still complete.

## Corpus / sample sync

If you're shipping reference samples that vyakarana might want
to use as test corpora, see
[ADR 0001](../adr/0001-corpus-sync-policy.md) (snapshot policy)
and [ADR 0006](../adr/0006-standin-corpus-policy.md) (stand-in
policy). The short version: vyakarana's `tests/corpus/` holds
checked-in snapshots of vidya samples (where vidya has them)
and hand-rolled stand-ins (where vidya doesn't yet). Adding a
sample to vidya doesn't auto-flow into vyakarana — there's a
manual re-sync step.

## Performance expectations

- Whole-buffer tokenization is linear in input bytes. *(Through
  2.5.1 this line said "No O(n²) paths" without qualification. It
  was false: a compose opener with no closer — `<style>` with no
  `</style>`, a stray fence — re-scanned to EOF per opener, and 1 MiB
  of them ran past 300 s. 2.5.2 makes those paths linear.)* The
  **streaming** drain's quadratic cases — a very long comment,
  identifier, whitespace or digit run, or a long fence or `<style>`
  body, fed in small chunks — are linear since 2.8.0
  ([ADR 0028](../adr/0028-streaming-holds-watches-groups.md)). Since
  2.9.10 a long, still-open compose region streams too: a `<style>`,
  `<script>`, cyml or MDX body commits as its inner grammar settles it,
  before its end marker arrives
  ([ADR 0032](../adr/0032-resumable-compose-regions.md)). A markdown
  fence, tagged or not, waits for its closer (2.9.12; state.md, Known
  limits).
- `tokenbuf` allocates by doubling, not per-token (ADR 0002).
  For an N-byte input expect ≤ log₂(N) allocations.
- Public API has no syscalls beyond what your project's stdlib
  already pulls in.
- The streaming API shipped in **2.0.0**, the rolling buffer
  and per-feed drainage in 2.0.1, the pull adapter in 2.0.2 —
  nothing has to materialize the whole file eagerly any more.
  Feed in chunks, drain as you go, and the *source-side*
  footprint tracks your chunk size plus the longest
  in-progress span rather than the input size.
- The *token* side is yours to bound. A caller-owned tokenbuf
  keeps every token ever drained into it, and the pull
  adapter's staging grows monotonically until you call
  `tokenize_stream_discard_consumed(s)` (2.1.4+). On a 100 MB
  input that's O(total tokens) of live memory unless you
  iterate with the pull adapter and discard periodically — do
  that and 100 MB+ files are a loop, not a problem.

## Cross-repo coordination

If you're building a renderer in tandem with vyakarana
development, the project tracks consumer-side coordination in
[docs/development/state.md](../development/state.md)'s
"Consumers" section. The consumers that actually declare
`[deps.vyakarana]` are owl, cyim, and vidya; they should expect
their pinned tag to be valid for the entire 2.x line — public
API doesn't break across minors.

## Reporting issues

Bugs that affect the public API (wrong token kinds, coverage
violations, segfaults on adversarial input): file a security
advisory per `SECURITY.md`. Bugs in a specific grammar's
tokenization: file via the project's normal issue tracker. The
distinction matters because the API contract is much more
load-bearing than any one grammar's classification choices.
