# 0034 — Reusing streams and tokenbufs; the registry's order is a contract

- **Status:** Accepted (amended 2.10.2: no arena under vyakarana's calls)
- **Date:** 2026-12-24
- **Deciders:** owl 1.5.3 / 1.6.0 (asked, two issues of 2026-10-31) /
  user (accepted via the 2.10.1 work order)
- **Relates to:** [ADR 0017](0017-streaming-api.md) (the stream API),
  [ADR 0031](0031-detect-language-registered.md) (routing by the
  registry), [ADR 0033](0033-incremental-retokenization.md) (documents
  reuse their stream already), `src/tokenize.cyr`, `src/token.cyr`,
  `src/grammar.cyr`; the issues
  [stream buffers never reclaimed](../development/issues/archived/2026-10-31-vyakarana-stream-buffers-never-reclaimed.md)
  and
  [public API for owl's private uses](../development/issues/archived/2026-10-31-vyakarana-public-api-for-owl-private-uses.md)

## Context

Cyrius's default allocator is a bump heap: it frees nothing on its own.
`tokenize_stream_free` therefore gives nothing back, and a stream's
buffers — its input copy, its scratch and staging tokenbufs, and every
smaller copy left behind as each doubled — stay for the life of the
process. A 94,185-byte Rust file costs 1,708,376 bytes per stream, about
18 times its size; 60 of them, 104 MB. A viewer that shows many files in
one process (owl) pays that per file.

owl also depended on two private names. It called `_tokenbuf_reset` to
reuse its output buffer, and its user-grammar overlay relied on the order
in which grammars register, which it had read out of the source.

## Decision

Three additions to the public surface, and one statement about what is
already there.

1. **`tokenize_stream_reset(s, lang)`** starts a new input on an existing
   stream, in any grammar and out of any state, keeping its grown
   buffers. From there it behaves as `tokenize_stream_new(lang)`'s
   stream does. Returns 1; or 0, with the stream left as it was, for an
   unknown grammar or a 0 or freed stream.
2. **`tokenbuf_reset(tb)`** is the private `_tokenbuf_reset`, public: it
   empties the buffer and keeps its capacity. The private name stays as
   an alias, because owl 1.5.3 – 1.6.1 call it.
3. **`grammar_is_bundled(path)`** says whether `grammar_load(path)` reads
   the embedded copy (only the exact string `grammars/<name>.cyml` does)
   or the file.
4. **The registry's order is a contract:** `registry_init()` is
   idempotent; a `registry_add` before `bootstrap_grammars()` is kept;
   bootstrapping appends the bundled grammars after it, once; a name
   finds the first grammar registered with it. So a consumer registers
   its overlay, then bootstraps, and its grammars win by name.

`registry_add(0)` now adds nothing. `registry_add(grammar_load(path))`,
the pattern the consumer guide gives, crashed on the next lookup when the
file did not load.

### Rejected

- **Recycling buffers inside `_free` and `_new`.** It would help a
  consumer that changes nothing, but it needs a list of spare buffers
  that outlives every stream. Since cyrius 6.7.19 a program can route
  `alloc` to an arena (`alloc_push`) and reset it, and the list would
  then hand out memory the arena has taken back. A reset keeps the
  buffers in a handle the consumer owns.
- **The stdlib's freelist (`fl_alloc` / `fl_free`).** It adds modules to
  what every consumer must link, for a cost the reset already removes.

## Consequences

### Positive

- 60 streams of that file: 104,073,888 bytes of heap with a new stream
  each, 3,279,704 with one stream reset between them — all of it taken by
  the first (tests: 0 bytes after it). *(Amended 2.10.2: a stream that is
  fed once and finished now writes its tokens straight into the caller's
  tokenbuf, not through a second one, so a new stream costs about 10
  times its input, not 18. And the first input's buffers serve a later one
  with no more bytes and no more tokens: a smaller file with more tokens
  still grows the token buffers.)*
- owl can drop its last private symbol, and a change that broke its
  overlay fails this project's tests before it reaches owl.

### Negative

- Nothing changes for a consumer until it calls the reset:
  `tokenize_stream_free` still gives nothing back, and says so.
- A reused stream keeps the buffers of its largest input. *(Amended
  2.10.2. This said to let them go by making a stream in an arena and
  dropping the arena. That is unsafe: the scanner's scratch buffers and
  the grammar registry belong to the process, not to a stream, and are
  allocated — or grown — by whichever call first needs them. If that call
  ran inside the arena, the next one after the arena is dropped reads
  freed memory; html, shell and markdown crash. Do not reset or free an
  arena that was pushed while any vyakarana function ran.)*
- A new stream field must be reset too. `fuzz/chunk_invariance.fcyr` runs
  every shape at every split offset on one stream reset out of the state
  the last one left; the tests check that a reset stream's first drain
  commits as much as a new one's, which the fuzz cannot see.

### When to revisit

- A consumer that must drop a large stream's memory: the scratch buffers
  would have to be allocated outside whatever arena is pushed.
- The default allocator learning to free.
