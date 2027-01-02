# Changelog

Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [2.12.0] — 2027-01-02

**Rattle and AnTT, the 51st and 52nd grammars:** a verified, Rust-like language,
and the proof language that its contracts are written in. No other language's
tokens change, but for a markdown fence tagged `rattle` or `antt`, which was one
string and is read as that language. No token kind, `Token` layout or public
function changes. The Cyrius pin stays at 6.7.24.

Gates: 3060/3060 tests; fuzz 8/8; smoke OK; lint+fmt exit 0; `cyrius distlib
--check` clean. The shipped DCE build of `vyk` 267,640 → 275,152 bytes (3,952 of
them padding), the default build 359,424 → 362,840; `dist/vyakarana.cyr`
521,461 → 526,298. The audit sweeps are clean: 1,500 `.rt` and 1,500 `.antt`
files covered, 1,797 streaming runs over 599 of them and 174 over the fixed set,
47,900 mutants, 0 failures. `scripts/audit/ab-sweep.sh` over 2,245 real files,
2.11.0 → 2.12.0: 121 differ, the 60 `.rt` and 60 `.antt` files, which had no
grammar, and one markdown file with a `rattle` fence.

### Added

- **rattle** — [Rattle](https://github.com/anthropics/rattle), the verified,
  Rust-like language, as its compiler's lexer reads it; the
  [continuation](https://github.com/rattle-foundation/rattle) of that
  repository takes the same tokens. Contract clauses (`requires`, `ensures`,
  `ghost`, `total_if` …) are keywords, and the AnTT text between a clause's
  braces is read by the same grammar: its `--` and `{- … -}` comments, `λ`,
  `elim` and `record`, with symbols such as `≡` and `×` as identifiers. A raw
  name (`r#type`) is one identifier, `t.0.1` two field reads. A word that is a
  keyword in one place only is one here when Rattle code outside the compiler
  uses it as such more often than as a name (the grammar's header lists them).
  Checked token by token against a port of that lexer over the 9,792 `.rt`
  files of the two repositories: no error token, and 9 files with a token
  boundary of their own: 5 that the compiler's tests expect it to refuse, 2
  with a name glued to a `⦃`, one nested comment, and one projection after a
  name that ends in `-1`.
- **antt** — AnTT, as its own lexer reads it. A name is any run of characters
  but blanks and a few brackets, so `zero-add`, `c'`, `◌+◌` and `x=y` are one
  identifier each, and a sign (`:`, `=`, `→`) is an operator only where it
  stands alone: the first grammar with a `words` rule of another kind than
  keyword. Library symbols such as `≡` and `+`, which are names to AnTT, are
  operators too where they are common. Checked against a port of that lexer over
  8,446 files: 2 differ, each at a nested comment; `⦃` and `⦄` join the name
  beside them, a name that starts with a digit splits after it, and a byte
  literal (`b'a'`) is an identifier, by design. All 40,547 `.antt` files of the
  two repositories give no error token, but for one that is over `vyk`'s 1 MiB
  (in both) and is not read.
- `.rt` routes to rattle and `.antt` to antt. Neither has a shebang: a `.rt`
  file may not start with one.
- Corpora: `tests/corpus/concept.rt` and `concept.antt`, stand-ins (ADR 0006).

## [2.11.0] — 2026-12-31

**Blood, the 50th grammar, and a review of every word list against its
language's current release.** Nine grammars gain words or an operator. The
Cyrius pin stays at 6.7.24, and the cyrius grammar with it. No token kind,
`Token` layout or public function changes.

Gates: 2983/2983 tests; fuzz 8/8; smoke OK; lint+fmt exit 0; `cyrius distlib
--check` clean. `scripts/audit/ab-sweep.sh` over 3,700 real files, 2.10.2 →
2.11.0: 154 differ, all in the grammars below, none with more error tokens or
a longer largest token. The shipped DCE build of `vyk` 264,976 → 267,640
bytes, the default build 356,760 → 359,424; `dist/vyakarana.cyr` 517,858 →
521,461.

### Added

- **blood** — [Blood](https://github.com/anomalyco/blood), as its compiler's
  lexer reads it at 0.0.25, the version vidya pins. Attributes (`@derive`),
  definition pins (`@#3fa9`), quote holes (`$name`) and raw identifiers
  (`r#test`) are one identifier each; `r#"…"#`, `b"…"`, `c"…"` and `"""…"""`
  one string; `1.2_f64` and `0xffu8` one number. Its contextual words are
  keywords where Blood's own code uses them as such more often than as names.
  Checked token by token against a port of that lexer: no difference over
  vidya's 44 samples. Over 1,739 files of Blood's repository, 74 differ, each
  at a quote inside a `${…}` hole (a known limit, as in javascript); none has
  an error token.
- `.blood` and a `blood` shebang route to it.
- Corpus: `tests/corpus/blood.blood`, vidya's `syscalls_and_abi` sample.

### Changed — words and operators

Every list with a published keyword table was compared with it. A contextual
word is a keyword where real code uses it as one more often than as a name.

- **haskell:** `qualified`, `as`, `hiding`, `forall`, `stock`, `anyclass`,
  `via`.
- **crystal:** `for` (`{% for x in xs %}`), `alignof`, `instance_alignof`.
- **julia:** `public`. **ocaml:** `effect` (5.3).
- **powershell:** `dynamicparam`, `static`.
- **css, scss:** `@font-palette-values`, `@position-try`,
  `@view-transition`, `revert-layer`.
- **llvm_ir:** the 44 attributes of LLVM 23.1 that were missing, and
  `ptrtoaddr`.
- **cpp:** `^^`, C++26's reflection operator, is one token.
- **Still identifiers,** and now said so in each header: `using` (javascript,
  typescript), `lazy` (python), `extension` (csharp), `export` and `local`
  (protobuf), `outer` (julia), `verbatim` (crystal), `hidden` and `clean`
  (powershell).
- toml's header names a new limit: a local time without its seconds
  (`07:32`, TOML 1.1) is a number, `:` and a number.

### Documentation

- `tests/corpus/README.md`: vidya moved its samples to
  `content/compilers/lexing_and_parsing/`; the re-sync commands follow. They
  report 14 snapshots as different from vidya 3.0.1's; none is re-synced here.

## [2.10.2] — 2026-12-25

**A P(-1) pass: audit, repairs, hardening, refactor.** Nine independent
auditors read the whole tree and reported 137 defects, each reproduced on
2.10.1; the repairs were merged, reviewed again, and that review's
findings repaired too; then fourteen areas were each attacked once more, and
89 further findings repaired or written down
([report](docs/audit/2026-12-24-2.10.2-hardening-audit.md)). No token
kind, `Token` layout or public function changes.

**Tokens change** in 45 of the 49 grammars, and in the other four (go,
graphql, json, toml) for a byte order mark or a form feed; every change is
listed below.
The one that matters most: an apostrophe or a stray quote in ordinary text
no longer opens a string that swallows what follows. Nothing showed it but
the colours, since a string is not an error. Counted over real files
against a parser of each format:

| Swallowed by a wrong string | files | 2.10.1 | 2.10.2 |
|-----------------------------|------:|-------:|-------:|
| html: tags                  | 2,815 | 449,256 | 1,717 |
| xml: tags                   | 2,227 | 117,188 | 260 |
| yaml: keys                  |   928 | 11,417 | 0 |
| ini, conf, properties: keys | 1,679 | 2,318 | 51 |
| markdown: bytes of prose    | 1,495 | 1,160,036 | 10,349 |

Gates: 2910/2910 tests; fuzz 8/8, also under `--poison=ab` and `--bounds`;
smoke OK; lint+fmt exit 0; `cyrius distlib --check` clean. owl, cyim and
vidya build and pass their tests against the bundle. `scripts/audit/ab-sweep.sh`
over 5,698 real files, 2.10.1 → 2.10.2: 1,095 differ, no file has more error
tokens than before, 3,420 fewer in all, and 12 files that exited 1 now exit
0. The shipped DCE build of `vyk` 244,208 → 264,976 bytes, the default build
331,848 → 356,760; `dist/vyakarana.cyr` 479,050 → 517,858.

### Fixed — quotes and comments that swallowed what follows

- **html, xml, vue, svelte, yaml, ini.** `<p>it's</p>`, `name: It's`,
  `size = 5" disk`: a quote opens a string only where one can start —
  after `=`, a blank, a bracket or a comma, each grammar with its own set —
  and is punctuation elsewhere. In html and xml a single quote after a
  blank opens none, so `rock 'n' roll` is text; and so are xml's
  single-quoted DTD literals, which used to be strings. Where a quote that
  opens nothing often has a partner, the partner opens nothing either:
  `<span>'='</span>`, quoted dialogue that ends in a comma, and in yaml and
  ini a blank, `,`, `:` or `=` in single quotes (`cut -d','`), each one
  punctuation token.
- **html: `<script type="text/javascript">`, `<script type="module">` and
  `<style type="text/css">`**, in either kind of quotes, hand their bodies to
  javascript and css, as `<script>` and `<style>` do; the whole tag is one
  punctuation token. Through 2.10.1 html read those bodies itself: no
  keywords, no comments, and a wrong string that ran past the end of a
  quarter of the scripts. Of the strings in 533 real bodies whose tag has an
  attribute, 11,560 of 12,723 are right, 10,605 before. With any other
  attribute the body is still html's, and there fewer single-quoted strings
  are found than in 2.10.1 (ADR 0013, 0022).
- **markdown, mdx.** A stray backtick, a multi-backtick span, or a "```"
  quoted in a sentence turned prose into code and code into prose to the
  end of the file. A backtick opens a span only after a blank or opening
  punctuation, a fence opens only after a line break, a blank or `>`, and
  a backtick fence's info line holds no backtick. A fence of four or five
  backticks closes at a run of as many, so it can show a three-backtick one.
- **Comments that were none.** A `#` inside a word in yaml
  (`http://x/#top`) and dockerfile (`${v#x}`), `//` inside scss's
  `url(//…)`, haskell operators that begin with `--` (`-->`), ruby's
  `=begin` / `=end` in mid-line, and lean's `#` in `#v[1, 2]` or `#s` (a `#`
  command is a preprocessor line in the first column only).
- **Strings that closed early or were not read as strings:** shell
  `$'it\'s'`; an escaped quote in python's and julia's `"""` strings; java
  text blocks, kotlin raw strings and C# raw strings on several lines;
  PostgreSQL's `E'…'`; terraform heredocs, whose bodies were code with
  error tokens; powershell here-strings, which open only where a word starts
  (`user@"$h"` opens none); ocaml `{|…|}`; swift `#/…/#` where an expression
  can start, and `#"""#`, which ran to the end of the file; llvm_ir strings
  that end in a backslash.
- **Escaped quotes outside strings** open none in makefile and dockerfile
  (`\"`), css and scss selectors, elixir's character codes (`?"`) and the GNU
  assembler's (`$'"`).
- **A `#` in the first column** of an AArch64 `.s` file starts a comment,
  unless a letter follows it (`#define`). llvm_ir has `/* … */` comments.
- **Valid code that had error tokens:** elixir's `\\` defaults, cyrius's
  `?` and `@unsafe`, openqasm's `$0`, `#dim` and `#pragma`, a protobuf type
  URL, nix's `|>`, ocaml's `{|…|}`, LuaJIT's operators in lua (`!=`, `&&`,
  `+=`; ADR 0020 amended), and a first `#!` line in kotlin and typescript.

### Fixed — words, operators and numbers

Each list is now the language's own, checked against its compiler,
reference lexer or manual. Every declared entry can match, which a test
holds for all 49 grammars.

- **Keywords, new:** c (C11 and C23: `bool`, `nullptr`, `constexpr`,
  `_Atomic`, …), cpp (`public`, `private`, `protected`, `asm`, `final`,
  `override`, `contract_assert`), csharp (`event`, `get`, `set`, `init`, `and`, `or`, `not`,
  `notnull`), kotlin (`inner`, `init`, `constructor`), typescript (`keyof`,
  `is`, `asserts`, `satisfies`, `override`, `constructor`, `debugger`,
  `with`), javascript (the last two), swift (nine,
  `macro`, `sending` and `willSet` among them), cyrius (27: `elif`, `const`,
  `defer`, `match`, `loop`, …), php (`exit`, `die`, `eval`, the magic
  constants, and `TRUE`, `FALSE`, `NULL`, `AND`, `OR`, `XOR`), lua (`global`), elixir (`try`,
  `reraise`, `defdelegate`, `defguardp`, `defoverridable`), ruby's
  `defined?`, crystal, ocaml, lean, sql (`ADD`, `COLUMN`, `RETURNING`, …),
  protobuf (`inf`, `nan`), llvm_ir's flags and attributes, openqasm,
  yaml's `True` / `NULL` forms, scss's `!default` and `!global`.
- **No longer keywords:** zig's `async` and `await`, julia's and crystal's
  `and` / `or` / `not`, php's `this` and `not`, swift's `module`, cpp's
  `module` and `restrict`: none is one in its language, but for cpp's
  `module`, a contextual word that real code uses as a name.
- **Operators that came out in pieces** are one token: `...`, `::`, `##`,
  `>>>=`, `<<=`, `|=`, `->>`, `..<` and the like, in over twenty grammars.
- **powershell parameters.** `-include` was `-in` and `clude`, `-force`
  `-f` and `orce`: an operator that ends in a letter matches only where
  the word ends. That holds for a consumer's grammars too.
- **Names:** `max-age` in ini files is one identifier, as are primed ocaml
  names and llvm_ir's `%lpad.split-lp`.
- **Numbers:** C23's `1'000`, `1_000` in cyml and openqasm, `0b1010` in c,
  haskell and the GNU assembler grammars, php's `0o17`, protobuf's `.5`
  and `1.`.
- **Cyrius directives:** `#assert`, `#regalloc`, `#alloc`, `#bounds`,
  `#pe_import`, `#ref` and `#endplat` are preprocessor lines; `#elseif` is
  a comment, as the compiler reads it.

### Fixed — detection

- **AArch64 assembly.** The vote between the two GNU assembler grammars
  missed code indented with tabs: 564 of 672 AArch64 files went to the
  right one, now 668; x86, 854 → 864 of 864. It takes 43 µs a file, not
  750 (ADR 0015).
- **`env` lines.** `#!/usr/bin/env -S DEBUG=1 python3` and `env -u NAME
  python3` were not detected, or detected as another language;
  `--split-string=CMD` is the long form of `-S`.
- **`.asm` files.** NASM local labels with a digit or `_` (`.next_1:`), `struc`
  fields without a colon, and MASM files (`.model`, `.code`) went to the GNU
  grammars, so their `;` comments were code. They go to `nasm`.
- **New routes:** `.mts`, `.cts` (typescript), `.pyi`, `.pyw` (python),
  `.zon` (zig), `.rake`, `.gemspec`, `.podspec`, `Rakefile`, `Gemfile`,
  `Podfile`, `Vagrantfile` (ruby) and the interpreter `kotlin`. The
  extensions are code-fence tags as well. `Gemfile.lock` is not Ruby.

### Fixed — the scanner, streams and documents

- **Ruby and PHP heredocs after `((`.** `f((a + b), <<~EOS)` was read as an
  arithmetic shift, so the body came back as code. Only shell has `((`
  arithmetic now.
- **A shell opener line continued with `\`.** After `cat <<EOF \` the
  continued command line was read as the heredoc's body.
- **Form feed and vertical tab** are whitespace, as in C. Each was an
  `error` token, so a GNU source file with page breaks made `vyk` exit 1.
- **A UTF-8 byte order mark** is one 3-byte whitespace token, and what
  follows it still counts as the start of the input. It was part of the
  first word, so `using` in a C# file saved with one was an identifier; in
  JSON and TOML it was three `error` tokens.
- **A stream could differ from one feed** in eight more ways, all found by
  streaming generated consumer grammars. The first reached C and C++, the
  others need a consumer's own grammar: a char literal or longer opener
  behind a string prefix cut mid-way (`L'\U0001F600'`), a heredoc start cut
  mid-way, a line rule's token that happens to end like a pair's, a fence
  left open on a heredoc's opener line, a raw string prefix before a
  delimiter other than `"`, a closed pair after a number that could still
  take its bytes, the byte looked back at after a one-byte region body, and
  a `((` left open at a line break inside a compose span.
- **A shell line with a rewritten delimiter and a second heredoc**
  (`cat <<E\OF; cat <<B`) held a stream back for up to 1 MiB.
- **`tokenize_doc_edit` on a text of 16 MiB or more** with a heredoc over
  1 MiB in it returned the previous text's tokens, and a success count. A
  document that then shrank back under 16 MiB kept tokens one feed would
  not give.
- **Out of memory.** A document whose buffers cannot grow fails with
  `VYK_ERR_OVERFLOW` and is empty until the next set, where it returned
  tokens for part of the text. A grammar does not load. On 2.10.1, refusing
  each allocation of one `grammar_load` in turn crashed 239 times of 254 and
  loaded a short grammar 8 times.
- **After a failed `tokenize_doc_set`**, `tokenize_doc_changed_old` counted
  the partial new tokens, not the ones the document had lost.
- **After `tokenize_stream_discard_consumed`** there is no current token:
  `_kind`, `_start` and `_len` return 0. They usually still answered, and
  now and then did not, depending on how full the staging was.
- **`grammar_load` refuses more broken files**: one without a `name` (its
  `extensions` still routed, so `main.rs` had no language at all), an unknown
  `kind`, a list that is none or never closes, an unclosed string, a NUL or
  line break inside one, a line that holds more than its value and a comment,
  a word without `=`, a key in quotes, a header without its `]`, an `escape`
  of more than one byte, `end` on a line rule, and two rules under one
  `[[rules]]`. Keys and sections it does not know are still ignored, and so
  is a cyml `---` body.
- **Null arguments** no longer crash: `grammar_load(0)`,
  `list_languages_into(0)`, a 0 tokenbuf in `tokenbuf_count`, `_push` and
  `_drop_front`, a 0 chunk with a length, and `detect_language_combined` of a
  `.s` path with a 0 text.

### Fixed — the command

- **Out of memory** made `vyk` print the first part of a file's tokens and
  exit 0. It now checks that the tokens cover the input before it writes
  anything, and exits 3 with nothing on stdout; so does a run refused any
  scratch memory.
- **`--theme`** lets no C1 control byte through behind an invalid UTF-8 lead
  byte, and puts no colour code inside a character whose bytes are separate
  tokens.

### Performance

- **Tokenizing takes 30 to 67 % less time** on the bench's four inputs
  (paired with 2.10.1 on a loaded host), and about a fifth of the
  instructions over 5,615 real files in one feed, 28 % in chunks. The
  scanner asks a table which steps can start with the byte at hand instead
  of trying every rule, and looks keywords up in an index instead of
  comparing every one. Telling the two GNU assemblers apart takes a tenth of
  the time.
- **A document edit costs about a third of the instructions**, and one key
  in a long `<script>`, `<style>` or cyml body reads one checkpoint's worth.
- **A stream fed once and finished** writes straight into the caller's
  tokenbuf. A new stream for a 95 KB Rust file takes 0.92 MB of heap, not
  1.71. `grammar_load` of a file reuses one read buffer: 50 loads leave
  0.27 MB on the heap, not 1.85. `bootstrap_grammars` takes 404,400 bytes,
  348,696 before.
- **Inputs that took quadratic time and no longer do**: many fence openers on
  one line of markdown (360 KB, 20 s); an unclosed backtick name in SQL,
  Kotlin or Swift, a C# verbatim string made of doubled quotes, a run of
  blanks after an MDX `import`, and a shell heredoc line kept open by
  strings, all fed in small chunks (1 MB, up to 53 s); a grammar that nests
  in itself (520 KB, 26 s). And in consumer grammars: number suffixes, open
  pairs of any kind, held `end_blank` regions, heredoc starts inside a
  delimiter word, fences of tag bytes or with heredocs inside.

### Changed

- **A `compose_fenced` rule takes `start_after`**, and so does a pair rule
  (ADR 0016, 0022): the byte before the opener must be one of those
  listed. For authors of `.cyml` grammars.
- **Resolved issues are archived** in `docs/development/issues/archived/`,
  repros beside them in `archived/repros/`, so a file directly under
  `issues/` is an open one. All four so far are resolved and moved.

### Refactored

- One helper each where the engine had written the same thing two or three
  times: the compose body, the ASCII case-insensitive compare, the pair
  opener's test; `bootstrap_grammars` is a loop over the embedded table;
  ten byte loops are `memcpy` / `memset`. Dead branches and two unused
  stream fields' code are gone.

### Tests, gates and tooling

- **`fuzz/consumer_grammar.fcyr`** streams 14,000 cases of generated
  grammars against one feed; **`fuzz/slice.fcyr`** scans 532,760 windows
  of the corpora beside an unreadable page. `fuzz/retokenize.fcyr` also
  edits documents past lowered bounds (328,021 edits).
- **Gates that could not fail and now do:** CI regenerated a stale `dist/`
  before checking it; the `sh -n` loop reported only its last script; the
  audit sweeps ran the previous grammars after an edit; no gate compared
  the version in `VERSION`, the binary, the man page, this file and the
  bundle. `scripts/lint-fmt.sh` covers `fuzz/`, `tests/bcyr/` and every
  script.
- **`scripts/audit/old-toolchains.sh`** builds the bundle with the
  toolchains consumers pin: the gates use this repo's, and so cannot see a
  stdlib function or a syntax that a consumer's lacks. 6.6.0 to 6.7.24
  build it. **`scripts/audit/sample.sh`** picks real files for the sweeps,
  by grammar. **`scripts/version-bump.sh`** refuses what is not a version and
  leaves no half-bumped tree.
- **`scripts/smoke.sh`** runs from any directory and refuses a temp directory
  that already exists. CI also compiles the bundle: `cyrius distlib --check`
  passes one that does not compile.
- 2910 assertions, 1565 before. Every one written for a defect was run
  against the engine or the grammars of the version before and fails there.

## [2.10.1] — 2026-12-24

**Three requests from owl, and the toolchain at cyrius 6.7.24.** A stream
can be reset for the next input instead of leaving its buffers behind,
two things owl used privately are public, and the 13 inputs owl still
routed itself are routed here. All three issues filed on 2026-10-31 are
resolved; the roadmap had nothing scheduled. The API only grows
([ADR 0034](docs/adr/0034-reusing-streams-and-registry-order.md)); no
token kind or `Token` layout changes.

Tokens change in one place: a first `#!` line in rust, swift, elixir and
ocaml. `scripts/audit/ab-sweep.sh` over 5,550 real files, 2.10.0 →
2.10.1: 677 differ, every one a file that had no route before, and
none has an error token.

Gates: 1565/1565 tests; fuzz 6/6, also under `--poison=ab` and
`--bounds`; smoke OK; lint+fmt exit 0; `cyrius distlib --check` clean.
owl, cyim and vidya build and pass their tests against the bundle. `vyk`
416,256 → 331,848 bytes, the shipped DCE build 317,952 → 244,208, nearly
all of it the new compiler; `dist/vyakarana.cyr` 473,365 → 479,050.

### Added

- **`tokenize_stream_reset(s, lang)`** starts a new input on a stream,
  from any state and into any grammar, keeping its grown buffers. The
  default allocator is a bump heap, so `tokenize_stream_free` gives
  nothing back and each new stream cost about 18 times its input: 60
  streams of a 94 KB Rust file took 104,073,888 bytes. One stream reset
  between them takes 3,279,704, all of it for the first. A consumer gains
  this only by calling it.
- **`tokenbuf_reset(tb)`** empties a tokenbuf and keeps its capacity. It
  is the private `_tokenbuf_reset`, which stays as an alias because owl
  1.5.3 – 1.6.1 call it.
- **`grammar_is_bundled(path)`**: whether `grammar_load(path)` reads the
  embedded copy or the file.
- **The registry's order is a contract.** `registry_init` is idempotent, a
  `registry_add` before `bootstrap_grammars` is kept, bootstrapping
  appends after it once, and a name finds the first grammar registered
  with it. So a consumer's overlay registers first and wins by name.
- **Routes.** `.tcyr`, `.bcyr` and `.fcyr` go to cyrius: `cyrius test`,
  `bench` and `fuzz` run them, and owl showed them as markdown without its
  own table. The interpreters `deno` (javascript), `rust-script`,
  `swift`, `elixir`, `ocaml` and `ocamlrun`. The shell startup files
  `.bashrc`, `.bash_profile`, `.zshrc`, `.profile` and `.zprofile`, with
  variants such as `.bashrc.local`, but not vim's `.bashrc.swp` or
  zcompile's `.zshrc.zwc`.

### Changed

- **Toolchain pin 6.7.18 → 6.7.24**, `lib/` re-vendored (28 → 30 files)
  and `cyrius.lock` regenerated. The pin move alone changes no output: 0
  of 3,615 real files differ between the two builds, and all gates passed
  on it before anything else changed.
- **A first `#!` line in rust, swift, elixir and ocaml** is one
  `preprocessor` token, as in every grammar that a shebang routes to
  (ADR 0025). It was a run of operators and identifiers, or in elixir a
  comment.
- **`#![` is a shebang in no grammar.** `#![no_std]` on a Rust file's
  first line stays an attribute, with blanks before the `[` or without.

### Fixed

- **`registry_add(0)` crashed the next lookup.** `registry_add(grammar_load(path))`
  is the pattern the consumer guide gives, and `grammar_load` returns 0
  for a file it cannot read or parse, so one bad user grammar took the
  host down. It now adds nothing.
- **state.md** listed owl, cyim and vidya at tags 2.4.2, 2.4.0 and 2.9.1.
  All three pin 2.10.0.

### Tests

- `fuzz/chunk_invariance.fcyr` also runs every shape at every split
  offset on one stream, reset each time out of the half-finished state
  the last one left. Seven new shapes, 99 in all.
- The reset, the registry order and each new route have their own groups
  in `tests/vyakarana.tcyr`. Nine deliberate breakages — six kinds of
  state a reset could forget, a reset that allocates, a bootstrap that
  clears the registry, `#![` read as a shebang — each fail them.

## [2.10.0] — 2026-10-27

**The 2.9.x arc's documentation, brought up to date.** Four independent
reviewers checked every present-tense claim against the code and what
running it shows: the project docs; the consumer guide, the examples and
the architecture notes; the man page, the scripts, CI and the grammar
headers; the code comments and the ADRs. They compiled and ran every
example. Each finding was checked again before it was fixed. No token
kind, `Token` layout or public API changes, and single-feed output is
unchanged: `scripts/audit/ab-sweep.sh` over the 2.9.12 audit's 13,619
real files finds 0 that differ from 2.9.12.

Gates: 1495/1495 tests; fuzz 6/6, also under `--poison=ab` and
`--bounds`; smoke OK; lint+fmt exit 0; `cyrius distlib --check` clean; a
clean build from the tracked files is byte-identical; owl, cyim and vidya
build and pass their tests against the bundle. `vyk` 416,232 → 416,256
bytes (the version string and one `--help` line); the shipped DCE build
317,928 → 317,952; `dist/vyakarana.cyr` 471,121 → 473,365 (comments).

### Changed

- **`vyk --help`** names the 1 MiB input cap on its exit-3 line. The man
  page now gives the exact figure, 1,048,574 bytes.
- **`docs/development/performance.md`**: a 2.10.0 latency baseline, the
  first from a quiet host since 2.7.0's, and the arc's paired bench,
  2.9.0 → 2.9.12. Every row is under the 20 % line: grammar loading
  +11.2 %, the tokenize rows +1.1 to +4.8 %, detection +0.2 to +3.3 %.
  The 2.9.0 – 2.9.1 sizes and the 2.7.0 table moved under §History.
- **CLAUDE.md §Gates and CONTRIBUTING** list the harness run CI makes
  (`build/vyk-audit auto tests/corpus/openqasm.qasm every`), so a green
  local run is a green CI run again.
- **The public list in `src/tokenize.cyr`'s header** names the LSP bridge
  (`lsp_kind_from_token_type`, `lsp_kind_from_standard_index`) and
  `kind_name` / `kind_is_valid`. All four were in the bundle and the
  guide all along; state.md, the guide, overview.md and CLAUDE.md point
  at that list.

### Fixed — documentation that misled

- **Fences.** The consumer guide, two code comments and ADRs 0028 / 0032
  still said a tagged markdown fence streams as its inner grammar. Since
  2.9.12 every fence is held until its closer arrives. ADR 0032 is
  amended at points 2 and 3 and under Consequences: the fence fields
  +248 / +264 are unused and the stream record is 296 bytes.
- **Feeding without draining.** README and the guide said the stream cap
  bounds only the longest in-progress span. A feed only appends, so with
  no drain between feeds it caps the total input at 16 MiB.
- **README's token table** gave `#include` and `use` / `import` as
  preprocessor tokens; no grammar emits those as preprocessor. It now
  names ones that are: a shebang, Cyrius `#define`, NASM `%define`, Lean
  `#eval`, XML `<?…?>`. `error` loses no bytes, and `--theme` uses vyk's
  own themes, not owl's palette.
- **The design spec's grammar sketch did not load**: its `words` rule had
  no `match`, and `grammar_load` returned 0.
- **SECURITY.md.** Its "State at 2.3.0" listed FINDING-002 – 005 as open,
  but its own audit list says 2.3.4 fixed them. The 2.9.12 audit was
  missing, the trust boundary named an internal function and left out
  documents and content detection, and the known heredoc-collision case
  is now listed.
- **state.md.** vidya pins 2.9.1 on 6.7.15, not 2.4.0, and the consumers
  were last checked against the 2.9.12 bundle, not 2.9.1's. cyim routes
  45 languages plus `plain`.
- **roadmap.md.** CI's chunking gate splits the corpora every 37 bytes;
  the every-offset split is the `stream-sweep.sh` audit sweep.
- **CLAUDE.md.**
  - At 6.7.18 a stale `lib/` builds with no warning.
  - The compiler is `cycc`.
  - `return;` and `-N` compile at 6.7.18; the house style keeps
    `return 0;` and `(0 - N)`.
  - The `[deps.<name>]` example is owl's manifest.
  - The closeout clean build needs `embed-grammars.sh`.
- **Code comments.**
  - The compose-hold bound.
  - `tokenize_stream_discard_consumed`: lazy since 2.9.12.
  - The heredoc line index: chained by key, four key kinds.
  - The stream record's +104 / +128.
  - `main.cyr`'s "no total-input ceiling": `VYK_OFFSET_CAP`.
  - The accumulator and `_gp_heredoc_opts_bad` notes.
  - Fence-tag resolution: `.s` still resolves.
  - Another dozen smaller corrections.
- **ADRs.**
  - Status lines and the index agree both ways for 0013, 0016, 0028,
    0030 and 0032.
  - 0028 point 5 describes the index as built.
  - 0015 and 0021 carry removal and size notes.
- **Grammar headers** (14 of 49):
  - `.asm` and `.nasm` belong to nasm.cyml, with the content vote.
  - Seven "same scanner-shape gap as Lua / Ruby / PHP / Swift" notes
    from before 2.9.5's rules now say "not declared".
  - sql.cyml's "46 bundled grammars"; openqasm against Java's suffixes;
    JSX in javascript / typescript; cyml's two corpora.
- **Scripts and CI.**
  - Every sweep header gives its exit codes, 2 included.
  - The audit README notes that `ab-sweep.sh` exits 2 only on an empty
    list, and lists the 2.9.12 subsets.
  - Smaller fixes: ci.yml's four detection entries, release.yml's tag
    pattern, `version-bump.sh`'s header, `lint-fmt.sh`.
- **The man page.** `.nasm` gets the content vote, and the input cap is
  exact.
- **Architecture notes.**
  - overview: 49 grammar files, `detect_language_registered`, and the
    csharp, lua, graphql, julia and ocaml rows.
  - 002: heredocs in ruby and php, `end_blank`.
  - 003: `not_followed_by` lets a line rule yield; Rust block comments
    shipped.
  - 004: vyk's themes key by `TK_*`; a new theme needs `_te_hex`.
- **distribution.md.** `cyrius package` re-checked at 6.7.18; release.yml
  calls `ci.yml` and smoke-tests the DCE build.

## [2.9.12] — 2026-10-27

**The closeout audit of the 2.9.x arc** (roadmap 2.9.12): four independent
reviewers (scanner, streaming, documents, tooling) on the 2.9.11 tag, then
every `scripts/audit/` sweep over the whole library. They found 43 issues:
- 4 P1, 14 P2 and 12 P3;
- 13 gate holes.

Of those, 39 are fixed and 4 are documented as known limits. Full report:
[docs/audit/2026-10-27-2.9.12-closeout-audit.md](docs/audit/2026-10-27-2.9.12-closeout-audit.md).

Gates: 1495/1495 tests (39 new; every one written for a defect fails or
crashes on 2.9.11's sources). Fuzz 6/6, also under `--poison=ab` and
`--bounds`; lint+fmt exit 0; `cyrius distlib --check` clean. Single-feed
output changes in 68 of 13,619 files, each traced below. `vyk` 403,896 →
416,232 bytes; the shipped DCE build 305,592 → 317,928;
`dist/vyakarana.cyr` 447,235 → 471,121.

### Changed

- **A markdown fence with no closer is no fence again** (ADR 0032 amended).
  2.9.10 ran its body to the end of the input. CommonMark does, but only
  for fences it opens itself, and vyakarana also opens fences CommonMark
  doesn't: on a mid-line "```", in a list item or blockquote it can't see
  the end of, or where a stray backtick has shifted the pairing. 52 of
  5,768 real markdown files had a fence 2.9.11 ran to the end where
  CommonMark closes it, with no error token to show it; one CHANGELOG's
  largest token went from 29 KB to 300 KB. A fence's reading depends on
  its closer again, as through 2.9.9, so a stream holds it until the
  closer arrives. `<style>`, `<script>` and cyml / MDX bodies still stream
  (they run to the end as HTML and MDX read them).
- **An ```` ```asm ```` fence is one string again, as through 2.9.8**
  (2.9.9 made it NASM, and GNU as bodies came back as error tokens). A
  ```` ```nasm ```` fence is still NASM.
- **`.asm` detection reads GNU as directives at line starts.** NASM's
  `section .` used to match inside GNU as's `.section .text`, and
  `.global` scored nothing, so 503 of 1,417 real GNU as files voted NASM.
  Now 66 do, all with nothing decisive in them, and every NASM file stays
  NASM (ADR 0015 amended).
- **JS / TS:** `\/` is an operator, so a regex's `\/*` or `\//` no longer
  opens a comment (43 of the 68 changed files).
- **C# verbatim strings run on past a doubled quote** (`@"a ""b"""`), raw,
  as C# reads them. The part after `""` used to be an ordinary string, and
  a `\"` in it ran to the end (ADR 0027 amended).
- **MDX `import` / `export` blocks end at any blank line**, including CRLF
  and lines of only spaces, through a new `compose_region` option,
  `end_blank = true` (ADR 0019 amended). They ended only at `\n\n`, and a
  CRLF document was JavaScript from its first import on.
- **Lean `h.2.2`** reads as two projections (`number_tuple_index`).
- **The loader rejects values of the wrong shape:**
  - an unquoted string value (an unquoted `match` crashed it);
  - a bool that is not `true` / `false`;
  - an empty route, or an extension without its dot;
  - `end` and `end_before` on the wrong rule type;
  - a pair whose `end` begins with its escape byte;
  - an inline heredoc whose `repeat` byte opens it;
  - `term_rest` without blanks and `delim = "ident"`.

  No bundled grammar is affected.

### Fixed

- **Streaming:**
  - a fence's closer could be missed in a stream after a Lua comment (gone
    with fence regions);
  - a region's first body commit inherited the opener's look-behind;
  - two consumer-grammar shapes read differently from one feed: a
    multi-byte line start with `followed_by`, and a line start that begins
    a pair's.
- **Quadratic on chunked input, now linear:**
  - a string ending in a run of `\` (1 MB in 64-byte chunks: 28 s → 0.01 s);
  - a long shebang line (1 MB: 10 s → 0.02 s);
  - a number of `_1` separators (512 KB: 20 s → 0.03 s);
  - `tokenize_stream_discard_consumed` called after every token (256 KB of
    python in 64 KB feeds: 98.5 s → 0.13 s).
- **The heredoc line index** is chained by key. A delimiter sharing a
  bucket with a crowded key made every failed lookup walk the crowd
  (40,000 `<<<BAK` openers: 14.5 s → 0.38 s).
- **A heredoc delimiter cut off by the buffer's end** reused the previous
  parse's pointer, possibly into freed memory (SIGSEGV in the reviewer's
  probe).
- **Documents:**
  - checkpoints no longer pile up under inserts (40 → 23,034 over 25,000
    inserts, now 40 → 40);
  - past a hold's bound (a 1 MiB heredoc) a document now takes one feed,
    which it differed from;
  - null and freed documents return instead of crashing.
- **`tokenize/rust-small` was 16 % slower since 2.9.5:** every token
  position walked the inline raw-string rules. A first-byte filter brings
  it to −12.7 % against 2.9.11.
- `detect_language(0)` and `detect_language_combined(0, …)` crashed.
- The fence-tag lookup allocated per fence per scan; it reuses a buffer.

### Tests and tooling

- 39 new assertions.
- `fuzz/retokenize.fcyr` edits 16 short look-behind-sensitive texts at
  every checkpoint spacing 1–12 and holds every changed range to its exact
  minimum (319,986 edits).
- `fuzz/chunk_invariance.fcyr` has 5 new shapes (92), and `stream-sweep.sh`
  4 new stress inputs, each 10–29 s on 2.9.11.
- New `scripts/audit/ab-sweep.sh`: two binaries' single-feed output with
  each changed file's largest token, which an error-count A/B missed.
- Every sweep exits 2 when it checked nothing, and `poison-ab.sh` fails on
  a crash in either leg.
- `check-detect.sh` lets a sniff return only its own grammars.
- CI runs `cyrius distlib --check`, and release.yml smoke-tests the
  shipped build.
- `version-bump.sh` runs from the repo root and fails when the CHANGELOG
  header was not inserted.

### Known limits documented (not fixed)

- NASM's `0Dh` hex (a digit-led run settles only at its `h`).
- MDX `{…}` ending inside a template literal.
- Number shapes that differ from rustc, CPython and acorn on invalid or
  odd code.
- Fence-tag aliases (`c++`, `tsx`, `jsx`, `jsonc`, …).

## [2.9.11] — 2026-10-27

**Incremental retokenization** (roadmap 2.9.11), the ninth of the 2.9.x
arc. A **document** keeps a text's tokens; after an edit,
`tokenize_doc_edit` re-tokenizes only what the edit can change, and its
tokens always equal tokenizing the edited text from scratch (ADR 0033).
A one-byte edit costs 0.7 – 1.6 ms on average in 164 KB – 937 KB files
that take 25 – 226 ms to tokenize whole. Token output of every existing
path is unchanged: byte-identical to 2.9.10 over 2.9.4's 7,527-file
sample and the 5,000 compose-grammar files. 1462/1462 tests (35 new),
fuzz 6/6 (the new `fuzz/retokenize.fcyr`: 273,306 edits; also under
`--poison=ab` and `--bounds`), lint+fmt exit 0, `cyrius distlib --check`
clean. `vyk` 399,776 → 403,896 bytes; the shipped DCE build 305,568 →
305,592; `dist/vyakarana.cyr` 428,050 → 447,235 (the new module).

### Added

- **Documents** (`src/tokenize_doc.cyr`, in the bundle; ADR 0033), eight
  additive public functions:
  - `tokenize_doc_new(lang)`, `tokenize_doc_set(d, src, n)` and
    `tokenize_doc_free(d)`;
  - `tokenize_doc_edit(d, src, n, at, removed, inserted)`: `src` is the
    whole edited text, in which `[at, at + inserted)` replaced the last
    text's `[at, at + removed)`. A description the lengths cannot match
    tokenizes the text whole;
  - `tokenize_doc_tokens(d)`, the document's tokenbuf;
  - `tokenize_doc_changed_first` / `_old` / `_new`: from which token, how
    many old tokens became how many new ones, for an editor to repaint.

  A set streams the text in 4 KB chunks (`VYK_DOC_INTERVAL`) and saves
  the stream's state after each, 232 bytes a checkpoint. An edit
  restores the last checkpoint at or before it, feeds the edited text on,
  and stops at the first old checkpoint past the edit whose state the
  stream matches exactly, keeping the old tokens from there moved by the
  edit. Tokens before an edit can change, and do: a terminator line typed
  below a shell `<<EOF` makes a heredoc body of the code above it.
- Measured, one-byte edits at 200 random offsets, each undone (average /
  worst): a 164 KB Rust file, 0.72 / 1.4 ms (25 ms whole); a 774 KB
  markdown file, 0.78 / 14 ms (99 ms whole; the worst edit's effect ran
  622 KB); a 937 KB C file with 610,187 tokens, 1.6 / 2.5 ms (226 ms
  whole). An insert at the very start moves every token after it: 4.9 ms
  in the C file. A document's memory does not grow with the edits made
  to it (the 774 KB file peaks at 49.5 MB after 4,000 and after 8,000
  edits and undos).
- `scripts/audit/edit-sweep.sh` and the harness's `edits` mode: whole
  files edited at every offset (corpora) or every 97th (real files).

### Fixed

- A fenced code block's tag lookup allocated a buffer per fence per scan
  (`_ds_try_compose_fenced_rules`), which the bump allocator never frees.
  A document re-scans the fences near every edit, so it now reuses one.

### Tests

- 35 new assertions: the API on a small text (growing an identifier, a
  quote opening a string to the end and closing again, deleting
  everything, an empty text, an edit that does not fit its lengths); a
  220 KB text edited mid-way re-scanning under three checkpoints' worth
  and changing one token, then a `/*` that comments out the rest and its
  undo; a heredoc terminator appended; a fence closed and broken; a
  `</style>` broken and mended; python typed a byte at a time; and the
  look-behind case below.
- `fuzz/retokenize.fcyr` (CI): every offset of all 52 corpus inputs, in
  1 KB windows each a document with checkpoints every 48 bytes, plus
  every 61st offset of each whole file at 4096 and at 48. A marker
  inserted (a quote, a comment opener, a fence, a heredoc line, `</style>`
  …), 1 – 3 bytes deleted, or 1 – 2 replaced by a marker, each held to a
  from-scratch tokenization, its changed range checked, and its undo
  held to the original: 273,306 edits, about a minute.
- Nine broken resyncs and restarts: six fail the fuzz (resync on offsets
  alone, restart past the edit's start, resync inside the edit, the
  region state left out, the state not restored, the tail not moved).
  Leaving out the look-behind comparison fails a unit test, a grammar
  where `#` is a comment after a blank but a preprocessor line after `!`.
  Leaving out the pending-pair or watch comparison fails nothing: those
  fields never change a token (ADR 0028); they are compared so that a
  resync rests on plain state equality.

### Verified

- `edit-sweep.sh`: every offset of every whole corpus file, at the
  default spacing and at 48 bytes (104 runs, 529,156 edits and their
  undos, 0 fails), and 1,243
  real files of 64 KB or less from the two samples, every 97th offset
  (about 104,000 edits and their undos, 0 fails).
- Paired benchmark against 2.9.10: every row within 3.3 %.

## [2.9.10] — 2026-10-27

**Tokens inside a long, still-open compose region** (roadmap 2.9.10), the
eighth of the 2.9.x arc. A fence, `<style>`, `<script>`, cyml body or MDX
block still open in a stream now commits as its inner grammar settles it,
before its end marker arrives, and its live buffer is the inner grammar's,
not the region's (ADR 0032). A body with no end marker at all now runs to
the end of the input with its inner grammar, where 2.9.9 read its opener as
outer text. That is the one change to single-feed output: 21 of 5,000
compose-grammar files (all markdown) and 2 of the 18 real MDX files, each
from a fence its document leaves open, with no change in error tokens; 0
of 2.9.4's 7,527-file sample. 1427/1427 tests (32 new), fuzz 5/5 (87
every-offset shapes, 8 new; also under `--poison=ab` and `--bounds`),
lint+fmt exit 0, `cyrius distlib --check` clean. `vyk` 391,520 → 399,776
bytes; the shipped DCE build 297,312 → 305,568.

### Changed

- **A compose body with no end marker runs to the end of the input**, read
  by its inner grammar: an unclosed fence as CommonMark reads it, an
  unclosed `<style>` or `<script>` as HTML does (`compose`,
  `compose_fenced`; `compose_region` always did). The opener is its
  punctuation token; an untagged fence's body is one string. Through 2.9.9
  the opener and everything after it were the outer grammar's text. Of the
  21 markdown files, 9 leave a fence open (an odd count). The other 12, and
  both MDX files, have an even count that an earlier inline code span had
  already shifted: a span opened by a stray backtick runs into a fence
  line, and every later fence pairs one off. An unmatched `{` in MDX prose
  now runs as JavaScript to the end (MDX itself rejects one). ADRs 0013,
  0016 and 0019 amended.
- **Open regions stream** (ADR 0032; ADR 0028's "when to revisit"). A drain
  that reaches a region still open at the buffer's end, whose body has an
  inner grammar, commits through the opener and reads the body as that
  grammar's own stream, with its holds, watches and fast paths. It
  searches only the new bytes for the end marker and stops short of a tail
  that could still begin it. When the marker arrives, the body commits as
  the inner grammar's finish over it, then the marker, and the rest drains
  with the outer grammar. Live buffer fed in 4 KB chunks, 2.9.9 → 2.9.10:
  a 425 KB python fence 425,963 → 6 bytes; a 372 KB `<style>` 372,725 → 7;
  a 467 KB `<script>` 466,933 → 10; a 540 KB cyml body 542,674 → 7; a
  536 KB MDX import block 536,577 → 6. Total time is unchanged at
  0.2 – 0.3 s. Streaming goes one level deep: a region open inside a
  streamed body (a fence still open in a cyml body) holds as before. So do
  an untagged fence and a region whose inner grammar is not loaded, whose
  body is one token.
- The drain is `_stream_drain_g` (grammar, scan limit and finish as
  parameters) under a region driver. The stream record grows 224 → 280
  bytes (internal). The nesting cap counts a streamed body one level up,
  so it cuts where a single feed's does.

### Tests

- 32 new assertions. Unclosed bodies in a single feed. Long fences (plain,
  in a list item with "```" mid-line, never closed), a `<style>`, a vue
  `<script>`, a cyml body and an MDX import block streamed a line at a
  time: each commits before its end marker, keeps its live buffer under
  128 bytes and equals one feed. An opener that a longer one may still
  claim (`<a`, then `b`). The nesting cap, with two grammars composing
  each other 40 deep. 19 of the assertions fail on 2.9.9's sources.
- `fuzz/chunk_invariance.fcyr`: 8 region shapes at every split offset and
  in 1 – 3 byte feeds. They cover a split end marker, "```" mid-line,
  closers after `end_indent` bytes, a partial `</sty` that turns out to be
  body, a `#!` at a body's start, bodies never closed, cyml's `\n[[` and
  MDX's blank line.
- Nine mutants of region mode each fail the suite or the fuzz: no scan
  limit, no body-start look-behind, no fence line state, the scan's NUL
  left in the buffer, the close not finished, no marker window, the
  window alone as the entry bound, no nesting bias, no entry at all.

### Verified

- Streaming: `stream-sweep.sh` (167 fixed runs) and 5,000 compose-grammar
  files under chunks, rand and cutfirst (15,000 runs), 0 fails;
  `mutate-fuzz.sh -i 100` over vidya `9f13e35`, 976 files and 97,600
  mutants, 0 fails; the region shapes at every pair of split offsets
  (three feeds), 0 fails.

## [2.9.9] — 2026-10-27

**New grammars** (roadmap 2.9.9), the seventh of the 2.9.x arc: **nasm**,
**mdx** and **lean** — 49 bundled grammars. Token output for the existing
46 is unchanged (byte-identical to 2.9.8 over 2.9.4's 7,527-file sample;
the old corpora too). Real files for the new three, 0 error tokens in
each: 81 `.asm` files on the dev host (NASM: ring's pregenerated sources,
aom), 60 lean4 sources and 18 MDX files from GitHub (leanprover/lean4
`src/`, mdx-js/mdx `docs/`). 1395/1395 tests (61 new), fuzz 5/5 over 52
corpora (also under `--poison=ab` and `--bounds`), lint+fmt exit 0,
`cyrius distlib --check` clean. `vyk` 383,024 → 391,520 bytes; the shipped
DCE build 288,816 → 297,312 — mostly the three grammars' blobs
(`src/grammar_blobs.cyr` 82,888 → 88,559 bytes), the rest the
`.asm` vote and the region options.

### Added

- **nasm** — NASM x86 assembly: `;` comments; `%define` / `%include` /
  `%macro` / `%if` lines as `preprocessor` (a `%` at a line start or after
  a blank, before a letter: `%1`, `%%local` stay operators); `"…"`, `'…'`
  and `` `…` `` (with escapes) strings; `0x` / `0b` / `0o`, floats,
  `1_000` and the radix suffixes `10h`, `777q`, `1010b`; directives and
  size words as keywords, case-insensitively; `\` line continuations and
  `$@feat`-style escaped symbols. Routes **`.asm`** — no grammar claimed it
  from 2.6.2 to 2.9.8 — and `.nasm`. `detect_language_combined` lets
  content vote an `.asm` that reads as GNU as back to the asm grammars
  (`_detect_gas_or_nasm`: GAS must win outright, then the asm flavour vote
  picks x86-64 or AArch64; ADR 0015 amended). All 81 local `.asm` files
  stay nasm.
- **mdx** — MDX: markdown's grammar, plus `import` / `export` at a line
  start running as javascript to the next blank line, and `{…}` as
  javascript (`{/* … */}` comments, `<Chart data={rows} />` attributes).
  Routes `.mdx`.
- **lean** — Lean 4: `--` and `/- … -/` (and doc `/-- -/`, `/-! -/`)
  comments; `s!"…"` / `m!"…"` / `f!"…"` interpolated, `r"…"` and
  `r#"…"#` raw strings, char literals; identifiers with `'`, `!`, `?` and
  `«…»`; `#eval` / `#check` command lines as `preprocessor`; `` `Name ``
  quotations and `#[…]` arrays as operators; numbers in every base. Routes
  `.lean`.
- **`compose_region` options** (ADR 0019 amended), for MDX's ESM blocks:
  `start_after` — the start counts only at the input's start or after one
  of its bytes, as on a line rule — and `start_inner = true` — the start
  marker is tokenized by the inner grammar (`import` is javascript's
  keyword), not emitted as punctuation. Rejected on other rule types.
  The region record grows 24 → 40 bytes.
- Stand-in corpora (ADR 0006; vidya ships none of the three):
  `tests/corpus/concept.asm`, `concept.mdx`, `concept.lean`.

### Changed

- **`.asm` routes to nasm.** The 2.6.2 test and smoke probe that held it
  unrouted now hold the new route; a line's `;` comment is one token.
- Lean and NASM gained operators the real files needed and the stand-ins
  had not shown: Lean's backtick and double backtick, `#` and `'` (513 error tokens in
  the 60 lean4 files without them), NASM's `\` and `@` as an identifier
  start (`$@feat.00`, MASM's `@@`). The stand-ins now carry those shapes.

### Tests

- A `2.9.9 new grammars` group, 61 assertions: each grammar's shapes, the
  `.asm` vote both ways (NASM content, GAS x86-64, GAS AArch64, none), the
  new routes, 49 bundled grammars, and the `compose_region` options'
  validation. The 2.5.2 load check counts 49; `fuzz/grammar_load.fcyr`'s
  blob count, `fuzz/chunk_invariance.fcyr` (52 corpora) and smoke's
  language and corpus lists include the three.
- Sweeps: `coverage-sweep.sh` over the 159 new files, 0 fails, none with
  an error token; `stream-sweep.sh` over them, 477 runs, and its fixed set
  (now 52 corpora at every offset), 167 runs — 0 fails.

## [2.9.8] — 2026-10-27

**Detection for consumers** (roadmap 2.9.8), the sixth of the 2.9.x arc —
[ADR 0031](docs/adr/0031-detect-language-registered.md) — and the binary's
size is now reported, not limited. Token output is unchanged: byte-identical
to 2.9.7 over 2.9.4's 7,527-file sample and the corpora; `vyk` routes as
before. 1334/1334 tests (19 new), fuzz 5/5 (also under `--poison=ab` and
`--bounds`), lint+fmt exit 0, `cyrius distlib --check` clean. `vyk` 383,016
→ 383,024 bytes; the shipped DCE build 288,808 → 288,816 — `vyk` never calls
the new function, so DCE drops it; a consumer that does carries it.

### Added

- **`detect_language_registered(path, src, src_len)`** — public, additive.
  Routes by what the registry's grammars declare (`extensions`,
  `filenames`, `shebangs`, ADR 0025), so a consumer's own grammars —
  registered with `grammar_load` + `registry_add`, as owl's overlay and
  cyim's loader do — route too, with no routing table of the consumer's:
  the longest declared extension, else a declared filename (the compiled
  check's own rules), else, given `src`, the `#!` interpreter after `env`
  and its options, prefix-matched. Ties go to the first registered grammar,
  as name lookup does. It bootstraps the bundled grammars first, as
  `has_grammar` does. The compiled three are unchanged and stay pure; they
  keep the `.s` content vote and the `<?xml` sniff, which declare nothing.
  For the bundled grammars both paths agree on all 134 declared route forms;
  the one designed difference is a declared shebang being a plain prefix
  (`#!/usr/bin/shellcheck` → shell), where the compiled sniff bounds `sh` to
  three bytes. The consumer guide has a "Routing your own grammars"
  section.

### Changed

- **No hard limit on the binary's size** (ADR 0029, amended; the user's
  call). `scripts/check-size.sh` still builds — or reads — the shipped
  `CYRIUS_DCE=1` binary and prints its size, in CI's and `release.yml`'s
  "Binary size" steps (renamed from "Size budget"), but no longer fails above
  307,200 bytes; it fails only when the build fails or the binary cannot be
  read. CLAUDE.md, CONTRIBUTING, state.md, distribution.md, performance.md
  and the design spec say so.
- **`_detect_shebang`'s interpreter parsing is a helper**, `_detect_interp`,
  shared with the registered path so both read a `#!` line alike. Its
  answers are unchanged: 0 differences between 2.9.7's `vyk` and 2.9.8's over
  3,000 generated scripts (`env` options, versions, blanks, CR, no
  interpreter), and `scripts/check-detect.sh` still sees every compiled
  route.

### Tests

- A `2.9.8 detect_language_registered` group, 19 assertions: every bundled
  declaration in its four filename and three interpreter forms routes as
  the compiled functions route it; the empty, extensionless and BOM cases;
  the `shellcheck` difference, held; and three consumer grammars — a
  consumer extension, filename and versioned shebang route, a tie goes to
  the first registered, the longest extension wins, a late `.rs` does not
  displace rust, and the compiled `detect_language` still knows none of
  them. (The group needs the new function, so it cannot build against
  2.9.7.)
- `fuzz/detect.fcyr` drives the new entry with the edge paths and random
  and `#!`-led content: every answer 0 or a registered name.

## [2.9.7] — 2026-10-27

**Number shapes** (roadmap 2.9.7), the fifth of the 2.9.x arc — an ADR 0026
amendment. Token output changes only inside numbers: over 2.9.4's
7,527-file sample, 189 files change — every new token a number (CSS `.7`
×1,081 and its HTML-embedded copies, Rust `100u32` / `4usize` / `0.0_f32`,
Python `0.` / `1j`, C and C++ `0u` / `1UL` / `1.0f` / `0xDEADBEEFULL`,
TypeScript `0x40_0000n`, …) — with no exit code or error count changed.
In the corpora, Java's, Kotlin's and C#'s `3L`-style longs. 1315/1315 tests
(75 new), fuzz 5/5 with eight new every-offset shapes (also under
`--poison=ab` and `--bounds`), lint+fmt exit 0, `cyrius distlib --check`
clean. `vyk` 373,240 → 383,016 bytes; the shipped DCE build 283,128 →
288,808, 18,392 under the budget — of its `.text` growth (+7,682), 1,842
bytes are the grammars' new keys (mostly suffix lists), the rest code.

### Added

- **Leading-dot floats** — `number_lead_dot`: `.5`, `.5e3`, `.5f`, unless
  the byte before the `.` could end an operand (a letter, digit, `_`,
  identifier-start byte other than an `ident_lead` one, `.`, closing
  bracket or quote): `x.5`, `a..5`, `t[0].5` stay split, CSS's `-.5em` and
  PowerShell's `-.5` are a sign and a number. c, cpp, csharp, java,
  javascript, typescript, python, kotlin, go, php, lua, julia, sql, css,
  scss, powershell.
- **Trailing-dot floats** — `number_trail_dot`: `1.`, `1.e5`, `1.f`; not
  before another `.` (`0..10`) or an identifier that is neither an
  exponent nor a suffix (`1.max`, `1.toFixed`). c, cpp, java, javascript,
  typescript, python, go, php, lua, ocaml, rust, sql.
- **Type suffixes** — `number_suffixes`: an exact entry right after the
  literal, in any base, after one digit separator at most, joins it —
  `10UL`, `1.5f`, `1e5f`, `0xFFu8`, `1_u32`, `2.5f64`, `2j`, `10n`, `2i`,
  `3r`, `1L`. `10px`, `1usizex`, `1if` stay split. c, cpp (with C++23's
  `uz` / `f16` …), csharp, java, kotlin, javascript, typescript (BigInt),
  python (imaginary), rust, go, ruby, crystal, ocaml.
- The loader rejects the dot keys without `number_float`, suffixes without
  `number_decimal`, and a suffix that is not an identifier. The `Grammar`
  record grows 264 → 288 bytes.

### Changed

- **Streaming:** a number now commits only once the bytes that could still
  extend it have arrived — four for a trailing dot's `.e+5`, and the
  longest suffix plus two (its separator, and the byte that shows it ends
  there). A leading dot looks one byte back, as `start_after` does.
- **Four 2.7.0 tests** asserted the old reading (`2j` and Rust's `u32` as
  identifiers, C's `1.` not a float); they assert the new one.

### Tests

- A `2.9.7 number shapes` group, 75 assertions (c, rust, python,
  javascript, css, ocaml, powershell, and validation); against 2.9.6's
  sources 38 fail, beside the four record checks.
- `fuzz/chunk_invariance.fcyr`: eight every-offset shapes. With 2.9.6's
  number lookahead, Python's (a 3-byte marker window: no char literals)
  fails 4 times on `1.e+5`; the others are held by their grammars' wider
  windows either way.
- Sweeps: `coverage-sweep.sh` over the 7,527 files, 0 fails (23 have
  error tokens, as at 2.9.6); `stream-sweep.sh` over the 189 changed
  files, 567 runs, and its fixed set, 164 runs — 0 fails.
- 1 MiB of dense literals at 64-byte chunks (harness `cutfirst`), 2.9.6 →
  2.9.7: c 983 → 1,009 ms, rust 880 → 908, python 1,127 → 1,134 — the
  per-chunk drain dominates; the lookahead costs nothing visible.

## [2.9.6] — 2026-10-27

**Non-identifier string prefixes** (roadmap 2.9.6), the fourth of the 2.9.x
arc — an ADR 0027 amendment — and the CI and release workflows moved to the
latest stable actions and Ubuntu 26.04. Token output changes only in C#: in
`tests/corpus/concept.cs` the five `$"…"` sites are now one string each, and
1 of this host's 19 C# files changes, with no exit code or error count
changed; over 2.9.4's 7,527-file sample (32 grammars, 2,000 extra shell
scripts) nothing changes. 1240/1240 tests (16 new), fuzz 5/5 with three new
every-offset shapes (also under `--poison=ab` and `--bounds`), lint+fmt
exit 0, `cyrius distlib --check` clean. `vyk` 373,176 → 373,240 bytes; the
shipped DCE build 278,968 → 283,128 — 2,858 bytes of code, the rest the
data segment moving to the next page — 24,072 under the budget.

### Added

- **Symbol-shaped string prefixes** (ADR 0027, amended): `string_prefixes`
  / `raw_string_prefixes` may list entries made of bytes that can neither
  start nor continue an identifier, tried at a new scanner step 6b, before
  the operator step. csharp opts in — `$"…"` interpolated (escapes as
  usual), `@"…"`, `$@"…"` and `@$"…"` verbatim (raw: `@"C:\dir\"` ends at
  its own quote, where 2.9.5 read `\"` as an escaped quote and ran on).
  `@class` and `$ "x"` are unchanged. The streaming drain reads these
  prefixes through the scanner's helper, so a long verbatim string takes
  the pending-pair fast path with escapes off, and its marker window
  covers a prefix that arrives without its quote.

### Changed

- **CI and release workflows** (`.github/workflows/ci.yml`, `release.yml`):
  every job runs on `ubuntu-26.04` (it was `ubuntu-latest`, still 24.04);
  `actions/checkout` v4 → v7, `actions/upload-artifact` v4 → v7,
  `actions/download-artifact` v4 → v8, `softprops/action-gh-release` v2 →
  v3 — each the latest stable major on 2026-10-27, all on the Node 24
  runtime. None of their breaking changes reaches these workflows:
  checkout v7 blocks fork checkouts only under `pull_request_target` /
  `workflow_run`; download-artifact v8 fails on a digest mismatch (secure
  by default) and v5's by-ID path change does not apply to a download of
  every artifact; upload-artifact v7's unzipped uploads are opt-in. Proved
  only by the next CI run.
- **The loader's prefix check**: the 2.7.1 test that a non-identifier
  prefix (`@`) rejects a grammar now asserts that a mixed one (`@a`) does;
  a prefix holding a quote is rejected too.

### Tests

- A `2.9.6 symbol-shaped string prefixes` group, 16 assertions; against
  2.9.5's sources 15 fail, beside the four record checks the larger
  `Grammar` record (256 → 264 bytes) trips.
- `fuzz/chunk_invariance.fcyr`: three csharp every-offset shapes. The one
  with a verbatim body longer than the drain's marker window fails 38
  times when the drain reads the `@` prefix as a plain one; the short
  shapes do not (they never reach the pending fast path).
- 1 MiB verbatim and interpolated strings at 64-byte chunks: 2.9.5 → 2.9.6
  14.6 → 18.8 ms and 21.6 → 22.6 ms (harness `cutfirst`, min of 3).
- Sweeps: `coverage-sweep.sh` over the 19 C# files, 0 fails, none with
  an error token; `stream-sweep.sh` over them, 57 runs, and its fixed set,
  164 runs — 0 fails.

## [2.9.5] — 2026-10-27

**Variable-length delimiters** (roadmap 2.9.5), the third of the 2.9.x arc
— [ADR 0030](docs/adr/0030-heredoc-computed-closers.md), which extends the
heredoc rule rather than adding a rule type. Token output changes only in
rust, swift, lua, cpp, ruby and php, inside raw literals and heredocs. Of
1,942 sampled files of those grammars (rust 600, swift 400, lua 340, C++
600, ruby 2; this host has no PHP sources), 46 change and 11 of them go
from exit 1 to 0 — files with error tokens 28 → 17 — and none gains an
error token. Of 2.9.4's 7,527-file sample (32 grammars, 2,000 extra shell
scripts), 9 change, all rust or lua. 1224/1224 tests (60 new), fuzz 5/5
with twelve new every-offset shapes (also under `--poison=ab` and
`--bounds`), lint+fmt exit 0, `cyrius distlib --check` clean. `vyk`
355,136 → 373,176 bytes; the shipped DCE build 265,024 → 278,968, 28,232
under the budget — of its `.text` growth (+15,128), 1,822 bytes are the
new grammar rules, the rest code: step 1b, the identifier delimiter, the
key kinds, and the loader's new keys and validation.

### Added

- **Raw literals whose closer the opener computes** — the heredoc rule's
  new `body = "inline"`: after `start`, a run of a `repeat` byte (1 – 255)
  or a `tag` (up to 16 bytes), then `open`; the token runs through `close`
  + the same run or tag + `close_end`, with no escapes, or to the end of
  the input when there is none. Step 1b of the scanner, before line rules.
  rust `r#"…"#`, `br##"…"##`, `cr#"…"#`; swift `#"…"#`, `##"…"##`,
  `#"""…"""#`; lua `[=[…]=]` and the comment `--[==[…]==]`; cpp
  `R"d(…)d"` and `u8R` / `uR` / `UR` / `LR`. The zero-run forms (`r"…"`,
  `[[…]]`) keep their raw prefixes and pair rules. A Rust raw string
  holding quotes no longer surfaces `error` tokens (the 2.9.x audit's
  evidence): all 11 files above that go from exit 1 to 0 are rust.
- **Ruby and PHP heredocs**, through new line-body options: `indent` may
  list several markers (`-~`), `indent_by = "blanks"`, `indent_always`,
  `term_rest` (the terminator line may go on with code: PHP's `EOT;`),
  `delim = "ident"` (an identifier or a quoted word — `<<~EOS.strip` is
  `EOS`, then `.strip`) and `blanks = false` (Ruby's `x << y` and `class
  << self` stay operators). ruby: `<<EOS`, `<<-EOS`, `<<~EOS`; php:
  `<<<EOT`, `<<<"EOT"`, `<<<'EOT'`. The body plus its terminator is one
  string, as shell's has been since 2.6.0.

### Changed

- **A heredoc `indent` of several bytes is several markers**, not an
  error; a repeated marker is what the loader rejects now (one 2.7.1 test
  changed with it). The other new keys are rejected where they would mean
  or do nothing — on another rule type, line options on an inline body,
  `indent_by` with nothing to indent, `term_rest` without `indent_always`.
- **The terminator lookup has four key kinds** — exact, after tabs, after
  blanks, and the leading identifier after blanks — each with its own
  block of the line index, built on its first lookup like 2.9.4's halves;
  the drain's terminator watch (mode 1) compares lines with the same
  helper.
- **Streaming (ADR 0028):** an inline opener the buffer's end cuts short
  holds from its first byte with no watch; an unterminated literal holds
  with a mode-3 watch for its closer, copied into the stream (the
  scanner's copy is scratch another stream's scan may overwrite); the
  drain never reads a closed inline literal as an open pair from its
  first bytes. 1 MiB inputs at 64-byte chunks (harness `cutfirst`, min of
  3), 2.9.4 → 2.9.5: a rust `r##"…"##` 692 → 23 ms, a cpp `R"tag(…)tag"`
  929 → 23, a lua `--[==[…]==]` 1,391 → 28, a ruby `<<~` body 128 → 27, a
  php heredoc 158 → 47; an unterminated rust raw string 24 → 14. Shell's
  heredoc stress inputs keep their times (ratios 1.000 – 1.027).

### Tests

- A `2.9.5 computed closers and Ruby / PHP heredocs` group, 60
  assertions. Against 2.9.4's sources 55 of them fail, beside the three
  record checks the larger heredoc record trips.
- Three of them check that a body or literal commits **before finish**
  once its terminator arrives — a ruby `<<~` body, a php `EOT;` body, and
  a rust raw string with a lua stream's scan in between; finish rescans,
  so a watch that never fires shows only there. Each fails on the mutant
  it is for (the watch comparing exact lines; the watch reading the
  scanner's scratch closer).
- `fuzz/chunk_invariance.fcyr` gains twelve every-offset shapes, four of
  them openers longer than the drain's marker window: with the
  cut-opener hold disabled those fail (cpp 10, rust 7, swift 6 splits and
  chunk sizes), which the short shapes did not.
- Sweeps: `coverage-sweep.sh` over the 1,942 files, 0 fails;
  `stream-sweep.sh` over the 81 files with candidate openers, 243 runs, 0
  fails, and its fixed set (every corpus at every offset, the heredoc
  shapes, the stress inputs), 164 runs, 0 fails.

## [2.9.4] — 2026-10-27

**Heredoc line-index memory** (roadmap 2.9.4), the second of the 2.9.x
arc. Token output is unchanged: byte-identical to 2.9.3 over 7,527 real
files — up to 250 per grammar for the 32 grammars this host has files
for, plus 2,000 more shell scripts, 706 of them with heredocs — and on
the corpora. 1164/1164 tests, smoke OK, lint+fmt exit 0, fuzz 5/5,
`cyrius distlib --check` clean. `vyk` stays 355,136 bytes and the shipped
DCE build 265,024: the change fits inside the pages 2.9.3 already used.

### Changed

- **The heredoc line index takes 16 bytes a line for `<<`, 20 for
  `<<-`** (36 for either through 2.9.3; ADR 0028 amended). A line's end
  is the next line's start less one, so it is no longer stored, and each
  half of the index — exact content for `<<`, tab-stripped for `<<-` — is
  built on the first lookup that needs it; a scan with both kinds of
  opener takes 32. Peak RSS of `vyk` on a 1 MiB newline flood after one
  `cat <<EOF`: **43.4 → 22.8 MB** (8.0 with no opener); after `cat
  <<-EOF`: 43.4 → 26.9 MB; after `cat <<EOF` and 524,282 lines of `a`:
  74.1 → 63.8 MB. `stream-sweep.sh`'s heredoc stress inputs keep their
  times (harness `cutfirst`, min of 5 interleaved, 2.9.3 → 2.9.4): the
  1 MiB body 29.0 → 25.6 ms, 20,000 openers 136.3 → 135.1, the rewritten
  delimiter 28.0 → 24.4, the quote-held line 23.8 → 21.5, the blank run
  24.9 → 24.3; and 20,000 `<<-` heredocs, timed for this release,
  262.2 → 257.0 ms. `stream-sweep.sh`: the fixed set, 164 runs, and the
  706 real shell files with heredocs, 2,118 runs — 0 fails.
- **`vyakarana-design-spec.md` moved to `docs/development/`**; every link
  to it (CLAUDE.md, CONTRIBUTING, the man page, state.md, ADRs 0002 –
  0006, architecture note 004) points there.

## [2.9.3] — 2026-10-27

The first of the 2.9.x arc, **literal data gaps** (roadmap 2.9.3). Token
output changes only for the shapes below. Of 1,171 sampled real files
(rust 250, javascript 261, typescript 250, python 250, swift 153, sql 7;
this host has no julia or terraform sources), 186 change — every one a
block comment, in typescript 147, javascript 38, rust 1 — with no exit
code or error-token count changed; the 48 corpus files are unchanged.
1164/1164 tests (41 new), fuzz 5/5 with seven new every-offset shapes.
`vyk` 354,800 → 355,136 bytes; the shipped DCE build 260,592 → 265,024,
of which 1,584 bytes are code and data — the code segment crossed a 4 KiB
boundary, so the data segment starts a page later (42,176 bytes under the
budget).

### Changed

- **Block comments in rust, javascript and typescript.** None of the three
  declared `/* … */`, so a block comment came back as operators and
  identifiers (found in the 2.9.2 doc sweep; their corpora have none). A
  pair rule each. Rust's nest; the rule closes at the first `*/`, the
  limit swift, haskell, ocaml and julia already document — rust's header
  now says so too.
- **More string prefixes (ADR 0027).** python: 3.14's template strings,
  `t` and the raw `tr` / `rt`, in every case (PEP 750; `t` combines with
  nothing else, so `tb"…"` stays ident + string). sql: `N'…'`, and `n'…'`
  — T-SQL requires the upper case, Oracle and MySQL take either. julia:
  Base's string macros `raw"…"`, `r"…"`, `b"…"`, `v"…"`. All are plain
  prefixes, not raw ones (the roadmap had `raw` as raw): in Python and
  Julia a raw string's `\"` still escapes its quote (the Julia manual:
  "quotation marks still must be escaped"), so a scan with escapes off
  would end `raw"a\"b"` at the second quote.
- **Swift tuple indexes: `t.0.1` is `t . 0 . 1`**, through a new
  `[defaults] number_tuple_index` key (ADR 0026 amendment): a number
  right after a lone `.` takes no fraction, as Swift's own lexer reads it
  ("x.0.1 is sub-tuple access, not x.float_literal"). `0.0...1.5` and
  `0..<1.5` keep their floats, `t.0.1e5` its exponent. The drain now
  carries the last two committed bytes across a buffer boundary, not one —
  a split after `0.0...1` must still see `..` behind the `1.5` — so the
  stream record grows 216 → 224 bytes and the `Grammar` record 248 → 256
  (both internal). The grammar loader rejects the key without
  `number_float`. HCL keeps `foo.0.1` as `foo . 0.1`: its scanner reads
  `0.1` whole, as rustc does, and its parser rejects the chained legacy
  index. A test holds each.

### Tests

- A `2.9.3 literal data gaps` group, 41 assertions. Against 2.9.2's
  sources 28 of them fail, plus the four record-layout checks the larger
  `Grammar` record trips; the rest hold what must not change (`/=`,
  `d / e`, `tb"…"`, `M'y'`, `html"…"`, Swift's floats, HCL's `0.1`).
- `fuzz/chunk_invariance.fcyr` gains seven every-offset shapes (swift,
  rust, javascript, typescript, python, sql, julia). With the second
  look-behind byte dropped, the swift shape fails at three two-feed
  splits and all three small-chunk sizes, and the test group's
  every-split check at three splits.
- Sweeps (`scripts/audit/`): `coverage-sweep.sh` over the 1,171 files,
  0 fails and no file with an error token; `stream-sweep.sh` over the 186
  changed files, 558 runs, 0 fails, and its fixed set (every corpus at
  every offset, the heredoc shapes, the stress inputs), 164 runs, 0 fails.
  Fuzz is also clean under `--poison=ab` and `--bounds`.

## [2.9.2] — 2026-10-23

Toolchain `6.7.15` → `6.7.18`, `cyrius.cyml` cut back to configuration,
and a documentation sweep with the roadmap rework. Token output is
unchanged (byte-identical on the corpora and the heredoc shapes); 1123/1123
tests, smoke OK, lint+fmt exit 0, fuzz 5/5 (plain, `--poison=ab`,
`--bounds`), size budget OK, `cyrius distlib --check` clean. No token
kind, `Token` layout, public-API or grammar change.

### Changed

- **Toolchain `6.7.15` → `6.7.18`.** `lib/` re-vendored at the new pin —
  16 of its 28 files changed (`fmt`, `fs`, `io`, `vec`, `fnptr`, the seven
  `syscalls*` and four platform variants) — and `cyrius.lock` regenerated;
  `cyrius deps --locked` and `--verify` clean. No source change: the
  6.7.16 – 6.7.18 migration notes were checked against the source and
  nothing reaches it (the enum- and struct-separator rules, statements
  headed by a value builtin, the network, TLS and fold changes). Measured
  on the bump alone: output byte-identical to the 6.7.15 binary over 209
  outputs — all 48 corpus files × 4 modes (NDJSON and the three themes),
  `--handcoded` on both shell corpora, `--list-kinds`, `--list-languages`
  and `--export-theme` in 3 formats × 3 palettes — from the default and
  the DCE build alike. `vyk` 354,792 → 354,800 bytes, the shipped DCE
  build 260,584 → 260,592 (+8 each); `dist/vyakarana.cyr` changes only in
  its version line. A plain `cyrius deps` still replaces a stale `lib/`
  (re-checked: a 6.7.15 tree seeded into `lib/`, all 16 stale files
  refreshed).
- **`cyrius.cyml` is configuration only.** Its comment blocks are gone —
  the `[lib]` module notes, the stdlib footprint's history (`hashmap`
  dropped, `cyml` folded into `bayan`) and the `[test]` scope note — and
  one pointer line replaces them. What still holds moved to
  `docs/development/distribution.md` § The manifest: a table of what each
  `[lib]` module may use, why the list sits in `[lib]` and not `[build]`,
  and what each stdlib module is for. The history was already here
  (2.3.0, 2.5.1). The table corrects one claim: `src/detect.cyr` uses only
  the stdlib, not `token`.
- **The roadmap schedules the backlog as the 2.9.x arc** — 2.9.3 to
  2.9.11, from literal data gaps (including block comments that rust,
  javascript and typescript never declared — found by the sweep) to
  incremental retokenization, and a closeout audit at 2.9.12. It was
  drafted as 2.9.2 – 2.9.11; the toolchain catch-up took 2.9.2, as
  catch-ups carry no arc work.
- **A documentation sweep** brought every living doc and code comment up
  to date: the architecture notes (rule types, record sizes, the module
  list, a corpus table whose counts had drifted), the consumer guide,
  `distribution.md`, SECURITY.md's audit list, CONTRIBUTING, the man
  page's detection note, the ADRs' statuses and amendments (0001–0029),
  `performance.md` (current sections first, the rest under History),
  `tests/corpus/README.md` (a re-sync check for all 15 vidya snapshots),
  grammar headers, and stranded or stale comments across `src/`,
  `fuzz/` and `scripts/`. `cyrius deps` has refreshed an existing `lib/`
  since 6.6.20; CLAUDE.md, CONTRIBUTING, README and ADR 0018 no longer
  say otherwise.
- **CLAUDE.md's gate list is CI's**, step for step and in CI's order: it
  gains the audit-tools build, `cyrius fuzz` and `cyrius distlib --check`
  (exit 1 on a stale bundle, without rewriting it), and drops the count
  that went stale ("all six"). The hardening step's cleanliness check and
  post-review run, and the release checklist in `distribution.md`, point
  at that list instead of keeping their own; the work loop's version
  check names every file that carries the version. CONTRIBUTING's
  unrolled list matches.

### Fixed

- **The release tarball lacked `dist/vyakarana.deps`**, the stdlib sidecar
  `cyrius deps` reads beside the bundle (CHANGELOG 2.3.3).
- `tokenize_stream_free` zeroes the three stream fields 2.9.1 added, as
  its contract says it zeroes every field.
- `fuzz/tokenize.fcyr` passed a case whose grammar did not load (2.9.1
  fixed the same in `fuzz/streaming.fcyr`); 28 fuzz failure messages
  printed the wrong byte count — an em dash is three bytes — and lost
  their line break.

## [2.9.1] — 2026-10-21

**Closeout audit** over 2.7.0 – 2.9.0 — number literals, grammar polish,
the streaming engine, compacted blobs and the size budget:
[docs/audit/2026-10-21-2.9.x-closeout-audit.md](docs/audit/2026-10-21-2.9.x-closeout-audit.md).
Three independent reviewers, each reproducing every claim, then the
sweeps from `scripts/audit/` over the whole library: 5,166 real files
sampled per grammar plus the 2.6.x audit's 4,500, 2,384 streamed, vidya's
samples under 97,600 mutants. Every fix was reproduced on 2.9.0 first,
and every test added for one fails on 2.9.0's sources. Token output
changes only where a fix says so: 98 of 8,476 sampled real files — 96
markdown files, every change inside a fence body, and two detection
routes. 1123/1123 tests, smoke OK, lint+fmt exit 0, fuzz 5/5, size
budget OK.

### Fixed

- **Markdown: a fence in a list item or a blockquote closed at the wrong
  place.** The closer had to be in column 0, so `   ```sh` … `   ````
  ran on to the next column-0 fence and took its opener as the close —
  every later fence in the document paired one off. 830 indented or
  quoted fence lines in 195 of one machine's 7,770 markdown files. The
  fenced rule takes an `end_indent` (markdown: space, tab, `>`).
- **Markdown: fence tags resolved by exact grammar name only.** `sh`,
  `bash`, `cyr`, `js`, `Python` came back as one plain string — 3,679 of
  7,607 tagged fences. Tags resolve by name, then by a grammar's declared
  extension or interpreter (ADR 0016).
- **Streaming: a prefixed triple-quoted string whose body starts with
  quotes closed at its own opener** when fed a byte at a time (or drained
  twice): `f'''''hello'''` came back closed after 6 bytes. The
  pending-pair fast path clamped its resume point to the start marker,
  not to prefix + marker.
- **Shell: an empty `<<''` heredoc body was a zero-length token** (single
  feed and streaming alike) — the coverage contract says every token has
  a length.
- **Streaming: a heredoc whose delimiter quote removal rewrote
  (`<<"E"OF`, `<<E\OF`) had no working terminator watch.** The scanner
  handed the drain a heap address as a buffer offset: depending on the
  heap the watch read outside its buffer (never firing; a probe faulted)
  or none was armed, and every later drain re-scanned — 960 KB in
  64-byte chunks took over 300 s. The stream keeps its own copy of such a
  delimiter now: 0.03 s.
- **Streaming: three more inputs defeated the watches (quadratic).** A
  fence's watch fired on any mid-line ```` ``` ```` (100 KB in 64-byte
  chunks: 11.6 s → 0.08 s); a heredoc line held open by a string fired on
  every `\"` (0.58 s → 0.01 s); the run watch refused blank runs in
  heredoc grammars (1 MiB in shell: 30 s → 0.03 s) and line-rule tokens
  other than comments (a Zig `\\` string line: 3.4 s → 0.01 s).
- **Two grammars whose `compose_region` rules route into each other
  overflowed the stack** (a consumer's own `.cyml`; 20,000 nested regions).
  Nesting stops at 32 levels; deeper bodies are one string.
- **A heredoc delimiter over 255 bytes was no longer a heredoc** (since
  2.7.1); only one that quote removal rewrote needs the 255-byte slot.
- **SCSS: a lone `$` was an error token** (since 2.7.1's `ident_lead`).
- **Detection: `Dockerfile.5.gz` was a dockerfile, `notaMakefile` a
  makefile.** A `filenames` variant must start with a letter and not end
  in a compression, patch or tool suffix; an ending must start the path
  or follow `/ . - _` (ADR 0025). 2 of 239 matching files on one machine
  change route.
- **Grammar loader:** a `compose_region` without `end_before` loads again
  and runs to EOF, as ADR 0019 says (2.5.2 rejected it); a blank,
  line-break or letter `number_separator`, an `ident_lead` byte outside
  `ident_start`, and `number_float` / `number_datetime` without
  `number_decimal` are rejected instead of silently doing nothing.
- **Memory:** the heredoc line index took 52 bytes per line of the scan
  buffer (a 1 MiB newline flood after one opener: 60 MB); 36 now (43 MB).
- **Tooling** (2.9.0's scripts): the audit sweeps passed when they swept
  nothing (a mistyped path: `files=0 … fails=0`, exit 0) and resolved
  relative paths from the repo root — they exit 2 now and take the
  caller's paths; `stream-sweep.sh` reported false failures under dash;
  `check-size.sh` passed an unreadable binary; Ctrl-C did not stop the
  scripts; `check-detect.sh` accepted a route declared only in a comment;
  two grammar names mapping to one blob symbol could fool the blob test;
  the compactor rewrote malformed text the loader reads differently (a
  blank inside a word or after a header's `[`) — it refuses it now;
  `coverage-sweep.sh` failed files over the CLI's input cap;
  `fuzz/streaming.fcyr` passed a case whose grammar did not load.

### Changed

- **Nix floats are one number** (`1.5`, `2.0e3`; ADR 0026 had left nix
  out with no reason recorded).
- The stream record is 216 bytes (internal): a delimiter copy (+192) and
  where a mode-3 marker counts and its escape byte (+200, +208).
- Docs: ADR 0026's "one exception" to its token rule was two (`1e5f`);
  the heredoc bound is measured from the group's first opener; past a
  compose bound the held bytes commit as that drain read them.

### Added

- `end_indent` on `compose_fenced` rules; `registry_find_fence_tag`;
  `_grammar_blob_path(i)` in the generated blobs.
- Tests: a 2.9.1 group (49 assertions, among them a 9 MB unclosed
  `<style>` against the 8 MiB bound); `fuzz/chunk_invariance.fcyr` runs
  every shape in 1-, 2- and 3-byte feeds too, and gains three shapes (49);
  `stream-sweep.sh` gains five stress inputs, each over its time limit on
  2.9.0.

## [2.9.0] — 2026-10-21

**Size and tooling** ([ADR 0029](docs/adr/0029-compacted-blobs-posix-generator-size-budget.md)).
The binary releases ship (the `CYRIUS_DCE=1` build) goes from 408,680 to 252,224
bytes — under the design spec's 300 KB target, now checked in CI — by compacting
the embedded grammars. Output is byte-identical to 2.8.0: 4,500 real files and
the 49 corpora, stdout, stderr and exit code. The audits' sweeps are in the repo
now (`scripts/audit/`), and so is the paired latency protocol
(`scripts/bench-paired.sh`). No token, API or grammar change. 1074/1074 tests,
smoke OK, lint+fmt exit 0, fuzz 5/5, size budget OK.

### Changed

- **Embedded grammars are compacted.** `scripts/embed-grammars.sh` drops
  comments, blank lines and every space, tab and CR outside a string before
  inlining a grammar: 211,991 bytes of `.cyml` become 55,534 bytes of blob data.
  It follows the loader's lexical rules exactly, refuses a string that runs past
  its line, and a new test group proves the result per grammar (below).

  | Artifact | 2.8.0 | 2.9.0 |
  |---|---:|---:|
  | `vyk` | 498,792 | 342,336 |
  | `vyk`, `CYRIUS_DCE=1` (released) | 408,680 | 252,224 |
  | `dist/vyakarana.cyr` | 503,205 | 342,875 |

  Every consumer's binary sheds the same ~156 KB: each one carries every blob
  (cyim, vidya and owl, rebuilt against the bundle: −156,456 to −156,464
  bytes). Loading a grammar is 15 % faster, with less text to skip;
  tokenizing and detection are unchanged (paired bench against 2.8.0,
  `docs/development/performance.md`).
- **`scripts/embed-grammars.sh` is POSIX** — sh, awk and `tr`, identical output
  under gawk, `gawk --posix`, `gawk --traditional`, bash, `bash --posix` and
  `zsh --emulate sh`. It writes to a temporary file and renames it, so a refusal
  leaves the previous blobs in place.
- `scripts/lint-fmt.sh` also covers `scripts/audit/*.cyr`.

### Fixed

- **The embed script needed GNU awk.** Its `gsub()` doubling of backslashes is
  a no-op under POSIX awk rules: every `\` in a grammar reached the Cyrius
  literal undoubled, and the build failed (`unknown string escape`) — shown by
  running the 2.8.0 script under `gawk --posix`. Each byte is now escaped on its
  own, with no `gsub()`.
- **Its control-byte check passed without GNU grep** (`grep -P`). It is `tr -d`
  with octal ranges now.

### Added

- **A size budget.** `scripts/check-size.sh` builds the DCE binary (or checks
  one it is given) and fails above 307,200 bytes; CI and `release.yml` run it. It
  fails on 2.8.0's binary by 101,480 bytes.
- **Blob-against-source test** (`tests/vyakarana.tcyr`, 18 assertions): every
  bundled grammar's blob must parse to the same grammar record as its
  `grammars/<name>.cyml` — every field, rule and class table, from comparison
  specs held to each record's `*_SIZE`. It fails on a one-field change inside a
  rule and on a stale blob (a grammar edited without re-running the script).
- **`scripts/audit/`** — the closeout audits' sweeps, kept: `coverage-sweep.sh`
  (vyk over real files, the coverage invariant on every output),
  `poison-ab.sh` (two poisoned-allocator builds must agree byte for byte),
  `stream-sweep.sh` (every-offset splits over the corpora and 45 heredoc shapes,
  generated stress inputs under a time limit, chunked runs over real files),
  `mutate-fuzz.sh` (mutants of vidya's samples must tile and stream like one
  feed), and `harness.cyr` behind them. Its README has 2.9.0's clean numbers —
  48,800 mutants, 4,500 files, 0 failures — and what each finds on 2.7.1. The
  Python sweep they replace skipped its checks whenever vyk exited 1. CI builds
  the harness and syntax-checks the scripts.
- **`scripts/bench-paired.sh OLD [NEW]`** — the paired protocol from
  `performance.md`: two fresh trees, the same short bench alternated, median
  per-round ratios with their spread.

## [2.8.0] — 2026-10-20

**Streaming engine** ([ADR 0028](docs/adr/0028-streaming-holds-watches-groups.md)).
Every corpus is chunk-invariant now — the five compose grammars (markdown, html,
vue, svelte, cyml) included — and the drain's quadratic cases are linear. The
public streaming API is unchanged, and single-feed output is byte-identical to
2.7.1 on all 4,500 real files in the sweep sample; what changes is what a
*chunked* stream emits, which now always matches a single feed. 1056/1056 tests,
smoke OK, lint+fmt exit 0, fuzz 5/5.

### Fixed

- **The compose grammars were not chunk-invariant.** cyml failed at 90 % of
  two-feed split offsets (its `---` body never counted as open), markdown, html,
  vue and svelte at 2–10 each. The scanner now reports the lowest compose opener
  it could not resolve — a `<style>` / `<script>` / fence with no close yet, a
  fence whose info line has not ended, a cyml region running into the buffer's
  end — and the drain holds from there; every finished region commits whole. The
  every-offset split is clean on all 49 corpus files (it was 42 non-compose).
- **A multi-line prefixed string split at a line break** (`f"""…"""` fed in
  chunks came back as 14,790 tokens instead of 6): the streaming helpers looked
  for a string's start marker at its prefix, found none, and committed it like a
  line comment. They now look past a declared prefix (ADR 0027), and honour a raw
  prefix's lack of escapes.
- **Heredoc terminators no longer depend on chunking.** The search budget scaled
  with the buffer, so a compacted stream gave up sooner than a single feed;
  20,000 distinct unterminated openers before a real heredoc lost it outright.
  Terminators are looked up in a per-scan line index instead — no budget.

### Changed

- **The drain's quadratic cases are linear** (512 KB inputs in 64-byte chunks
  unless noted):

  | Input | 2.7.1 | 2.8.0 |
  |---|---:|---:|
  | line comment | 3.29 s | 0.02 s |
  | identifier | 10.04 s | 0.03 s |
  | whitespace run | 7.42 s | 0.03 s |
  | number | 14.33 s | 0.05 s |
  | `f"…"` string | 18.59 s | 0.01 s |
  | 550 KB fenced code block, 4 KB chunks | > 300 s | 0.26 s |
  | 540 KB `<style>` block, 4 KB chunks | 12.78 s | 0.25 s |
  | 1 MiB one-line heredoc body, 512-byte chunks | 7.00 s | 0.03 s |

  A **run watch** waits out a long comment, identifier, whitespace or digit run
  by looking only at new bytes; the heredoc **terminator watch** reads line by
  line instead of re-reading the last partial line; a **marker watch** waits for
  a compose close (and for the close of a string that keeps a heredoc line
  open). Each only delays a scan that would have committed nothing, so none can
  change a token. Single-feed latency is unchanged: the paired bench against
  2.7.1 is within noise on every row but the layout-sensitive
  `detect/content-python` (+3.6 %, a path 2.8.0 did not touch;
  `docs/development/performance.md`).
- **Compose prefix-hold is gone**, and with it the compose grammars' exemption
  from the marker window; trailing-complete and pending-pair detection respect
  the window, so markdown's two backticks before a third are no longer committed
  as an empty code span.
- An unresolved compose region now commits only when it closes (or at finish, or
  past `VYK_COMPOSE_HOLD_MAX`): a cyml body that runs to the end of the document
  arrives at finish rather than piecemeal. Same tokens, later.
- The stream record is 192 bytes (internal); `fuzz/chunk_invariance.fcyr` covers
  all 49 corpus files and 46 every-offset shapes; run against 2.7.1, the added
  compose corpora and prefixed-string shapes fail.

## [2.7.1] — 2026-10-20

**Grammar polish.** The gaps the 2.5.2 header cross-check and the 2.6.x audit
scheduled, closed with three narrow grammar keys
([ADR 0027](docs/adr/0027-prefixes-lead-bytes-next-byte-rules.md)) and data
fixes. Token boundaries change in python, rust, c, cpp, css, scss, php, cyrius,
makefile, ruby, crystal and shell — shipped as fixes in a patch, as 2.5.2 did.
Over 4,500 real files, 366 tokenize differently, every change one of the
shapes below; no exit code changes. 1056/1056 tests, smoke OK, lint+fmt exit 0,
fuzz 5/5; consumers (cyim 1,329, vidya 139, owl 7) pass against the bundle. No closeout audit for 2.7.x: the next one is 2.9.1, covering 2.7.x –
2.9.x.

### Fixed

- **String prefixes are part of the string:** Python `f"{a}"`, `rb'\d'`,
  `R"x"` (any case of f / r / b / u / rb / br / fr / rf); Rust `b'\n'`, `b"…"`,
  `c"…"`, and raw `r"…"` / `br"…"` / `cr"…"`, which end at their quote with no
  escapes (`r"C:\"`); C and C++ `L"…"`, `u8"…"`, `u'x'`, `U"…"`. They were an
  identifier then a string.
- **PHP 8 attributes:** `#[Route("/x")]` is `#[` punctuation and ordinary
  tokens; it was a comment to the end of the line.
- **Cyrius directives:** `#ifdef`, `#ifndef`, `#endif`, `#else`, `#if`,
  `#define`, `#derive(…)`, `#must_use`, `#inline`, `#host_only`, `#naked`, `#io`
  … — the 17 line-start `#word`s used across the Cyrius sources — are
  `preprocessor` lines, indented or not; `# text`, `x #c` and `#iffy` stay
  comments. Every directive was a comment. (A first cut — `#` plus any
  lowercase letter — turned cyim's `x #c` render-test comment into a directive;
  the consumer suite caught it before release.)
- **CSS / SCSS `-`:** `calc(100% - 10px)` has a `-` operator and `-2px` is `-`
  + number + unit; both were identifiers. `--var` and `-webkit-x` are still one
  identifier. SCSS's `$=` (`[href$=x]`) is reachable the same way.
- **Makefile automatic variables** `$<` `$^` `$%` `$+` `$|` are one operator
  each, like `$@` `$?` `$*` `$$` and `$1`; they were `$` + an operator.
- **Ruby / Crystal class variables** `@@count` are one identifier (they were
  `@` + `@count`).
- **Shell heredoc delimiters are read as bash reads a word:** `<<"E"OF` and
  `<<E\OF` end at `EOF` (they were read as `E`), `<<''` ends at an empty line,
  and `<<!` is a heredoc.
- **Grammar validation:** a heredoc `indent` longer than one byte, `escape` on
  anything but a pair rule, and the new line-rule options on other rule types
  reject the grammar — each was silently truncated or ignored.
- Duplicate list entries removed: haskell `/=`, llvm `uwtable`, swift `import`
  and `associatedtype`; a new test fails if any grammar repeats an operator,
  punctuation or keyword entry.

### Added

- **`[defaults] string_prefixes` / `raw_string_prefixes`**, **`[defaults]
  ident_lead`**, and line-rule **`followed_by` / `not_followed_by`** (ADR 0027).
- Tests: "2.7.1 grammar polish" (43 assertions — 32 fail on 2.7.0, the rest
  are controls, among them cyim's `x #c` case below); nine every-offset streaming shapes; a smoke group for Python
  prefixes, PHP attributes, Cyrius directives and the shell `"E"OF` form.

### Changed

- The roadmap no longer schedules a 2.7.x closeout audit; one closeout, 2.9.1,
  covers 2.7.x – 2.9.x.

## [2.7.0] — 2026-10-20

**Number literals.** [ADR 0026](docs/adr/0026-number-literal-shapes.md): a
float, a digit-separated integer and an RFC 3339 date-time are each one
`number` token in the grammars whose languages have them. Through 2.6.2 `0.1`
was `0` `.` `1` in every grammar, `1e5` was `1` + ident `e5`, and `1_000` was
`1` + ident `_000` — although the README's token table has listed `1_000` as a
number since 1.0. **Token boundaries change** (a minor): over 4,500 real files,
773 tokenize differently, every change to a number token, no exit code changes.
1013/1013 tests, smoke OK, lint+fmt exit 0, fuzz 5/5; every-offset two-feed
splits clean on all 42 non-compose corpora.

### Added

- **`[defaults] number_float = true`** — a fraction (`.` and a digit) and an
  exponent (`e` / `E`, an optional sign, a digit) continue a decimal number:
  `1.5`, `2.5e-3`, `6.626e-34`, `OPENQASM 2.0`. The required digit keeps `1..2`
  ranges, `1.max()` and `1e` split; `.5`, `1.`, hex floats and suffixes (`1.5f`,
  `2j`, `1u32`) are out of scope. Opted in: json, python, javascript,
  typescript, rust, go, c, cpp, java, kotlin, csharp, swift, zig, lua, julia,
  css, scss, protobuf, graphql, openqasm, toml, yaml, cyml, ruby, crystal,
  elixir, haskell, ocaml, php, sql, powershell, terraform, llvm_ir, cyrius.
- **`[defaults] number_separator = "_"`** (or `"'"`) — joins a digit run in any
  base when a digit follows: `1_000`, `0xFF_FF`, `1_000.000_1`; `1_u32` is still
  number + suffix. `_` in rust, python, java, kotlin, csharp, swift,
  javascript, typescript, go, zig, julia, ruby, crystal, elixir, ocaml, haskell,
  php, toml, cyrius; C++'s `'` (`1'000'000`, while `'a'` stays a char literal).
  Any value other than one non-digit byte rejects the grammar.
- **`[defaults] number_datetime = true`** — TOML / YAML / CYML dates and times
  as one number: `1979-05-27`, `1979-05-27T07:32:00Z`, `1979-05-27 07:32:00`,
  `07:32:00.999`. A standalone time needs its seconds (`10:30` is not one).
- Streaming: a number token commits only once the bytes that could extend it
  have arrived (2 / 3 / 6 by the shapes a grammar opts into) — without it `1.`
  at a feed's end committed `1`. `fuzz/chunk_invariance.fcyr` gained six number
  shapes, which fail at 58 split offsets with that lookahead disabled.
- Tests: "2.7.0 number literals" group (23 assertions); smoke checks a JSON
  float, a separated Python integer, a TOML datetime and a Rust range end to
  end.

### Changed

- **`docs/development/state.md` is present state only** — the "What X changed"
  block for every release back to 1.13.0 and the dated history in its header
  are gone (1,439 → 150 lines). The CHANGELOG holds the history; each release
  now edits `state.md` in place.
- Grammar header notes that described the float / separator gap (json, java,
  graphql, openqasm, css, scss, csharp, kotlin, go, ocaml, php, elixir, ruby,
  sql, protobuf, toml, yaml, rust, cpp) describe what is tokenized now.
- `fuzz/chunk_invariance.fcyr` counts the corpora and shapes it ran instead of
  printing a hand-written count — it said "12 every-offset shapes" while 24 ran
  in 2.6.2 (30 now).
- The latency baseline in `docs/development/performance.md` is refreshed for
  the minor (all tokenize rows within 2 % of 2.6.2).

## [2.6.2] — 2026-10-20

**Detection from grammar data, and the 2.6.x closeout audit.**
[ADR 0025](docs/adr/0025-detection-declared-by-grammars.md): detection stays
compiled in `src/detect.cyr`, and every grammar's `extensions` / `filenames` /
`shebangs` now declare exactly what routes to it, held equal by a test in each
direction. Through 2.6.1 the arrays were documentation only and had drifted.
The closeout audit fixed a 2.6.0 shell regression and the heredoc streaming
machinery (below). Over 6,357 real files the only output changes from 2.6.1 are
the 925 files that now route (exit 4 → 0; two → 1) and 10 shell scripts with a
`#` after an `r`; separately, line 1 of 190 javascript / php scripts with a
shebang. 990/990 tests, smoke OK, lint+fmt exit 0, fuzz 5/5. Audit write-up:
[docs/audit/2026-10-20-2.6.x-closeout-audit.md](docs/audit/2026-10-20-2.6.x-closeout-audit.md).

### Added

- **Routes that grammars declared but detection never had:** `.hh` → cpp,
  `.csx` → csharp, `.phtml` → php, `.properties` → ini (722 real files, 0 error
  tokens), and the `pwsh` / `powershell` shebangs → powershell.
- **New routes:** `.mk` → makefile (125 real files, 0 error tokens); a basename
  of `<filename>.<anything>` when no extension claims it first —
  `Dockerfile.dev`, `Containerfile.prod`, `Makefile.am`, `Makefile.in` (80 real
  files); the `julia` shebang → julia.
- **`filenames = [...]`** grammar key (`[grammar]` table; `grammar_filenames(g)`;
  Grammar record grows 192 → 200 bytes). Dockerfile and makefile declare their
  basenames there.
- `scripts/check-detect.sh`, run by smoke: every route compiled into
  `detect.cyr` must be declared by its grammar, and every `memeq` length must
  match its literal. POSIX; run under dash.
- Test group "2.6.2 detection matches grammar declarations": every declared
  extension, filename and interpreter of every loaded grammar routes to it, and
  a grammar that lists interpreters has `shebang = true`. Both checks fail
  against the 2.6.1 sources (19 misroutes; every undeclared route by name).

### Fixed

- **A `#!/usr/bin/env node` script tokenized its shebang as operator soup**
  (`#` `!` `/` `usr` …): it was detected as javascript *by* that line, and
  javascript had `shebang = false`. javascript and php now have
  `shebang = true` — on 190 real scripts, line 1 becomes one token and every
  later token is unchanged.
- **`#` after a word ending in `r` opened a comment** (2.6.0). shell.cyml's
  `start_after` set lists `\r`, which the grammar loader decoded as the letter
  `r`, so `${dir##*/}`, `${var#pre}` and `for#x` lost the rest of the line to a
  comment — 10 of 2,091 local scripts. The loader decodes `\r` now, and a
  grammar that escapes any other letter or digit (`\e`, `\0`) is rejected
  instead of silently mis-decoded; `\$`-style punctuation escapes still load.
- **Streaming: an arithmetic `<<` turned into a heredoc** once an earlier drain
  had committed the `((` (`y=$((1 << n))` split after `$((`). With no matching
  line it held everything until finish: 19 MB fed after a 7-byte first chunk
  overflowed the 16 MiB buffer and broke coverage. The scanner now counts
  `((` / `))` as it emits tokens — quotes and comments skipped — and a drain
  never commits into an open `((`.
- **Streaming: the 1 MiB heredoc hold was not enforced once its watch armed.**
  An unterminated `cat <<EOF` fed 17.8 MB in 4 KB chunks failed 221 feeds. The
  bound holds on both paths now; past it the held bytes commit as code, the
  trade-off ADR 0023 documents.
- **Streaming: heredoc bodies were lost at some split offsets.** An opener was
  counted as resolved by a terminator that belonged to an earlier body or sat
  inside a string spanning lines (`cat <<A <<B`, `cat <<EOF "a\nEOF\n"`,
  `cat <<EOF | awk '…'`), and a 1-byte body (`cat <<E\nE`) was held by the
  marker window while its opener line committed. The new fuzz shapes fail at 91
  split offsets on 2.6.1, none now; 813 real scripts with heredocs stream
  identically at chunk sizes 1–9, random chunkings and 4 KB feeds.
- **`((` inside quotes hid a heredoc** (`sed 's/((a)/' <<EOF` — the body came
  out as code and its apostrophe as a string to EOF), and **`<<END-OF-DATA`**
  (a delimiter with `-` or `.`) was not a heredoc at all.
- **Heredoc scanning was quadratic.** Each `<<` re-scanned its line, twice: a
  100 KB line of `x<<y` took 10 s (now 0.07 s), 200 KB 40 s (0.14 s), a 20 KB
  one in 64-byte chunks 31 s (0.02 s). A held opener whose line never ends — a
  CR-only file — was re-scanned every feed: 1 MiB in 4 KB chunks, 37 s → 0.38 s
  (a second watch mode waits for the next line break instead).
- **A file named `<stdin>` was never read** (2.6.1): the CLI used that name as
  its stdin marker, so `vyk --language=shell '<stdin>'` exited 0 with no tokens.
  A flag decides now. A closed or unreadable stdin says `cannot read standard
  input` instead of "file not found".
- `--language shell` / `--theme dark` / `--export-theme vscode` (a space, not
  `=`) report `missing value for --language=` instead of `unknown option`.
- `vyk --help` lists "extra FILE" under exit 2, as the man page does; the man
  page said "all 45 grammars".

### Changed

- The stream record grows 144 → 152 bytes (the held region's start, for the
  bound above); internal, `tokenize_stream_*` is unchanged. Its layout table in
  `src/tokenize.cyr` had stopped at offset 80 since 2.5.2.
- **Grammar loading allocates 18 % less** — `bootstrap_grammars` 305,944 →
  250,256 bytes. The loader took two fresh 8-byte slots per key and one per
  array element, never freed; one shared 24-byte block now serves them (each
  is read back the moment it is written). Output identical on 4,500 real files.

- **`.asm` is no longer claimed** by either asm grammar — it is NASM / MASM /
  armasm. Forced through asm_x86_64, all 1,611 `;` comment lines in 81 real
  `.asm` files came out as code. It still exits 4; `--language=` forces it.
- `extensions` arrays corrected to match routing: shell gains `.zsh`; cyrius
  drops `.cyml` (cyml's). Python, php, javascript, ruby, lua and julia declare
  their `shebangs`.
- `tests/corpus/` re-synced from vidya (ADR 0001): `rust.rs`, `go.go`,
  `cyrius.cyr`, `concept.toml` had drifted since 2026-08-20. Zero error tokens.
- `fuzz/chunk_invariance.fcyr` reported "15 grammars x 8 chunk sizes" — stale
  since 2.5.2 widened it; it now reports what it ran (42 corpora, the 37-byte
  two-feed splits, 12 every-offset shapes).

## [2.6.1] — 2026-10-20

**CLI hardening.** The `vyk` command line only; the library bundle is unchanged
apart from its version line, and `vyk`'s stdout and exit code are byte-identical
to 2.6.0 on all 4,026 real files in the sweep sample. 956/956 tests, smoke OK
(new 2.6.1 group — every check in it fails against 2.6.0), lint+fmt exit 0,
fuzz 5/5.

### Fixed

- **Write failures no longer exit 0.** Every stdout write went straight to the
  kernel with its result ignored, so `vyk a.sh > /dev/full`,
  `--export-theme=vscode > /dev/full`, `--help > /dev/full` and a closed stdout
  (`>&-`) all "succeeded" with nothing written. Output now goes through a
  checked, buffered writer (`src/out.cyr`, CLI-only): partial writes and EINTR
  are retried, the first failure latches, and the run exits **3** with
  `vyk: write error on standard output`. A closed pipe still ends the process by
  SIGPIPE, as is conventional (`vyk big.sh | head -1`).
- **Empty flag values** — `--language=`, `--theme=`, `--export-theme=` — are
  reported as `missing value for …` (exit 2) instead of `unknown option`.
- **`--language=<unknown>` is a usage error** (exit 2, `invalid value`),
  checked before the file is read; it used to exit 4 "no grammar matched FILE".
- **`--export-theme=` reads `--theme=` on either side.** It exported as soon as
  it was seen, so `--export-theme=vscode --theme=dark` produced the `default`
  theme. It also refuses a FILE now (exit 2) instead of silently ignoring it.
- **`--handcoded` on a non-shell file** is a usage error that says so; it used
  to report "no grammar matched", which was untrue.

### Added

- **`-` reads standard input** (`git show HEAD:a.py | vyk --language=python -`);
  messages call it `<stdin>`. Without `--language=`, detection uses the content
  sniff only (a shebang, `<?xml`, `<!DOCTYPE html>`). Tokens are identical to
  reading the same file.
- **`--` ends option parsing**, so a file named `-x` can be read
  (`vyk -- -x`).

### Changed

- **NDJSON output is buffered** — it was seven write syscalls per token. 700 KB
  of shell to `/dev/null`: 2.59 s → 0.74 s.
- `--help`, `docs/man/vyk.1` and the README document `-`, `--`, the broadened
  exit codes 2 and 3, and `--export-theme`'s flag-order rule. The man page
  header said 2.3.0.
- The 2.6.0-era `parse_language_arg` / `parse_theme_arg` /
  `parse_export_theme_arg` helpers are gone (one `_flag_value` replaces them).

## [2.6.0] — 2026-10-20

**Shell correctness.** The first pinned release of the 2.6.x – 2.9.0 roadmap.
Minor because shell token boundaries change — wherever a `#` sits mid-word,
inside every here-document, at `$0`–`$9`, and at backslash escapes outside
quotes. No token kind, `Token` layout or public streaming-API change; one new
line-rule key and one new rule type, each with an ADR. 956/956 tests (+15
assertions), smoke OK, lint+fmt exit 0 with 0 warnings, fuzz 5/5.

**Checked on real code.** All 234 shell files in the real-file and vidya sweeps
tokenize with zero error tokens (3,846 files overall, 0 coverage-invariant
violations; poison-allocator A/B over 1,577 of them clean). Against 2.5.2, 203 of
the 234 change: **101 heredoc bodies** — exactly the number of terminated openers
a separate census counted — **64 mid-word `#`** (`${#v}`, bash base literals
`16#ff`, `${x#p}`, `[[ =~ ^# ]]`; spot-checked, none a real comment), 729 `$N`,
10 escapes. No exit code changed.

### Added

- **`heredoc` rule type** ([ADR 0023](docs/adr/0023-heredoc-rule.md)) and
  shell's here-documents: `cat <<EOF`, `<<'EOF'`, `<<"EOF"`, `<<\EOF`, and
  `<<-EOF` with a tab-indented terminator. The body from the next line through
  the terminator line is one string token; the `<<`, the delimiter and the
  rest of the opener line (`> out`, a second `<<B`) tokenize as before. Only
  when a terminator line exists: `$(( a << b ))` (inside `((`…`))`), `1 << 2`
  (a bare delimiter must start with a letter or `_`) and `<<<` here-strings
  are not heredocs. Through 2.5.2 bodies were lexed as shell code — their
  comment lines became comments and an apostrophe opened a string that ran on.
- **`start_after` key for line rules** ([ADR 0022](docs/adr/0022-line-rule-start-after.md)):
  the start marker counts only at input start or right after one of the given
  bytes. Shell's `#` uses bash's metacharacters, so it opens a comment only at
  the start of a word.
- `tests/corpus/shell_modules.sh` — vidya's `module_systems/shell.sh`, synced
  (ADR 0001) for its five heredocs.

### Fixed

- **`#` mid-word no longer comments out the rest of the line**: `${#arr[@]}`,
  `${x#p}`, `${x##*/}`, `a#b` are code; `#` after a space, `;`, `|`, `(` … is
  still a comment. The bundled corpus had it (`len=${#input}`, line 49).
- **Backslash escapes outside quotes** `\"` `\'` `` \` `` `\\` `\$` `\#` `\ `
  are one operator token: `\"` used to open a string that ran to the next quote,
  often EOF, and `\#` began a comment.
- **`$0` – `$9`** are one special-variable token, as `$#` / `$?` always were
  (shell and makefile; `$10` is `$1` + `0`, as in bash).
- The hand-coded shell oracle (`--handcoded`) follows the `#`, escape and
  `$N` changes, so the smoke M1/M2 byte-identical check still holds. It does
  not implement heredocs (its identity corpus has none).

### Streaming

- The `#` decision reads the byte BEFORE the cursor; at the start of a
  mid-stream buffer that byte was compacted away, so the drain now records the
  last byte it removes and hands it to the scanner. With that disabled, the
  every-offset split fails at 7 offsets.
- Heredocs are non-local, so the drain holds commits from the line's first
  unresolved opener until its terminator line (with line break) arrives,
  finish, or 1 MiB (`VYK_HEREDOC_HOLD_MAX`); while held it watches only new
  lines for the terminator (a 900 KB heredoc in 4 KB chunks: 48 s → 0.02 s).
  Every-offset splits are clean on all seven vidya heredoc samples;
  `fuzz/chunk_invariance.fcyr` gains the shapes and the new corpus, and fails
  75 times with the hold disabled.
- Terminator searches share a per-scan work budget (4× input + 64 KiB) and a
  failed-search cache, so N distinct unterminated `<<` openers stay linear
  (40,000 of them in 469 KB: 1.11 s, vs 1.07 s on 2.5.2).

### Docs

- ADRs 0022 (`start_after`), 0023 (heredoc), 0024 (char-literal escape forms —
  the 2.5.2 widening, which 2.5.2 said "amended ADR 0010" without doing so; the
  ADR index forbids in-place edits, so it is recorded here and 0010's status
  points to it). ADR index gains 0021, which was missing.
- `docs/architecture/002` pipeline table: heredoc steps, `start_after`, and
  operators / punctuation described as first-match in list order (it said
  "longest-match" — the gap behind 2.5.2's shadowed operators).

### Performance

- **Operator / punctuation matching compares the first byte inline** before
  `strlen` + `memeq`. Every grammar paid two calls per list entry per token, and
  almost every entry fails on its first byte. Paired A/B against 2.5.2 (10
  alternating rounds): tokenize shell-small **−44 %**, rust-small **−42 %**,
  html-compose −19 %, json-small −17 %; detect −8 to −11 %; grammar load +7 %.
  Output identical to 2.5.2 on all 2,840 non-shell files of the sweep sample.
  Found because the first 2.6.0 capture showed shell-small +14 % and shell
  grammar load +30 % — the new escape entries and `shell.cyml`'s grown
  comments (now trimmed, 5,392 → 2,742 B; rationale moved to the ADRs).
- The line-rule boundary test runs only when the marker matches, and the
  heredoc opener check only at the marker's first byte.
- Binary 444,032 → 459,632 B (DCE 353,920 → 369,520). `performance.md`'s
  latency baseline refreshed for the minor.

## [2.5.2] — 2026-10-20

**Closeout audit — the CLAUDE.md hardening step, run in full.** Four
subsystem reviews, a cross-check of all 46 grammar headers, and empirical
sweeps over 3,846 real files (2,869 from `~/Repos`, all 977 vidya
samples), a poison-allocator A/B over 1,577 of them, and an every-offset
streaming split over all 41 non-compose corpora. **5 P1, 10 P2 and 12 P3
defects fixed**; the rest are placed in pinned releases on the roadmap.
Full write-up with reproductions:
[docs/audit/2026-10-20-2.5.x-closeout-audit.md](docs/audit/2026-10-20-2.5.x-closeout-audit.md).

927/927 tests (+4 assertions, +1 invariant group), smoke OK (new 2.5.2
group), lint+fmt exit 0 with 0 warnings, fuzz 5/5 — `chunk_invariance` and
`grammar_load` strengthened, and both new versions fail against 2.5.1.
No token kind, `Token` layout or public streaming-API change. Toolchain
unchanged (`6.7.15`).

### Security

- **`vyk --theme` no longer writes the file's terminal control bytes raw.**
  A file holding `ESC ] 0 ; … BEL` retitled the window and `ESC [ 2 J`
  cleared the screen, under every theme including `none`. C0 controls
  other than TAB / LF, a bare CR, DEL and C1 controls (UTF-8 `C2 80`–`9F`
  or a stray raw `80`–`9F`) now render as visible escapes (`^[`, `^M`,
  `\x9b`); valid UTF-8 and CRLF are unchanged — all 48 corpora are
  byte-identical to source under `--theme=none`.
- **stderr path echoes now replace C1 controls too** (FINDING-006 covered
  C0 / DEL only).
- **Compose openers with no closer are no longer quadratic.** 1 MiB of
  `<style>` with no `</style>` ran past 300 s; 1 MiB of unclosed fence
  lines took 282 s. Per-call no-closer watermarks: 1.7 s and 2.1 s, output
  identical to 2.5.1.

### Fixed

- **Streaming: char literals split by a chunk boundary** (`'\n'` fed as
  `'\n` + `'`) were committed as a `'` operator — the hold-back window
  ignored `char_literal`. c, ocaml, julia, crystal, asm.
- **Streaming: strings closed on an escaped quote**, by two paths the
  2.3.4 fix missed — the first-set pending path had no escape back-off,
  and `_stream_is_trailing_complete` accepted a buffer ending `…\"` as a
  closed string. json, toml, csharp, kotlin, php, swift.
- **Streaming heap no longer grows with every byte fed.** Each drain
  allocated a fresh scratch tokenbuf the bump allocator never frees:
  8 MB fed → 195 MB heap (rust). One scratch per stream now; 8 / 16 /
  32 MB fed → 3.08 MB, flat. ADR 0021's 4 GiB-per-stream contract is
  reachable again.
- **Streaming: a `#!` line mid-stream** came back `preprocessor` after the
  rolling buffer compacted.
- **Every non-compose grammar is now chunk-invariant at every split
  offset** — 41/41 corpora, up from 29.
- **JSON with a decimal number exited 1** — `.` emitted `TK_ERROR`.
- **`lsp_kind_from_standard_index` returned the wrong kind for indices
  14–22** (comment → keyword, string → comment, …); now the LSP 3.17
  order (+ 3.18 `label`). ADR 0012 amended. No consumer calls it yet.
- **`has_grammar(0)` / `tokenize_stream_new(0)` segfaulted** — so did
  `tokenize_stream_new(detect_language(path))` for an unknown file type.
  `tokenize_stream_next` after `_free` too.
- **Malformed grammars are rejected instead of crashing the scanner
  later** — `pair` without `end`, `compose` without `inner`, `words` +
  `inner`, empty `start`, unknown `match`, half-declared ident tables,
  empty list entries, a compose rule naming its own grammar. A trailing
  `#` comment holding `"` or `[` no longer swallows the following keys;
  an unknown `[section]` no longer writes into the previous one.
- **Unreachable operators** (first match wins in list order): php `===`
  `!==`, crystal `<<=` `>>=` `&&=` `||=`, ruby `&&=` `||=`, julia `>>>`,
  powershell `-isnot`. **Missing operators:** OCaml `::` `;;`, Ruby `::`,
  SCSS `==` `!=` `<=` `>=`.
- **CYML:** `"""` / `'''` multi-line strings (seven vidya field-note
  documents exited 1); a body no longer ends at a line starting `[` —
  only at `[[` (vidya `types.cyml` lost ~14 KB to TOML lexing).
- **Char literals:** on for the cyrius grammar (`'"'` emitted
  `TK_ERROR`); `'\033'`, `'\uXXXX'`, `'\U…'` and `'\u{…}'` are one token
  in every char-literal grammar. ADR 0010 amended.
- **`.zsh` files are detected as shell** (they exited 4).
- **`vyk --handcoded` covers bytes after a NUL** (it used `strlen`).
- Unchecked allocations in `tokenize_stream_new` and the compose paths;
  `emitted` over-counted on the streaming fast path.

### Changed

- **Compose tokenization reuses one inner tokenbuf per nesting depth**
  instead of allocating per match (1 MB of `<style>a</style>`: 57.8 MB of
  heap before).
- **`grammar_load` parses embedded blobs in place.** It copied each into
  a fresh 32 KiB buffer because "the parser writes NUL terminators in
  place"; it does not. ~1.5 MB less never-freed heap at bootstrap.
- `fuzz/chunk_invariance.fcyr` covers all 41 non-compose corpora (was
  15), adds two-feed splits every 37 bytes and every-offset audit repros.
  `fuzz/grammar_load.fcyr`'s size table was truncated by `store8` (16 of
  24 iterations parsed nothing); it now also tokenizes line-deletion
  mutants of all 46 grammars with a coverage check.
- Tests: LSP index assertions follow the spec (they pinned the bug) and
  cross-check the name path; a grammar invariant fails on any shadowed
  operator / punctuation entry in any loaded grammar.

### Docs

- ~45 stale or false statements corrected: grammar headers contradicting
  their bodies (30+ sites), `SECURITY.md` (oversize "silently truncated —
  accepted"), ADR 0014 and `grammar_load` ("parser writes NULs in place",
  "edit a `.cyml` without regenerating"), `consumer-integration.md` ("No
  O(n²) paths"), the shell oracle's `$0..9` claim, version-stale counts.

### Performance

Paired A/B, 10 alternating short runs on a loaded host (`performance.md`
§2.5.2, which also refreshes the latency baseline last captured at
2.3.0): grammar load **−14.5 %** (blobs parsed in place), content
detection −2.7 %, tokenize rows +0.4 to +2.6 %, json-small +6.2 % (`.`
is now a JSON operator), path detection +9.4 % (32 → 35 ns, the `.zsh`
check). Nothing near the 20 % watch line. Binary 423,480 → 444,032 B
(DCE 337,464 → 353,920), +8.4 KB of it the corrected grammar comments,
which the embedded blobs carry verbatim.

## [2.5.1] — 2026-10-20

Toolchain `6.7.9` → `6.7.15`, a leaner stdlib footprint, and the `detect/content-python`
drift bisected and mostly recovered. 923/923 tests (909 + 14 new), smoke OK, lint+fmt
exit 0 with **zero warnings — now actually enforced** (see Fixed), fuzz 5/5. No token
kind, `Token` layout, public-API or grammar change.

### Changed

- **Toolchain `6.7.9` → `6.7.15`.** `lib/` re-cut at the new pin and `cyrius.lock`
  regenerated. No source change needed — the 6.7.10 – 6.7.15 migration notes were
  checked against the source and nothing reaches it. Measured on the bump alone, before
  any other change: output byte-identical to the 6.7.9 binary on all 48 corpus files × 4
  modes and the `--list-*` / `--export-theme` outputs; binary 452,544 → 456,640 (+4,096,
  of which +3,840 is reported-unreachable stdlib).

- **Stdlib footprint trimmed: `hashmap` dropped, `assert` moved to `[test] stdlib`.**
  No fn of `lib/hashmap.cyr` was ever called from `src/`, `tests/` or `fuzz/` (keyword
  tables and extension lookup are hand-rolled scans), but a default build emits every
  prepended module, so the entry — and the `hashseed` / `chrono` modules it pulled in —
  was paid for in bytes. `assert` now sits in the `[test]` section (cyrius 6.7.6+):
  still vendored into `lib/` and locked, prepended only to `cyrius test` / `bench` /
  `fuzz` compiles, never to `vyk`, never to `dist/vyakarana.deps`.
  **`build/vyk` 456,640 → 423,480 bytes (−33,160)**: −32,984 from `hashmap`, −176 from
  `assert`. Output byte-identical. `lib/` 31 → 28 files; `cyrius deps --locked` and
  `--verify` clean.
  `tests/vyakarana.tcyr` now also `include`s `lib/assert.cyr` itself, as the bench
  harness already did for `lib/bench.cyr`: `cyrius test` prepends the test scope, but a
  build-scope resolve — which is what `cyrius-lsp` / editors do — does not, and without
  the include the suite showed six false "undefined function" errors in the editor.
  Include-once makes the two one copy (no duplicate-definition warning).

- **`_detect_shebang` rewritten to one pass per word.** Bisected the
  `detect/content-python` drift flagged at 2.4.3 with a same-tree matrix — 2.3.3's
  `src/detect.cyr` vs 2.5.0's, each on 6.6.2 and 6.7.15, `path-shell` as the unchanged
  control. The whole drift is the 2.3.4 shebang fix, at both pins (+31 % / +30 %); the
  toolchain moved it by ≤ 2 %. That fix walked each word three times (a first-line scan,
  then word end, then basename, through two helper calls apiece) and tried every
  interpreter pattern in turn. Now one loop per word stops at space / tab / LF and
  records the last `/` on the way, and the interpreter is matched by dispatching on its
  first byte. **Every answer is unchanged**: a differential oracle (scratch, not
  committed) fed 400,000 generated first lines through both implementations — 0
  mismatches — and was shown to have teeth by two injected bugs (8,700 and 1,434
  mismatches). Interleaved micro-bench at 6.7.15, 9 rounds, avg (host under load ≈ 3.4,
  so read the ratios, not the absolutes): **2.5.0 253.2 ns → 2.5.1 218.7 ns (−13.6 %)**;
  2.3.3's buggy-but-fast scan reads 196.8 ns. The remaining gap is mostly inherent — the
  fixed code must enter the `env` branch, which 2.3.3 skipped for this input. A
  further sentinel-loop variant measured within noise and was not kept.

### Fixed

- **Shebangs with whitespace after `#!` were not detected** (`#! /bin/sh`,
  `#!<tab>/usr/bin/env python3`). The kernel skips spaces and tabs there; 2.3.4's fix
  read the empty word before the space and returned no language, so `vyk` exited 4
  ("no grammar matched") on such files from 2.3.4 through 2.5.0. The pre-2.3.4 scan had
  handled it by accident. Oracle check against 2.5.0 on the whitespace-stripped input:
  0 mismatches; of 22,573 generated cases with leading whitespace, 4,531 are newly
  detected and **none stops being detected**. Locked by two test assertions (shown to
  fail against 2.5.0's `detect.cyr`) and two smoke cases (2.5.0 `vyk` exits 4 on both).

- **The lint gate passed with a warning on screen.** `scripts/lint-fmt.sh` judged
  `cyrius lint` by its exit status, and cyrlint exits 0 when it only warns — so a
  147-column line in `src/tokenize.cyr` (added in 2.4.0) shipped in every release from
  2.4.0 to 2.5.0 under a "lint+fmt exit 0" line, against CLAUDE.md's zero-warnings rule.
  The wrapper now passes `--exit-with-count` (exit code = warning count), verified to
  fail on the old line; the line is wrapped. CI runs the same script.

### Tests

- 14 new assertions in `tests/vyakarana.tcyr` pinning the shebang edge shapes the oracle
  covered (interpreter arguments, `env -S` / `-i`, tab separators, bare `env` never
  reading the next line, `#!` alone, CRLF, `lua5.4`, `php` vs `python`, `shellcheck`)
  plus the two whitespace-after-`#!` fixes. They go through a new null-safe `_t_detect`
  helper: against 2.5.0's detector the plain `assert_streq` form killed the suite with
  SIGSEGV on the first 0 result instead of naming the failing case.

### Downstream

- `dist/vyakarana.cyr` changes only in `src/detect.cyr`; `dist/vyakarana.deps` is
  unchanged (alloc / string / vec / io). Built against this tree as a path dep in scratch
  copies: **cyim** (cyrius 6.7.9) 1,298,984 bytes, 24/24 test files; **vidya** (6.6.2)
  2,453,280 bytes, 139/139 assertions; **owl** (6.6.2) 2,650,688 bytes, test file
  passes. Same sizes as against 2.5.0.

## [2.5.0] — 2026-10-20

**Toolchain onto the 6.7 language line.** Minor rather than patch to mark the move across
cyrius's language minor (6.6 → 6.7: `trait`, `const`, `true` / `false`, `do` and `dyn`
become reserved words; `!` becomes a real operator; forward calls are arity-checked), not
because anything here needed to change — nothing did. No token kind, `Token` layout,
public-API or grammar change.

### Changed

- **Toolchain `6.6.20` → `6.7.9`.** No source change; `lib/` re-cut at the new pin
  (`rm -rf lib && cyrius deps`, whole-tree diff against `~/.cyrius/versions/6.7.9/lib`
  clean, same 31 files) and `cyrius.lock` regenerated (16 hashes + the `cyrius` trailer).
  909/909 tests, smoke OK, lint+fmt exit 0, fuzz 5/5, zero compiler warnings in the build
  and test compiles.

  **Measurably inert on output.** The 6.6.20 and 6.7.9 `vyk` binaries produce
  byte-identical output on all 48 `tests/corpus/` files in NDJSON, `--theme=default`,
  `--theme=dark` and `--handcoded` modes, and on `--list-kinds`, `--list-languages` and
  all three `--export-theme` formats. Binary 452,528 → 452,544 bytes (+16);
  `CYRIUS_DCE=1` 333,744 → 333,760.

  **Checked against the 6.7.0–6.7.9 migration notes** (cyrius
  `docs/development/ecosystem-migration.md`). The three changes that silently alter what
  existing code computes were grepped for directly, outside strings and comments: no lone
  `!` (6.7.3 — it used to be dropped, so `!x` compiled as `x`); no unary `-` / `~` on a
  constant ahead of an operator (6.7.9); one `println(name)`, in `--list-languages`, whose
  `name` is already declared `: cstring` as 6.7.6 asks. None of the reserved words is used
  as a name. The struct-value, generics, slice, trait, `f32` and `u128` changes reach no
  vyakarana code.

  **Bench A/B'd on the same tree**, three alternating rounds per pin: every row within
  ±6 % on average (−5.9 % to +2.0 %), tokenize rows flat. The host was running cyrius
  6.7.16 gate suites throughout (load 3.5–7.4), so the deltas hold but the absolute
  figures read high — the `performance.md` latency table was therefore **not**
  re-captured at this minor boundary; it records the A/B and the binary-size refresh,
  and flags the table as due on a quiet host. `detect/content-python` did not move
  at 6.7.9; its ~+28 % drift against the 2.3.0 table (noted at 2.4.3) stands.

- **`dist/vyakarana.cyr` changes only in its `# Version:` line**; `dist/vyakarana.deps`
  is unchanged (still the 4 leaves alloc / string / vec / io). **Downstream, all three
  consumers build and pass against it at the pins they run today**, each in a scratch
  copy with `[deps.vyakarana]` pointed at this tree: **cyim** (cyrius 6.7.9, on tag
  2.4.0) same 1,298,984 bytes, 24/24 tests, no warning delta; **vidya** (6.6.2, tag
  2.4.0) 2,457,488 → 2,453,280 bytes, 139/139 tests; **owl** (6.6.2, tag 2.4.2) same
  2,650,688 bytes, test suite green, renders `tests/corpus/python.py` correctly.

- **Clean-checkout CI replay.** The CI steps run in order on a copy of the tracked files
  only (no `lib/`, no `src/grammar_blobs.cyr`, no `build/`) all pass; `cyrius deps`
  leaves the committed `cyrius.lock` unchanged, `cyrius deps --locked` reports `lib/`
  and the lock "exactly what the tags resolve", and the binary is byte-identical to the
  local build.

## [2.4.3] — 2026-10-20

### Changed

- **Toolchain `6.6.2` → `6.6.20`.** No source change; `lib/` re-cut at the new pin
  (`rm -rf lib && cyrius deps`, whole-tree diff against
  `~/.cyrius/versions/6.6.20/lib` clean). 909/909 tests, smoke OK, lint+fmt exit 0,
  fuzz 5/5 — all also green at 6.6.2 on the same tree before the bump.

  **Measurably inert on output.** The 6.6.2 and 6.6.20 `vyk` binaries produce
  byte-identical output on all 48 `tests/corpus/` files in NDJSON, `--theme=default`
  and `--handcoded` modes, and on `--list-kinds`, `--list-languages` and
  `--export-theme=vscode`.

  **Binary 405,928 → 452,528 bytes (+46,600)**, of which +42,598 is code the compiler
  reports as unreachable (375 → 514 fns) — the larger 6.6.20 stdlib snapshot, carried
  because a default build does not DCE. `CYRIUS_DCE=1` builds 333,744 bytes.

  **Bench A/B'd on the same tree**, three alternating rounds per pin. Every row is
  within ±7%; the four tokenize rows move +0.6% to +1.5% min-to-min. The one
  consistent mover is `detect/content-python`, **+6%** (avg 235 → 251 ns), same
  direction in all three rounds — inside CLAUDE.md's 20% watch line, and a once-per-file
  cost. ⚠ Against the 6.5.32 table in `docs/development/performance.md` (196 ns) that
  row is now +28% cumulatively; +20% of it was already there at 6.6.2, i.e. it landed
  across 2.4.0–2.4.2, not here. Table not refreshed: patch release.

- **`dist/vyakarana.cyr` gains a `# Requires` block; `dist/vyakarana.deps` names 4
  leaves instead of 11.** Both are `cyrius distlib` output changes at 6.6.20, not
  source changes. The bundle now `include`s `lib/alloc.cyr`, `lib/string.cyr`,
  `lib/vec.cyr` and `lib/io.cyr` up front, so it compiles on its own; the sidecar lists
  only those compile-verified leaves, where it used to copy every `[deps] stdlib` name
  — including `args`, `assert`, `fs` and `hashmap`, which only the `vyk` CLI and the
  tests reach. A consumer that was getting one of those modules *only* through
  vyakarana's sidecar should name it in its own `[deps] stdlib`. Verified downstream:
  **owl** (pinned 6.6.2, tag 2.4.2) built against this bundle as a path dep compiles
  to the same 2,650,688 bytes and highlights `tests/corpus/rust.rs` correctly.

- **`cyrius.lock` appears.** 6.6.20's `cyrius deps` writes one for a stdlib-only
  project (31 `lib/` hashes plus a `cyrius 6.6.20` trailer). Upstream's guide says to
  commit it; it is left untracked here for that decision. `lib/` itself stays
  gitignored (ADR 0018). At this pin `cyrius build` re-syncs an edited `lib/` file
  from the pin snapshot, and a plain `cyrius deps` refreshes a `lib/` left over from
  the previous pin — the "deps will not refresh an existing `lib/`" trap CLAUDE.md
  describes no longer reproduces.

  `tests/vyakarana.tcyr` and `fuzz/detect.fcyr` remain non-canonical under the 6.6.20
  formatter, exactly as noted at 2.4.1; `scripts/lint-fmt.sh` covers `src/` only, so
  nothing is red.

## [2.4.2] - 2026-09-11

### Fixed

- **`_stream_grow` renamed to `_vyk_stream_grow` — it collided with sankoch's.**
  Both are private helpers; vyakarana's takes 2 args (`s, needed`), sankoch's takes 1
  (`ctx`). Same-name/different-arity has been a HARD ERROR since cyrius 6.5.37, so any
  consumer vendoring both bundles fails to compile — measured in **owl**, which pulls
  vyakarana and sankoch together and could not fix either side locally:

      error:lib/vyakarana.cyr:3013:1: duplicate fn '_stream_grow' disagrees about
      arity: this one takes 2, the one in lib/sankoch.cyr takes 1 (last definition
      wins, so calls to the other arity would silently mis-bind)

  Renamed on vyakarana's side because sankoch is a folded stdlib. Private helper, two
  call sites, no external surface. Same class as the agnostik/argonaut
  `health_check_new` collision — two libraries that never meet until a consumer
  vendors both.

## [2.4.1] - 2026-09-11

### Changed

- **Toolchain `6.5.32` → `6.6.2`.** No source change. Zero compiler rejections and
  zero fail-open sites; the five `callptr` sites reach no pair-returning target.
  **909 assertions** pass unchanged.

  ⚠ `tests/vyakarana.tcyr` and `fuzz/detect.fcyr` are not canonically formatted
  under the 6.6.2 formatter — cyrfmt began tracking paren depth at 6.5.28 and this
  repo was pinned 6.5.32. No CI step runs `cyrius fmt`, so nothing is red; left
  unformatted rather than adding a whitespace-only diff to a release.


_No unreleased changes._

## [2.4.0] — 2026-08-20

**Streaming correctness.** Minor rather than patch because token
boundaries change: a consumer feeding in chunks now gets the same
tokens a whole-buffer consumer gets. That was supposed to be true
already — `fuzz/streaming.fcyr` has asserted it since 2.1.4 — but
the 2.3.4 audit found it violated on **13 of 20 real corpus files**.
The harness passed because its inputs were short synthetic strings.

**15 of 20 corpora are now chunk-invariant at every chunk size
tested** (1, 2, 3, 5, 7, 64, 512, 4096), up from 7. Newly clean:
**python, rust, go, css, toml, sql, xml, ruby**. The five that
remain — markdown, html, vue, svelte, cyml — are the compose
grammars, deliberately scoped out below.

909/909 tests, smoke OK, lint+fmt exit 0, fuzz **5/5**.

### Fixed — five independent root causes

Each was found by bisecting a real corpus file down to the exact
token, not by reading code:

- **The LF fallback committed block comments early.** A trailing
  `TK_COMMENT` / `TK_STRING` / `TK_PREPROCESSOR` ending in a newline
  was treated as complete — meant for *line* comments, where LF is
  the terminator, but it fired for any pair token containing a
  newline at the boundary. `tests/corpus/concept.css` at chunk=3
  opens with `/*\n`: the pair test correctly declined (3 bytes <
  `slen+elen`), then this committed a 3-byte "comment" and the
  remaining 341 bytes of the header comment were re-tokenized as
  CSS — 838 tokens instead of 724. Now only taken when the token
  starts with a line rule's marker. Fixes **css, sql**.

- **Longest-match operator tables merged across the boundary.** The
  commit rule was "token ends strictly before `buf_len`, so it is
  settled" — false for tables matched longest-first. With the buffer
  holding `|--`, markdown scans `|`, `-`, `-` (because `--` is not
  an operator but `---` is); both `-` tokens end before the tail and
  were committed, so a third `-` became a fourth token. One 3-byte
  `---` came back as three 1-byte operators. Tokens within
  `_stream_max_marker` of the tail are now held. Fixes **rust, go**.

- **Rule START markers needed the same window.** A pair opener one
  byte short scans as ordinary operators: `tests/corpus/concept.xml`
  at chunk=3 held `<!-` while `<!--` is 4 bytes, so the 287-byte
  `<!-- … -->` comment became `<`, `!`, `-`, … and was
  unrecoverable — 451 tokens became 689. `_stream_max_marker` now
  spans operator and punctuation tables *plus* pair start/end, line
  start, and all three compose start markers.

- **A short pair rule vouched for a long rule's token.**
  `_stream_is_trailing_complete` checked every same-kind rule and
  returned complete on the first match. Python declares its
  triple-quote rule ahead of its single-quote rule; a docstring
  arriving as its bare 3-byte opener failed the triple-quote test
  (`3 >= 6` false) and then *passed* the single-quote test —
  `3 >= 1+1`, and the opener's last byte is that rule's close
  marker. Now the rule that actually **opened** the token decides,
  and `_stream_pair_provisional` additionally suppresses a verdict
  while a longer same-kind opener could still claim the bytes.

- **Pending was set on an already-closed token.** The real cause of
  the python docstring split, found by tracing rather than reading:
  `_stream_find_pair_rule` only considers rules whose start marker
  *fits inside* the partial token, so a lone trailing quote matched
  python's 1-byte rule even when the true opener was the
  triple-quote. The next drain took the pending fast path and closed
  it one byte later. The same path bit ruby: `=begin` makes its
  longest marker 6 bytes, so a **complete** `'+'` sitting within 6
  bytes of the tail was held from the commit list, the pending logic
  read it as a partial *open*, and `scan_resume` jumped past its own
  closing quote — the string ran on 45 bytes to the next `'`,
  swallowing `then @pos += 1; return Token.new(PLUS,   `. Fixes
  **python, ruby**, and **xml** via the marker window.

### Fixed — the stream cap is a live-window bound again

`VYK_STREAM_CAP` (16 MiB) documents a bound on the *live unconsumed
window*, with total input free to exceed it. An unresolved compose
opener broke that: with nothing committable the rolling buffer never
compacted, so the window grew to the whole stream and feed
eventually returned `VYK_ERR_OVERFLOW` **permanently**.

Holding the body is semantically required — the scanner refuses to
half-consume a compose rule whose end marker has not arrived — so
the hold is now *bounded* by `VYK_COMPOSE_HOLD_MAX` (8 MiB) instead
of removed. Past that, compose routing for that opener is abandoned
and the bytes tokenize with the outer grammar; coverage and the
zero-error bar still hold. Measured, same bytes, the only difference
being an unterminated `<style>` fed first:

| case | before | after |
|------|--------|-------|
| no opener | 26 MB accepted, buffer compacts to 1 | unchanged |
| unterminated `<style>` | grows to 16 MiB, then `VYK_ERR_OVERFLOW` forever | **26 MB accepted, buffer compacts to 1** |

### Added

- **`fuzz/chunk_invariance.fcyr`** — runs `tests/corpus/` through
  eight chunk sizes and asserts per-token `(kind, start, len)`
  equality against a single-shot feed, for the 15 grammars that hold
  it. Verified to have teeth: against the 2.3.5 tokenizer it fails
  loudly on python, rust and the rest. `cyrius fuzz` auto-discovers
  it, so CI needed no new step.

  The five known-divergent compose grammars are listed **explicitly**
  in that file rather than silently omitted, so the debt is recorded
  where someone will see it.

- **[ADR 0021](docs/adr/0021-token-span-width-ceiling.md)** — the
  decision the 2.3.4 audit asked for: `Token.start` / `Token.len`
  stay u32, and 4 GiB-per-stream becomes a documented, enforced
  contract rather than an accident. Widening to a 24-byte record was
  rejected (doubles per-token memory for every consumer to lift a
  limit almost none reach); so was stealing the record's 3 padding
  bytes for 40-bit fields (free in memory, but it makes ADR 0002's
  *published* layout disagree with the accessors past 4 GiB —
  trading a loud failure for a quiet one, which is exactly how this
  finding stayed invisible for four minor lines).

### Notes

- **The marker window is scoped to grammars with no compose rules,
  and that is why markdown / html / vue / svelte / cyml still
  diverge.** Holding a token back is safe on its own, but the
  compose machinery reads the commit list as state: the 2.2.1
  `skip_prefix_hold` guard asks "was the last **committed** token a
  compose close marker?" to stop prefix-hold mistaking a
  just-emitted fence close for the prefix of a fresh opener. Hold it
  back and the guard misses, prefix-hold drops the close token, and
  `fuzz/streaming.fcyr`'s markdown/fence-rust case loses a token.
  Three attempts to reconcile the two — exempting compose markers
  from the window, keying the guard to a pre-window commit
  boundary — each broke something else, so per CLAUDE.md
  §Refactoring policy it is scoped rather than forced. Reconciling
  them properly is the top item in `docs/development/state.md`
  §Next up.

- **No public-API signature changed.** `_stream_is_trailing_complete`
  gained a `buf_len` parameter but is internal (underscore-prefixed,
  not in `src/tokenize.cyr`'s public list).

## [2.3.5] — 2026-08-20

**The `openqasm` grammar, plus the documentation repairs 2.3.4's
audit turned up.** 46 bundled grammars (was 45), 909/909 tests (was
898). No token kind, no `Token` layout change, no public-API
signature change, no scanner change.

### Added

- **`grammars/openqasm.cyml` — OpenQASM 2.0 + 3.x.** This was the
  one sample in `vidya/content/lexing_and_parsing/` that vyakarana
  could not tokenize: `vyk openqasm.qasm` exited 4, "no grammar
  matched", while the other 11 round-tripped clean. vidya renders
  those samples *through* vyakarana, so it was a live consumer gap —
  surfaced by the 2.3.4 audit and closed here.

  The corpus is a **sync, not a stand-in**: vidya ships the file, so
  `tests/corpus/openqasm.qasm` follows
  [ADR 0001](docs/adr/0001-corpus-sync-policy.md) rather than
  [ADR 0006](docs/adr/0006-standin-corpus-policy.md). It tokenizes
  with **zero error tokens** and the coverage invariant exact
  (775/775 bytes).

  Shape notes:
  - The keyword set spans **both language versions** — 2.0's
    `qreg`/`creg`/`gate`/`opaque`/`U`/`CX` and 3.x's typed
    declarations (`qubit`, `bit`, `angle`, `complex`, `duration`),
    classical control flow, subroutine heads (`def`, `defcal`,
    `extern`, `cal`) and gate modifiers (`ctrl`, `negctrl`, `inv`,
    `pow`). Costs nothing at the token level and stops a 3.x file
    coming back as a wall of idents. Verified: a 3.x sample
    tokenizes with zero errors.
  - **Standard-library gate names stay `ident`, not `keyword`.**
    `h`, `cx`, `rz`, `ccx` come from `qelib1.inc` and are
    redefinable via `gate` — they are not reserved words. Same call
    as [ADR 0004](docs/adr/0004-shell-builtins-as-ident.md) for
    shell built-ins. `pi` *is* a keyword: built-in and not
    redefinable.
  - `->` is ordered ahead of `-` so `measure q -> c;` yields one
    2-byte operator.

  Registered in `bootstrap_grammars`, `_detect_5plus` (`.qasm`),
  the smoke suite's language list and corpus round-trip loop, and
  `fuzz/grammar_load.fcyr`'s blob-count assertion (45 → 46). Eleven
  new assertions in `tests/vyakarana.tcyr`.

### Fixed — documentation drift from the 2.3.4 audit

The audit found more doc drift than 2.3.4 had room for. Cleared here.
Historical references (CHANGELOG entries, ADR 0020's account of the
2.3.2 sweep) were deliberately **left alone** — only present-tense
claims about current state were touched.

- **`src/tokenize.cyr`'s public-symbol list was wrong in two ways**,
  which matters more than usual because 2.3.4 pointed CLAUDE.md's
  frozen-API rule at it. It listed `tokenize_source_handcoded` under
  "Removed in 2.0.0" — that function is *live*, defined in the same
  file, called by `src/main.cyr`, and shipped in the bundle; only
  `tokenize_source` was removed. And it omitted the entire pull
  adapter (`tokenize_stream_next` / `_kind` / `_start` / `_len` /
  `_discard_consumed`) while a comment above still said the pull
  adapter "is queued for 2.0.2" — it shipped *in* 2.0.2.

- **Grammar counts.** `45` → `46` in README, `docs/architecture/overview.md`,
  `docs/development/{performance,distribution,roadmap,state}.md` and
  `docs/guides/consumer-integration.md`. Architecture note 003 said
  the pipeline order "holds across all **23** bundled grammars" —
  off by 23. `tests/corpus/README.md` claimed "45 corpus files (one
  per bundled grammar)"; there are **47 across 46 grammars**, because
  `cyml` carries two.

- **Architecture note 002's normative pipeline table** listed only
  `match = "compose"` at step 0, missing `compose_fenced`
  ([ADR 0016](docs/adr/0016-compose-fenced-rule.md), markdown
  fences) and `compose_region`
  ([ADR 0019](docs/adr/0019-compose-region-rule.md), CYML bodies).
  Now 0a/0b/0c in the order the scanner actually tries them.

- **`overview.md`'s Decision index stopped at ADR 0009.** ADRs
  0010–0020 exist; all eleven added.

- **`agnoshi` was still listed as a downstream consumer** in
  `overview.md` (prose and diagram) and
  `004-theme-palette-contract.md`. `state.md` recorded it as "not a
  consumer and never was" back in 2.2.x; the architecture docs never
  got the memo.

- **`overview.md`'s bundled-grammar table** still said AT&T syntax
  was "deferred" for `asm_x86_64` (ADR 0020 landed it in 2.3.2) and
  told `asm_aarch64` users to pass `--language` explicitly
  (`_detect_asm_flavor` has routed it automatically since 1.11.2).

- **`SECURITY.md`'s trust boundary** described `tokenize_source`'s
  arguments — a removed function. Now names
  `tokenize_stream_feed` / `tokenize_with_grammar`, and the
  API-misuse bullet records what 2.3.4 hardened. The same stale name
  appeared in a CI comment.

- **`state.md`'s "waiting on a future ADR" list** asked for "a
  `char_literal = true` default with 2-3 char lookahead" — that is
  ADR 0010, shipped in **1.2.1**, and set in seven grammars today.
  Removed, with a note. Python INDENT/DEDENT was filed in the same
  list while its own bullet said it was unnecessary; moved to an
  explicit "out of scope, not deferred" heading. **M4** was left
  unmarked while M5 and M6 beside it read "Landed" — M4 landed as
  `004-theme-palette-contract.md` plus `--theme=` / `--export-theme=`.

- **Grammar headers filing shipped work under "Known gaps"**:
  `lua.cyml` listed integer division `//` and the 5.3+ bitwise
  operators as gaps and then said both "IS in operators below";
  `elixir.cyml` listed heredocs as a gap ending in "Added below".
  Both now sit under explicit not-a-gap headings. `graphql.cyml`'s
  float bullet was *kept* — it is a real gap — but reworded to say
  what it actually is (the scanner-wide float limitation, not a
  graphql decision).

- **`html.cyml` proposed "a regex-y attribute tolerance"** for
  `<script type="module">`. The design spec rules regex out of
  grammar files deliberately ("performance cliffs and grammar
  authors debugging regex engines"), so that pointed a future
  maintainer at a decision already made. Reworded toward the shape
  that fits — a prefix-plus-scan-to-`>` compose start.

- **README's Install block led with `pkg install vyakarana`**, a
  command that does not exist. From-source now leads; the package
  manager is a commented-out "NOT yet available" line.

### Notes

- **Floats are the one visible rough edge in the new grammar.**
  `OPENQASM 2.0;` — the header every file opens with — tokenizes as
  `number(2)` + `punctuation(.)` + `number(0)`. That is not an
  openqasm decision: the scanner has no float support at all
  (`src/grammar.cyr` understands `number_decimal`, `number_0x`,
  `number_0b`, `number_0o` and nothing else), so css, scss,
  protobuf, java and graphql carry the identical gap. Coverage and
  the zero-error bar hold. Removing `.` from punctuation would make
  it *worse* — the `.` would become `TK_ERROR`. A `number_float`
  default touches all 46 grammars and wants its own ADR; it is now
  tracked in `state.md`'s cosmetic-only list rather than buried in
  one grammar header.

- **The 2.3.4 audit's three deferred code items are unchanged and
  still open**: streaming chunk-invariance (9 of 14 corpora), the
  unbounded compose hold that turns `VYK_STREAM_CAP` into a
  total-input ceiling, and the `Token.start`/`len` u32 width
  decision. All three are ADR-and-minor-bump work; see
  `docs/development/state.md` §Next up.

## [2.3.4] — 2026-08-20

**Hardening + security sweep.** First full audit since 2.1.x — all of
2.2.x and 2.3.x had shipped without one. 14 defects fixed across
memory safety, silent truncation, streaming correctness, and language
detection; full write-up with reproductions in
[docs/audit/2026-08-20-2.3.x-hardening-audit.md](docs/audit/2026-08-20-2.3.x-hardening-audit.md).
No token kind, no `Token` layout change, no public-API signature
change. 898/898 tests, smoke OK, lint+fmt exit 0, fuzz 4/4.

Two themes ran through nearly every finding, and both are worth
carrying forward:

- **Silent degradation was the default failure mode.** Oversize
  source, oversize grammars, failed allocations and >4 GiB stream
  offsets all produced *plausible wrong output with exit 0*. Four
  fixes below turn silence into a loud error.
- **The gates asserted the right things on inputs too narrow to
  exercise them.** `fuzz/streaming.fcyr` has asserted chunk-
  invariance since 2.1.4 and passes — while 9 of 14 real corpora
  violate it. Same root cause the 2.3.2 `TK_ERROR` audit named, now
  hit twice.

### Fixed

- **`vyk` silently truncated any file over 1 MiB.** `file_read_all`
  stops at `maxlen` and nothing checked for it, so a larger file was
  tokenized to its prefix and reported success. Measured: a
  1,500,027-byte script exited 0 with an empty stderr and ~450 KB —
  30% of the file — discarded; the coverage invariant stopped holding
  at the cut point with no signal. Now a hard error (exit 3) naming
  the limit. Largest accepted file is 1,048,574 bytes, because a read
  of exactly `maxlen` cannot be distinguished from a truncated one.
  Closes **FINDING-003**, open since 2026-04-23.

- **Streaming a document with an embedded block hung.**
  `_stream_compose_prefix_hold` ran an O(`n_temp`) "is this byte
  already emitted" scan for *every byte position* and then the cheap
  `memeq` start-marker test — both conditions must hold, so the
  ordering was pure cost — and the whole function was called **twice
  per drain with identical arguments**. Valid HTML with one inline
  `<style>` block, fed in 4 KB chunks: 16 KB took 1,893 ms and 32 KB
  took 19,644 ms, growing ~O(N^2.3–2.9); a 128 KB stylesheet
  extrapolated to ~30 minutes. Now 32 ms and 89 ms — **59× and
  221×** — with growth ~O(N^1.6). The unterminated-`<style>` case
  went from 28,399 ms to 100 ms at 32 KB (**284×**) and from
  "did not finish in 90 s" to 310 ms at 64 KB. Both changes are
  semantically neutral: the chunk-invariance sweep returns
  byte-identical results before and after. Affects html, markdown,
  vue, svelte and cyml — i.e. what `owl` and `vidya` stream.

- **Chunked streaming closed strings on escaped quotes.** The
  pending-pair `scan_resume` back-off subtracts `elen - 1`, which is
  **zero** for the single-byte close markers JSON and most string
  rules use. A buffer ending on `\` resumed past it, so the next
  feed's `"` was read without its escape. On
  `tests/corpus/concept.json` at chunk=3, `"Scanning until '\"' —
  breaks on escaped quotes"` came back as a 19-byte token instead of
  50, and everything after it was mis-tokenized. Now backs off over
  the trailing *run* of escape bytes — the run start always begins a
  fresh pair, so this is sound where a one-byte back-off would
  mis-pair `\\`. JSON is now chunk-invariant at every tested chunk
  size.

- **Shebangs with interpreter arguments failed detection entirely.**
  `_detect_shebang` scanned the whole line for the last `/` or space,
  so any argument captured the interpreter word: `#!/bin/bash -e`
  resolved to `-e`. `#!/bin/bash -e`, `#!/bin/sh -eu`,
  `#!/usr/bin/python3 -u` and `#!/usr/bin/env -S python3 -u` all
  exited 4, "no grammar matched" — `-e` and `-eu` are ordinary, so
  extensionless shell and python files were rejected wholesale. Now
  takes the basename of the first word and steps over `env`'s own
  options. Seven regression cases added to `scripts/smoke.sh`.

- **One-byte out-of-bounds read in `_ds_scan_tag`.** The first `if`
  incremented `p`, the second re-read `load8(src + p)` at the new
  position **without re-testing `p < src_len`**, so a fence tag
  running to the end of the buffer read `src[src_len]`. Value-neutral
  — the function returns `src_len` either way — but a genuine OOB
  read that faults when `src_len` ends on a page boundary. `vyk` hid
  it by NUL-terminating at `buf[n]`; `tokenize_with_grammar` is
  public surface and an exactly-sized caller buffer is exposed.
  (`_ds_scan_to_lf` looks like the same shape but is safe: it
  increments last.)

- **Stream offsets past 4 GiB wrapped silently.** `Token.start` /
  `len` are u32 (ADR 0002) but `abs_offset` is an i64 accumulating
  over every byte fed. Verified: pushing start `4294967301` reads
  back as `5`. Past 2³² every offset wraps and consumers index
  unrelated bytes with no error. `tokenize_stream_feed` now returns
  `VYK_ERR_OVERFLOW` instead. Widening `Token` needs an ADR and a
  minor bump, so this is the patch-safe half — refuse the input
  rather than corrupt the output. See §Notes for how this finding
  went untracked for four minor lines.

- **Oversize grammars were parsed truncated.** The blob path clamped
  to `GRAMMAR_FILE_CAP - 1` (FINDING-007's fix — memory-safe, but it
  then parsed a grammar cut mid-rule as if complete) and the file
  path had no check at all. A truncated grammar yields a tokenizer
  that is subtly wrong, which is worse than one that is absent. Both
  paths now refuse. Unreachable today — largest bundled grammar is
  6,722 B against a 32,768 B cap — so this is defence for the day one
  grows. All 45 still register.

- **`alloc()` return values were unchecked** at four sites; `alloc`
  returns 0 on OOM, on a negative size, and past `ALLOC_MAX` (2 GiB),
  so a failed grow stored a NULL data pointer and the next push wrote
  through it. Guarded in `tokenbuf_new`, `_tokenbuf_grow`,
  `_stream_grow` and the `tokenbuf_push` path. Closes
  **FINDING-002**, open since 2026-04-23. `tokenbuf_push` **keeps its
  always-`0` return** — it ships in `dist/vyakarana.cyr`, so a status
  return would silently change meaning for consumers that test it; on
  failure it drops the token rather than corrupting the heap.

- **Integer overflow in `tokenize_stream_feed`.** `len + n + 1` wraps
  i64 negative for an absurd `n`, making `_stream_grow`'s
  `cap >= needed` trivially true — it returned success without
  growing and the copy ran off the end of the buffer.

- **`tokenize_stream_drain` over-reported `emitted`**, counting
  tokens that `tokenbuf_push` dropped. `emitted` is what callers use
  to decide whether more tokens are available; now counted from
  `tokenbuf_count` across the loop.

- **`tokenize_stream_free` poisoned `pending_idx` to `0`**, but the
  "none" sentinel is `-1` and `0` is a valid pair-rule index. `free`
  zeroes every field deliberately and two sites rely on that, so this
  one field broke the poison contract. Currently unreachable —
  drain's `buf_len == 0` return and `_stream_grow`'s `cap <= 0` guard
  both fire first — but relaxing either would expose
  `vec_get(pair_rules, 0)` on a NULL grammar.

- **Pull-adapter accessors** `_kind` / `_start` / `_len` lacked the
  `s == 0` and `staging == 0` guards `_next` and `_discard_consumed`
  already have, and indexed `idx = -1` before the first `_next` — a
  12-byte read *before* the tokenbuf allocation. They return 0 now,
  which cannot affect a correct consumer.

### Changed — stale text removed or corrected

The maintainer asked for a deferral-language audit specifically:
every "for now" / "not yet" / "TODO" / "known gap" / "future ADR"
across `src/**`, `grammars/*.cyml`, `docs/**` and the root docs was
classified real-pending, stale, or misphrased.

**Mostly legitimate.** "Known gaps" appears in 39 grammar files and
"stand-in" in 34 — ADR-0006 scope documentation, left alone. All 22
"vidya doesn't ship an X reference sample yet" claims were checked
against `vidya/content/lexing_and_parsing/` and **all 22 are still
accurate**.

**Stale — removed**, each verified against the same file's own rules:

- `c.cyml`, `rust.cyml`, `zig.cyml`, `go.cyml` all still described
  char/rune literals as splitting into three operator tokens and
  proposed a `char_literal` ADR as future work. ADR 0010 shipped and
  `char_literal = true` is set in every one of them.
- `go.cyml` called the backtick raw-string rule a "trivial follow-on"
  — the rule is at `go.cyml:133`. `zig.cyml` said `\\` multi-line
  strings "would need a new line-rule shape" — it is at
  `zig.cyml:145`. `kotlin.cyml` (rule at :145), `sql.cyml` (:196) and
  `ocaml.cyml` said the same about backtick identifiers and
  polymorphic variants. `scss.cyml` said `%placeholder` "would need
  `%` in ident_start or operators"; `%` is in operators.
- `asm_x86_64.cyml` said AT&T operand sigils were "punted to a future
  ADR" — ADR 0020 landed them in 2.3.2. `asm_aarch64.cyml` told ARM
  users to always pass `--language` and called content-based
  detection a "future pass (1.13.0)"; it landed in 1.11.2.

**Misphrased — reworded** so they stop advertising pending work:
`src/theme.cyr` predicted a theme-file format "likely in 1.11.0"
(export shipped in 1.12.1/1.13.0; import does not exist and nothing
has asked for it); `src/main.cyr` said "M5's streaming tokenizer will
remove this ceiling" and `default_scanner.cyr` anchored an
optimization to "M5 benchmark time" — M5 landed in 2.0.0–2.0.2;
`rust.cyml`'s "Good enough for now"; `c.cyml`'s "ADR-worthy later".

`cyrlint` reports **0 untracked deferrals** across every hand-edited
source file. Removing the stale text shrank the embedded grammar blob
from 217,790 to 215,902 bytes.

- **Four present-tense references to `tokenize_source`** — removed in
  2.0.0 — corrected in `src/token.cyr`, `src/main.cyr` and
  `src/grammar.cyr` (×2). Historical references that say "was
  removed" were left as they are.

- **`CLAUDE.md`'s frozen-API rule named `tokenize_source`**, so the
  actual 2.x contract was unguarded. It now names the
  `tokenize_stream_*` surface and notes that
  `tokenize_source_handcoded` is a diagnostics oracle outside the
  rule.

- **`docs/development/state.md`'s cross-repo section** said the 2.3.0
  bundle was "byte-identical apart from its version header, so
  bumping [consumers] buys nothing". True when written — 2.2.3 →
  2.3.0 is literally 2 changed lines — but 2.3.1 and 2.3.2 landed
  real grammar fixes after it. Measured: **2.2.3 → 2.3.3 is 241
  changed lines, +19,565 bytes**. Corrected, with the measurement.

### Added

- **`scripts/smoke.sh`** gained two regression groups: oversize input
  must exit 3 with a diagnostic and emit nothing (and the largest
  accepted size must still tokenize with the coverage invariant
  intact), and seven shebang forms with interpreter arguments must
  route to the right grammar. Both groups were confirmed to **fail
  against the pre-fix binary** — they have teeth.

- **`docs/audit/2026-08-20-2.3.x-hardening-audit.md`** — full audit
  with reproductions, the chunk-invariance baseline table, the
  clean-check list, and prioritized follow-ups.

### Notes

- **The audit ledger lost a finding, and it was the one that
  mattered.** `2026-04-23-audit.md` defines **FINDING-005** as
  "`Token.start` / `Token.len` are u32". Both the 1.13 and 2.1.x
  carryover tables instead record FINDING-005 as
  "`_sanitize_for_stderr` truncates at first control byte". That
  description is *also* wrong about the code — the sanitizer replaces
  control bytes with `?` and does not truncate; verified:
  `--bo<ESC>[31mgus<BEL>TAIL` echoes as `--bo?[31mgus?TAIL`, full
  string preserved, ANSI defanged. So the ledger carried a phantom
  open finding for two audits while the real FINDING-005 fell out of
  tracking. Its LOW rating rested on "practical file sizes don't
  approach this" — true when the only entry point was capped at
  1 MiB, invalidated the moment 2.0.0 shipped a streaming API whose
  header advertises "Total input can exceed this freely". Nobody
  re-rated it because its ID was occupied. **Rule going forward:** a
  carryover table copies the finding's *title* verbatim, never a
  re-description, and an architectural rewrite re-rates the findings
  whose preconditions it changes.

- **Streaming is not chunk-invariant, and that is a documented
  contract.** `fuzz/streaming.fcyr` states it plainly: "any chunking
  strategy produces the same (kind, start, len) tokens as a
  single-shot feed". A differential probe over the real corpora — one
  feed vs 7 chunk sizes, comparing every token — finds it violated in
  9 of 14 grammars: cyml 7/7 chunk sizes differing, markdown 5/7,
  html 5/7, python 5/7, rust 4/7, go 4/7, vue 3/7, css 1/7, toml 1/7;
  json, shell, yaml, typescript, javascript and cyrius are clean. The
  **coverage invariant holds throughout** — no bytes are lost — but
  token boundaries shift with chunk size, so a streaming consumer
  gets a different tokenization from a whole-buffer one. The escape
  fix above closed json; at least two causes remain
  (`_stream_is_trailing_complete` matching *any* same-kind pair
  rule's end marker, and compose-region routing not surviving chunk
  boundaries — which is why cyml, the grammar 2.3.1 was written for,
  is the worst row). Not fixed here: three interacting causes in the
  drain path, and changing token boundaries is observable behaviour,
  i.e. ADR-and-minor-bump territory. Measured identically against the
  pre-audit tree, so this is long-standing, not a 2.3.4 regression.

- **A held compose opener turns `VYK_STREAM_CAP` into a total-input
  ceiling**, contradicting `src/tokenize.cyr`'s "Total input can
  exceed this freely". Isolated directly: with no compose opener, the
  same grammar and bytes accept **32,768,000 bytes** — 2× the cap —
  with `live_buf_len` compacting to 1; with an unterminated `<style>`
  fed first, the buffer grows monotonically until feed returns
  `VYK_ERR_OVERFLOW` permanently. Holding the body is semantically
  required (the scanner refuses to half-consume a compose rule whose
  end marker is absent), so the fix is to *bound* the hold and fall
  back to emitting the body as `TK_STRING` — an observable-behaviour
  decision that needs an ADR.

- **No `openqasm` grammar.** `vidya` ships
  `content/lexing_and_parsing/openqasm.qasm` and renders its samples
  through vyakarana; 11 of its 12 tokenize cleanly and that one exits
  4. Adding a grammar is feature-sized (corpus, registration, and the
  hardcoded `45` in `fuzz/grammar_load.fcyr`), so it is not folded
  into a hardening patch.

- **Clean checks, no findings:** `load8` zero-extends (verified:
  `0xFF → 255`), so the 256-byte char-class table is in-bounds for
  every input byte, and no grammar feeds a high byte into a
  char-class spec (all non-ASCII in `.cyml` files is in comments);
  the CYML escape decoder's sizing and writing loops advance
  identically; `detect.cyr` is bounds-clean apart from the shebang
  logic error; there is **no dead code** (all eight functions
  unreachable from the CLI are live library surface, test-suite or
  fuzz entry points); no command-injection or path-traversal vector.

## [2.3.3] — 2026-08-20

**Toolchain catch-up: pin `6.5.4` → `6.5.32`, and the first cut
whose `lint + fmt` gate is actually green.** No source-behaviour
change — no token kind, no `Token` layout change, no public-API
change, no grammar edit. 898/898 tests, smoke OK, all 45 grammars
unchanged.

The bump is measurably inert. Building the *same* tree with
`6.5.4`'s and `6.5.32`'s `cycc` produces **byte-identical**
binaries (396,888 both), and `cyrius bench` under the two
compilers agrees within run-to-run noise on all eight rows. The
only size movement is the stdlib snapshot itself: 392,472 →
396,888 bytes (+4,416, +1.1%), 343 → 367 unreachable fns, because
`6.5.32`'s stdlib is slightly larger than `6.5.4`'s. Nothing in
`src/` needed a dialect fix to cross four minor lines.

### Changed

- **Toolchain pin `6.5.4` → `6.5.32`** in `cyrius.cyml`. CI reads
  the pin as its single source of truth, so no workflow edit is
  needed.

- **Vendored `lib/` re-cut at the new pin.** `rm -rf lib &&
  cyrius deps`, per CLAUDE.md §Gates — a plain `cyrius deps`
  treats a present `lib/<mod>.cyr` as satisfied and would have
  left the tree at its `6.5.4` vintage. All 27 vendored modules
  are byte-identical to
  `~/.cyrius/versions/6.5.32/lib`; 17 of them changed content:
  `alloc`, `args`, `assert`, `atomic`, `fmt`, `fnptr`, `fs`,
  `io`, `result`, `string`, and all seven `syscalls*` variants.

- **New downstream artifact: `dist/vyakarana.deps`.** `cyrius
  distlib` at 6.5.32 emits a sidecar next to the bundle listing
  the 11 stdlib leaves the fold needs in scope; 6.5.4's `distlib`
  did not produce one. Its own header says it is *consumed by
  `cyrius deps`*, so it must ship alongside `dist/vyakarana.cyr`
  — a consumer pulling `[deps.vyakarana] modules =
  ["dist/vyakarana.cyr"]` gets the bundle without its stdlib
  manifest otherwise. Tracked in git for the same reason the
  bundle is, and deliberately **not** added to `.gitignore`.

### Fixed

- **`sh scripts/lint-fmt.sh` exits 0.** It exited **1** at
  `2.3.2` and at each of the six commits before it — back through
  `09111d0` — with `src/grammar.cyr`, `src/tokenize.cyr` and
  `src/grammars/default_scanner.cyr` all failing `fmt --check`.
  The drift reproduces under the *outgoing* `6.5.4` formatter, so
  it was not a `6.5.32` regression; it was a red release gate
  that CLAUDE.md §Closeout calls mandatory and that CI gates.
  Purely whitespace — `fmt` re-indents wrapped call arguments to
  a 2-space hanging indent (26 lines across the three files). No
  token stream changes.

- **`cyrlint` is fully quiet.** `src/theme.cyr:24` carried an
  untracked `for now` deferral. It was never a deferral: the
  `i64` theme handle is a permanent choice, and the very next
  sentence already gives the reason (Cyrius enums consume
  `gvar_toks` slots). Reworded rather than `#skip-lint`-ed, so
  the comment stops advertising work that was never pending.
  Pre-existing under both pins; `cyrius lint` reports it without
  failing, so `lint-fmt.sh` never caught it.

### Notes

- **The project `lib/` is inert at build time on `6.5.32`.**
  `cycc` resolves stdlib from `~/.cyrius/versions/<pin>/lib`, so
  the pin — not the vendored tree — decides what gets compiled.
  Verified directly: appending garbage to `lib/str.cyr` and
  rebuilding still exits `OK`, while changing only the pin moves
  the binary by 4,416 bytes. Keeping `lib/` synced still matters
  (it silences the `shadow lib` warning, and CI populates it on a
  fresh checkout), but it is no longer the thing under test.
  CLAUDE.md's §Gates note claimed the inverse — that a stale
  `lib/` makes the pin ignored — and has been corrected.

## [2.3.2] — 2026-07-31

**37 grammars stop erroring on valid syntax.** A sweep of every
printable ASCII byte (0x20–0x7E) through all 45 bundled grammars
found 44 emitting `TK_ERROR` for at least one character. Not all
of those were bugs — a backtick really is invalid in C — so each
character was adjudicated per language against that language's
actual syntax. [ADR 0020](docs/adr/0020-tk-error-adjudication.md)
records the rule used. Patch rather than minor, on the same
reasoning as 2.3.1: no token kind, no `Token` layout change, no
public-API change, no new rule type — incorrect output made
correct.

Measured on real source from `/usr/lib`, `/usr/share`,
`/usr/include` and the cargo registry rather than hand-written
samples. Files with at least one error token, before → after:
html 38/40 → 0, javascript 11/40 → 0, typescript 9/40 → 0,
yaml 8/40 → 0, shell 7/40 → 0, zig 5/40 → 0, xml 5/39 → 0,
go 4/40 → 1 (binary testdata carrying a `.go` suffix),
cpp 2/40 → 0, css 1/40 → 0.
`/usr/lib/go/src/runtime/race_amd64.s` went 91 → 0.

### Fixed

- **Backtick-delimited regions.** `shell` and `ruby` backtick
  command substitution — ``PROGNAME=`basename $0` `` — is
  ordinary, extremely common syntax and emitted two error tokens
  per use. Also `crystal` and `php` (both inherit the form),
  `makefile` and `dockerfile` (recipe and `RUN` bodies are
  shell), `go` **raw string literals** (every struct tag,
  `` `json:"name"` ``, was a run of error tokens), `kotlin` and
  `swift` backtick-escaped identifiers, `sql` MySQL quoted
  identifiers, and `ocaml` polymorphic-variant tags (`` `Foo ``).
  Delimited regions use rules, not bare operators; command
  substitution follows the `kind = "string"` precedent
  `grammars/julia.cyml` already set.

- **Assembly, both targets.** `asm_x86_64` rejected `$`, which
  prefixes **every AT&T-syntax immediate** (`movq $60, %rax`) and
  every Plan 9 frame size (`TEXT f(SB), $0-8`); `@`, which
  suffixes relocations (`call printf@PLT`, `sym@GOTPCREL`); and
  `\`, which references a `.macro` parameter. `asm_aarch64` had
  the same `@` and `\` holes (`_setjmp@GOTPAGE`). None of it was
  caught because `tests/corpus/asm_x86_64.s` is `.intel_syntax
  noprefix` — a dialect that uses no `$` at all. `asm_x86_64`
  also gained the `//` and `/* */` comment rules its aarch64
  sibling already had: it claims the `.S` extension, which means
  "C-preprocessed", and real `.S` files use `//` freely.

- **Operators that were simply missing.** `haskell` `$` (the
  function-application operator, one of the most-used in the
  language); `rust` `@` pattern bindings and `macro_rules!`
  internal-rule sigils; `julia` `'` postfix adjoint (`A'`);
  `javascript` / `typescript` `#` private class fields and `@`
  decorators; `csharp` `#` preprocessor directives (`#if DEBUG`,
  `#region`, `#nullable`); `swift` `#` directives (`#if os(iOS)`,
  `#available`, `#Preview`) and `\` key paths (`\Person.name`);
  `scss` `%` — both the placeholder-selector sigil and the
  percent unit, the same fix `css` got at 2.1.1 and scss missed;
  `css` / `scss` `\` selector escapes (`.w-1\/2`); `nix` `~`
  home-relative paths; `powershell` `\` in bare Windows paths;
  `graphql` `.`, `+` and `-` for negative ints and signed
  exponents; `elixir` single-quoted charlists; `zig` `\\`
  multiline string literals (275 error tokens across a 40-file
  sample); `llvm_ir` `$` comdat names; `toml` `:` in RFC 3339
  datetimes; `dockerfile` `%`.

- **Char-literal escape fallbacks.** Where `'` opens a char
  literal rather than a string, `'` and `\` are now operator
  fallbacks in `cpp`, `crystal`, `csharp`, `java`, `kotlin`,
  `swift` and both asm grammars. [ADR 0010](docs/adr/0010-char-literal-default.md)'s
  scanner models `'C'`, `'\C'` and `'\xHH'`; the four-hex form
  `'A'` — valid Java, C# and Kotlin — fragmented into three
  error tokens without them. `grammars/c.cyml` already carried
  both entries; the rest had diverged from it. `cpp` also needed
  `'` for C++14 digit separators (`1'000'000`) and `\` for the
  line continuations every multi-line macro relies on.

- **Free-text formats.** `html`, `xml`, `vue`, `svelte`, `yaml`
  and `ini` rejected characters that are ordinary content:
  `<p>50% off &mdash; $5 &amp; more! a|b ~ c</p>` produced five
  error tokens. Element content, attribute values, template text,
  YAML plain scalars and INI values are arbitrary characters.
  `$HOME` in CI YAML — 29 hits in a 40-file sample — was the
  single most common instance.

- **Non-ASCII identifiers and scalars.** Nine grammars never set
  `unicode_ident`, so every byte of a non-ASCII identifier became
  its own error token: `const café = 1` (valid JavaScript),
  `café = 1` (valid Python 3, PEP 3131) and `let café = 1` (valid
  Rust since 1.53) each produced two. Flag added to
  `javascript`, `typescript`, `python`, `rust`, `shell` and
  `yaml`. This is the non-ASCII half of the same bug class and
  sits outside the printable-ASCII sweep that found the rest;
  `json`, `toml` and `cyrius` were left alone, since non-ASCII
  outside a string genuinely is invalid there.

### Unchanged — deliberately

- `c`, `cyml`, `cyrius`, `json`, `lua`, `protobuf` and
  `terraform` came through the audit untouched: every byte they
  reject really is invalid in those languages, and they tokenize
  real-world samples with zero errors today. `python` is a
  half-case — its printable-ASCII rejections (`!`, `$`, `?`,
  `` ` ``) are all correct and stand; the file was edited only
  for `unicode_ident`. `markdown` was fixed in 2.3.1.
  Negative probes assert `$` still errors in `json` and `lua`,
  and backtick still errors in `c`, `python` and `cyrius`, so a
  later blanket "add every byte" change cannot pass the gates.

### Added

- **48 probes** in `tests/vyakarana.tcyr` (test group "2.3.2
  `TK_ERROR` holes"), 850 → **898 passing**. Each is the smallest
  piece of genuine source the pre-2.3.2 grammar rejected, plus a
  `tb_error_count(tb)` helper and the negative probes above.
- **Corpus coverage for 29 ADR-0006 stand-ins.** `smoke.sh`
  enforces a zero-error bar per corpus, so these are a second
  independent gate — verified load-bearing by reverting
  `grammars/ruby.cyml` and confirming smoke fails on
  `tests/corpus/concept.rb`. The vidya-backed corpora (shell, go,
  rust, python, zig, typescript, both asm) are left alone per
  [ADR 0001](docs/adr/0001-corpus-sync-policy.md) — they re-sync
  by `cp` — so those grammars are covered by probes only.
- [ADR 0020](docs/adr/0020-tk-error-adjudication.md) — the rule
  for when `TK_ERROR` is correct and when it is a hole, the
  three-tier fix preference, and what was deliberately left
  erroring.

## [2.3.1] — 2026-07-31

**CYML finally parses as CYML.** The grammar for vyakarana's own
native format merged TOML and markdown into one rule set instead
of routing each half, which mis-typed exactly the things a CYML
body exists to hold. Patch rather than minor: no token kind, no
`Token` layout change, no public-API change — incorrect output
made correct.

### Fixed

- **CYML markdown bodies are routed to the markdown grammar**
  ([ADR 0019](docs/adr/0019-compose-region-rule.md)). Through
  2.3.0 a body's `# Heading` matched the TOML `#` line-comment
  rule and came back as one `comment` token spanning the line,
  and a ` ``` ` fence met the backtick pair rule — the third
  backtick opened a span that swallowed the whole code block into
  a single `string`, info string and all. A ` ```cyrius ` block
  inside a CYML body now routes two composition levels deep and
  yields real `fn` / `return` keywords.

  `grammars/cyml.cyml` had named composition as the proper fix
  since 1.9.0 and called the union rule set a stopgap.
  Composition shipped in 1.11.0; cyml was never migrated. Twelve
  minor releases, on the format this repo's own 45 grammar files
  are written in.

- **`markdown` no longer emits error tokens for ordinary prose.**
  `"`, `'` and `$` were in neither the operator nor the
  punctuation list, so they fell through to `TK_ERROR`. Any
  markdown containing a quotation mark, an apostrophe (`It's`) or
  a dollar sign made `vyk` exit 1 — this repo's own `README.md`
  tripped it 8 times, `CONTRIBUTING.md` 21. Quotes and
  apostrophes join `,` `;` `.` as punctuation, `$` joins `@ % ^ &`
  as an operator. Pre-existing and independent of the CYML work;
  found because routing CYML bodies to markdown surfaced it.

### Added

- **`match = "compose_region"` rule type**
  ([ADR 0019](docs/adr/0019-compose-region-rule.md)) — routes an
  open-ended region through a named inner grammar. Two properties
  ADR 0013's `compose` cannot provide, both of which CYML needs:
  `end_before` is a **lookahead** terminator left unconsumed for
  the outer grammar (so the `[[entries]]` that ends a body still
  tokenizes as TOML), and reaching **EOF** without the terminator
  is a normal ending rather than a failure (so a file's last body,
  always EOF-terminated, is routed at all). `compose` consumes its
  `end` and emits nothing when the marker is absent.

- `tests/corpus/phase_d.cyml` — a byte-for-byte vidya snapshot
  ([ADR 0001](docs/adr/0001-corpus-sync-policy.md)) of
  `cyrius/field_notes/mabda_v3_gpu/phase_d.cyml`, 229 lines
  carrying real fenced blocks. The existing
  `tests/corpus/dependencies.cyml` has neither a body heading nor
  a fence, which is the entire reason this survived: every gate
  was green because nothing in the corpus exercised the gap. Ten
  new `tcyr` probes lock the heading, terminator, EOF and fenced
  cases directly.

### Changed

- **`---` in a CYML file is now `punctuation`, was `operator`.**
  It is the start marker of a compose region, so it takes the
  same kind `compose` gives `<style>`. This is the cut's one
  visible token-output change.
- `GRAMMAR_SIZE` 176 → 184 bytes for the new
  `compose_region_rules` vec. Internal to `src/grammar.cyr`, not
  part of any published contract.

### Known gaps

- A CYML body line beginning with `[` at column 0 ends the region
  early — `end_before` is a literal `\n[`, not a line-anchored
  TOML-header match, so a markdown link-reference definition
  (`[1]: https://…`) hands the rest of the body back to the header
  rules. Indented or inline `[` is unaffected. Same class of
  documented literal-prefix limit as `<script>` vs
  `<script type="module">` (ADR 0013).
- A sweep of every printable ASCII byte through all 45 grammars
  found 44 with at least one character that yields `TK_ERROR`.
  Many are correct — a backtick genuinely is invalid in C — but
  some are not: backtick command substitution is standard in both
  `shell` and `ruby` and currently errors. Only the `markdown`
  holes are fixed here; the rest need per-grammar judgment against
  each language's real syntax and are left for their own pass.

## [2.3.0] — 2026-07-31

**Toolchain catch-up.** Moves the pin `6.1.24` → `6.5.4`, four
minor lines in one step. Minor rather than patch because the bump
required source changes: the test suite did not compile, and
`cyrius deps` did not resolve, at *either* pin. No public-API,
token-layout, or grammar changes; 45 grammars and 4/4 fuzz
harnesses unchanged, and the test suite is green at 840/840 for
the first time since the defects below were introduced.

### Changed

- **Toolchain pin `6.1.24` → `6.5.4`** in `cyrius.cyml`. Local
  devs run `cyriusly use 6.5.4`. Every remaining declared stdlib
  module (`syscalls`, `alloc`, `fmt`, `io`, `fs`, `str`,
  `string`, `vec`, `args`, `hashmap`, `assert`) resolves in
  6.5.4; all five gates plus `cyrius fuzz` and `cyrius bench`
  are green.
- **Vendored `lib/` re-cut from the 6.5.4 snapshot.** The tree on
  disk was a 6.0.x-vintage snapshot that predated both the 6.1.24
  pin and this one — `cyrius deps` treats an already-present
  `lib/<mod>.cyr` as satisfied and never refreshes it, so the
  pinned stdlib had been silently ignored at build time since
  2.2.2. A fresh checkout is now required to re-vendor: `rm -rf
  lib && cyrius deps`.
- Dropped `agnoshi` from the downstream-consumer list in
  `cyrius.cyml`'s `[lib]` comment. The actual consumers declaring
  `[deps.vyakarana]` are `owl`, `cyim`, and `vidya`; agnoshi has
  no vyakarana reference and has not had one.

### Fixed

- **`cyrius deps` failed on a fresh checkout** because `[deps]
  stdlib` listed `"cyml"`. The module was not deleted — it was
  **folded into the `bayan` bundle at 6.1.24**, where its 17
  `cyml_*` symbols live today; what disappeared is the
  standalone `lib/cyml.cyr` the deps list resolves against
  (present through 6.1.23, gone at 6.1.24). So 2.2.3's own pin
  move is what broke it: from that cut on, CI's "Resolve
  dependencies" step could not have passed on a clean checkout,
  and the local build only worked because the stale `lib/` held
  the last surviving copy of `cyml.cyr`.

  Removed rather than re-pointed at `bayan`, because the entry
  was vestigial either way — the grammar loader parses
  `grammars/*.cyml` with a purpose-built scanner in
  `src/grammar.cyr` (deliberately "not a general CYML/TOML
  implementation", per its header) and has never called a
  `cyml_*` symbol. Declaring `bayan` would vendor an unused
  module. Adopting bayan's parser in place of the hand-rolled
  one is a live design question, but it changes the grammar
  loader's behaviour and belongs in an ADR, not a pin bump.
- **`cyrius test` failed to compile** with `duplicate variable`
  errors. Cyrius rejects a second `var NAME` bound in the same
  lexical block, and `tests/vyakarana.tcyr` is one 3,100-line
  `fn main()` in which eleven names were re-declared across test
  sections. Renamed the later declarations to section-scoped
  names (`tb_css1-3` / `src_css1-3` for the CSS block, `gc_st`
  for the stress block, `tb_sr1-3` for the streaming block,
  `saw_tf_arrow` for the Terraform block). Pure renames — no
  assertion, input, or expected value changed.

  These predate this release. They reproduce identically under
  the outgoing 6.1.24 pin *and* under 6.0.3, so both 2.2.3 and
  2.2.2 shipped with a red test gate — long enough that
  `docs/development/state.md`'s "840/840 tests passing" claim had
  gone stale without anyone re-running the gate. The
  compiler under-reports them — error recovery swallows the
  statement after each duplicate, so only 4 of the 11 surfaced
  in any single run, along with a spurious `undefined variable
  'gc'` cascade. Do not drive this class of fix from compiler
  output alone.

### Verified rather than assumed

- **Zero stdlib removals** across the declared module set between
  the 6.1.24 and 6.5.4 snapshots. The only signature changes are
  added `: Str` annotations on `lib/fs.cyr` path/extension
  helpers, none of which vyakarana calls.
- **`dist/vyakarana.cyr` is byte-identical** to the 2.2.3 bundle
  apart from its version header — no downstream churn for `owl`,
  `cyim`, or `vidya`, all three of which still pin `tag =
  "2.2.3"`.
- **No benchmark regression.** All 8 rows in
  `tests/bcyr/vyakarana.bcyr` are flat or faster than the 2.2.1
  baseline, well inside the 20% watch threshold. `build/vyk` fell
  390,784 → 371,472 bytes.
- Byte-level input handling (`load8`/`store8` over `src + i`,
  `alloc` sizing, `file_read_all` capping) re-read against the
  6.5.4 stdlib; the coverage invariant holds on every corpus.

## [2.2.3] — 2026-06-10

**Toolchain pin bump.** Moves the pin `6.0.3` → `6.1.24`. No
public-API, token-layout, or grammar changes; 45 grammars,
840/840 tests, 4/4 fuzz harnesses unchanged.

### Changed

- **Toolchain pin `6.0.3` → `6.1.24`** in `cyrius.cyml`. Local
  devs run `cyriusly use 6.1.24`. All declared stdlib modules
  (`syscalls`, `alloc`, `fmt`, `io`, `fs`, `str`, `string`,
  `vec`, `args`, `hashmap`, `assert`, `cyml`) resolve in 6.1.24;
  all five gates (build, test, smoke, lint, fmt) green.

## [2.2.2] — 2026-05-27

**Modernization cut.** Bumps the toolchain pin 5.10.5 → 6.0.3 and
moves the vendored stdlib to the `cyrius deps` model used by the
sibling first-party libraries (`patra`, `sigil`). No public-API,
token-layout, or grammar changes; 45 grammars, 840/840 tests, 4/4
fuzz harnesses unchanged.

### Changed

- **Toolchain pin `5.10.5` → `6.0.3`** in `cyrius.cyml`. Local
  devs run `cyriusly use 6.0.3`. All declared stdlib modules
  (`syscalls`, `alloc`, `fmt`, `io`, `fs`, `str`, `string`,
  `vec`, `args`, `hashmap`, `assert`, `cyml`) resolve in 6.0.3.
- **Vendored `lib/` is now gitignored** ([ADR 0018](docs/adr/0018-vendored-stdlib-gitignored.md)).
  Previously 20 stdlib files were committed at the 5.10.5
  vintage; a checked-in `./lib/` shadows the version-matched
  toolchain snapshot, so the pin was effectively ignored at
  build time. `cyrius deps` now repopulates `lib/` from the
  pinned snapshot on each checkout. Untrack with `git rm -r
  --cached lib`.
- **CI / release install via the upstream `cyrius` installer.**
  `.github/workflows/{ci,release}.yml` previously did a manual
  `curl + tar + cp` that dropped the stdlib in a flat
  `~/.cyrius/lib`. 6.0.x reads the version-matched snapshot from
  `~/.cyrius/versions/<pin>/lib`, which only the upstream
  `install.sh` lays out — so `cyrius deps` can repopulate the
  now-gitignored `lib/`. The manual copy was harmless while
  `lib/` was committed; it would have broken the build on a
  fresh checkout once it wasn't. Pin still read from
  `cyrius.cyml` (no hardcoded version). Dropped a dead
  `matrix.installer` field. Matches `patra` / `sigil`.

### Fixed

- **`vyk --list-languages` printed pointer addresses on 6.0.x.**
  Cyrius 6.0 annotates `vec_get(v, idx): i64`, so the
  unannotated `println(vec_get(...))` in `print_list_languages`
  dispatched to the `println_int` overload. Bind the result
  through a `var name: cstring` local to land on the string
  overload. The bug was masked pre-2.2.2 by the committed 5.10.5
  `lib/` (untyped `vec_get`); surfaced once the 6.0.3 snapshot
  took over per ADR 0018.

### Docs

- ADR index (`docs/adr/README.md`) backfilled with the 0014–0017
  entries that were missing, plus the new 0018.
- Consumer-integration guide dep example bumped to `tag =
  "2.2.2"` and the stale "38 grammars" count corrected to 45.

## [2.2.1] — 2026-05-08

**Wrap-up cut for the 2.1.5 audit queue.** Resolves
FINDING-011 (compose-rule prefix buffering across chunks)
and lands the defensive `staging == 0` guard the audit
called for. Re-enables the random-split fuzz cases that
were skipped in 2.1.4 pending this fix. No public-API
changes; pure streaming-correctness work.

### Added

- **Compose-rule prefix buffering.**
  `_stream_compose_prefix_hold(g, buf, buf_len, temp_tb,
  n_temp)` walks every compose / compose_fenced rule's
  start marker and returns the count of trailing bytes
  that must be held back from commit. Two cases covered:
  (a) trailing bytes that match a *prefix* of a start
  marker (e.g., last 2 bytes of buf are `` `` ``, prefix of
  `` ``` ``); (b) full start matched mid-buffer with no end
  yet. Drain drops trailing temp_tb tokens whose extent
  overlaps the held region — they re-tokenize cleanly on
  the next feed once the rest of the marker arrives.
  Helper takes `temp_tb` so case (b) can skip positions
  that are *already* the start of an emitted compose
  TK_PUNCTUATION (e.g., markdown's emitted close marker is
  a complete `` ``` `` that would otherwise look like a
  fresh opener with no following close).
- **Defensive `staging == 0` guard in
  `tokenize_stream_discard_consumed`.** Filed in the
  2.1.5 audit; previously a use-after-free where `_free`
  zeroed staging would crash on
  `tokenbuf_drop_front(0, …)`'s `load64(tb + 8)`. One-line
  null check matching the rest of the streaming primitive.
- **Pair-pending guard against compose-prefix overlap.**
  When drain leaves a trailing partial pair-rule (string
  / block comment), it caches `(rule_idx, scan_resume)`
  for the fast path. 2.2.1 skips that caching when the
  partial overlaps the prefix-hold region — otherwise the
  pair fast path would race compose_fenced on the next
  feed, matching the nearest backtick instead of waiting
  for the full `` ``` `` open marker.
- **Skip-prefix-hold guard for committed compose ends.**
  The drain commit logic skips prefix-hold case (a) when
  the *last already-committed* token is a TK_PUNCTUATION
  matching a compose end marker — those bytes are claimed
  by the just-emitted compose pair and should not be
  re-interpreted as a partial upcoming opener.

### Changed

- **Streaming fuzz coverage re-enabled.**
  `fuzz/streaming.fcyr` now exercises HTML
  (`<style>` / `<script>` compose), Vue SFC, and Markdown
  (` ``` ` fenced) random-split cases. Pre-2.2.1 these
  were skipped because compose-rule START markers split
  across chunk boundaries lost the route. With the
  prefix-hold fix the byte-equivalence invariant holds
  across all 5 split shapes (2 / 4 / 8 / 16 / 32 chunks).

### Fixed

- **FINDING-011 (compose-rule prefix buffering).**
  Surfaced by 2.1.4's streaming fuzz; deferred from the
  2.1.5 audit. A chunk that ended mid-marker
  (`<sty` of `<style>`, ` `` ` of `` ``` ``) used to commit
  spurious tokens (a single `<` operator + `sty` ident,
  or a 2-byte inline-code TK_STRING) instead of waiting
  for the rest of the marker. The held-bytes pattern
  ensures the next drain re-scans those bytes against the
  full grammar instead.

## [2.2.0] — 2026-05-08

**Toolchain pin bump cyrius `5.10.0` → `5.10.5`.**
User-driven version refresh; pure pin change with no
vyakarana code modifications. All gates clean against the
new toolchain (836/836 tests, 4/4 fuzz harnesses, smoke +
lint OK, distlib regenerated). Cut as a minor (2.1.x →
2.2.0) because consumers pinning vyakarana need to know the
toolchain expectation moved.

### Changed

- **`cyrius.cyml`** — `cyrius = "5.10.5"` (was `"5.10.0"`).
  CI's release-tarball install will pull 5.10.5's complete
  bundle (binary + stdlib together) on every PR. Local
  developers should run `cyriusly use 5.10.5` to match the
  pin (per the captured agent-memory rule: pin is
  authoritative, local conforms — never the reverse).

### Stdlib drift inherited

The 5.10.0 → 5.10.5 cyrius release window includes stdlib
shape changes that vyakarana inherits via `cyrius deps`:

- `lib/string.cyr` `strlen` gained an explicit `: i64`
  return-type annotation and a word-at-a-time SWAR
  implementation (replaces 5.10.0's byte-at-a-time loop).
  Functionally equivalent.
- `lib/string.cyr` adds `println_int(n: i64)` as an
  overload-dispatch target for `println(strlen(...))`-style
  callers. vyakarana doesn't use it directly.
- `lib/str.cyr` `str_from`, `str_new`, `str_from_a`,
  `str_new_a` gained `: Str` return-type annotations.
  Behaviour unchanged; vyakarana doesn't use these.

None of these affect vyakarana's runtime behaviour — the
gates verify identical token output across both versions.

### Status

- **No code changes** in `src/`, `grammars/`, `tests/`, or
  `fuzz/`. Pure infrastructure cut.
- **Bundled grammars: 45** (unchanged from 2.1.5).
- **Tests: 836/836 passing** on 5.10.5. **Fuzz: 4/4 passing.**
- Open items from 2.1.5 audit (FINDING-011 compose-prefix
  streaming, defensive `staging == 0` guard, binary-size
  cap revisit) carry forward unchanged.

## [2.1.5] — 2026-05-08

Closes the 2.1.x window with the **post-2.1 security audit**.
0 new findings; FINDING-010 (fixed in 2.1.4) and FINDING-011
(deferred — compose-rule prefix streaming gap) recorded in
the carryover table. No code changes — pure audit.

### Added

- **`docs/audit/2026-05-09-2.1.x-closeout-audit.md`** —
  full surface review of every 2.1.x change. Per-function
  bounds analysis on `tokenbuf_drop_front`,
  `tokenize_stream_discard_consumed`, the
  `_stream_is_trailing_complete` tightening, the
  `detect_language` length-bucket refactor, and each of
  the seven new grammars. Buffer-cap semantics confirmed
  unchanged from the 2.0.x close. Streaming fuzz harness
  (2.1.4) called out as the most rigorous correctness
  check in the suite — already caught two bugs on its
  first run.
  **0 CRITICAL / 0 HIGH / 0 MEDIUM / 0 LOW (no new
  findings).**

### Status

- **2.1.x is closed.** Seven grammars added (PowerShell,
  Crystal, Julia, Vue, Svelte, Nix, Terraform); discardable
  pull-adapter staging; streaming-aware fuzz; trailing-
  complete heuristic tightened; closeout audit. Bundled
  grammar count: 38 → 45 across the window.
- Carryover findings table updated. FINDING-010 fixed in
  2.1.4 in-pass. **FINDING-011 (compose-rule prefix
  streaming gap) is the only deferred item** — picked up
  in the next streaming-opt cut.

### Recommendations carried forward

- **Defensive `staging == 0` check in
  `tokenize_stream_discard_consumed`** — one-line guard;
  matches the pattern used elsewhere; out of scope for
  2.1.5 but should land in the next opt cut alongside
  FINDING-011's fix.
- **Compose-rule prefix buffering** — required for
  FINDING-011; same opt cut.
- **Revisit the 1.13.0 binary-size soft cap** (300 KB).
  Predates ADR 0014's embedded-grammar design; binary now
  ~376 KB and rising with each grammar batch. Not a
  security concern; flagged for 2.x roadmap.
- **Toolchain pin discipline** — `feedback_cyrius_pin_authority.md`
  in agent memory now captures the rule (use `cyriusly use
  <pin>`; never bump `cyrius.cyml` to chase local).

## [2.1.4] — 2026-05-08

Streaming optimization + fuzz cut. **Discardable pull-adapter
staging** caps memory for long-running iteration; **streaming-
aware fuzz harness** verifies byte-equivalence between
random-split and single-shot feeds. The harness caught two
real correctness gaps; one fixed in-pass, one filed for the
next opt cut.

### Added

- **`tokenize_stream_discard_consumed(s)`** — drops tokens
  already iterated past via `_next` from the pull-adapter's
  internal staging tokenbuf. Caller invokes periodically
  (e.g., after every N iterated tokens) to bound memory in
  long-running streams. Returns count dropped; no-op when
  nothing iterated yet; null-safe.
- **`tokenbuf_drop_front(tb, n)`** — internal primitive in
  `src/token.cyr`. Shifts records [n, count) to [0,
  count - n) via forward byte copy (overlap-safe), updates
  count. Bounds-clamps when `n >= count`.
- **`fuzz/streaming.fcyr`** — random-split fuzz harness.
  For each (source, language) pair, splits at 2/4/8/16/32
  random offsets and verifies the resulting tokenbuf is
  byte-equivalent to a single-shot tokenize. xorshift-
  seeded; deterministic; failures reproduce. Covers shell
  (line+pair+special_vars), rust (multi-byte ops, generics,
  ranges), C (block comments straddling chunks — the 2.0.3
  case), Python (indented blocks). 4 fuzz harnesses now;
  3 → 4.
- **6 new tcyr probes** in the `2.1.4 pull-adapter discard +
  streaming heuristic fix` group: discard returns dropped
  count, _next continues post-discard, no-op on empty,
  null-safety, split-after-opening-quote produces baseline
  count. 830 → 836 passing.

### Fixed

- **Trailing-complete heuristic over-eager on same-byte
  pair markers.** Pre-2.1.4, a chunk ending right after an
  opening `"` (or `'`, `` ` ``, etc.) had its trailing
  TK_STRING (length 1) wrongly marked complete because the
  closing-marker check `memeq(buf + tail - elen, endp,
  elen)` matches the open quote against itself. Streaming
  would commit the open quote as a 1-byte string; the
  actual close on the next feed then opened a SECOND
  string. Caught by the new `streaming.fcyr`
  `c/string-with-escape` random-split case. Fixed by
  requiring `t_len >= slen + elen` (minimum complete
  length) before applying the closing-marker check.

### Notes

- **Compose-rule start markers split across chunks lose
  the route.** `<style>`, `<script>`, `<template>`,
  ` ```rust ` etc. — when a chunk boundary lands inside
  the start marker, the leading byte (`<` or `` ` ``)
  commits as a 1-byte token before the rest of the marker
  arrives, so the compose rule never matches. The fix
  needs compose-aware prefix buffering — scanner has to
  hold trailing bytes that match a prefix of any
  compose-rule start marker. **Filed for the next
  streaming-opt cut**; HTML / Vue / Svelte / Markdown
  cases are skipped in `streaming.fcyr` until then.
  Single-shot tests in `tests/vyakarana.tcyr` continue to
  cover compose correctness for whole-buffer inputs.
- **Bench unchanged** — the discard primitive is opt-in;
  callers that don't use the pull adapter (or don't call
  `_discard_consumed`) see no behavioural change. The
  trailing-complete fix is a tightening that could
  marginally delay some commits, but `tokenize/*` bench
  numbers are within noise.

## [2.1.3] — 2026-05-08

Final grammar batch of the 2.1.x window. **Terraform / HCL**
(`.tf`, `.tfvars`, `.hcl`) — the HashiCorp Configuration
Language Terraform / Packer / Vault / Nomad / Consul all
consume. Bundled grammar count: 44 → 45. Closes the
2.1.x grammar-batch wave.

### Added

- **`grammars/terraform.cyml`** + `tests/corpus/concept.tf`.
  Named `terraform` because that's what most users will
  search for, but the underlying language is HCL — same
  grammar covers any HCL-consuming HashiCorp tool. Surface:
  - **Both `#` and `//` line comments** + `/* … */` block
    comments. The 2-byte `//` marker doesn't collide with
    `/*` (line scanner checks the full marker length).
  - **`=>` for-expression operator** (longest-match before
    `=`), **`...` variadic / spread** as 3-byte op.
  - **Kebab-case idents** via `-` in `ident_cont` —
    `aws_s3_bucket`, `azurerm_role_assignment`, `my-bucket`.
  - **Block syntax** `resource "type" "name" { ... }`
    tokenizes naturally — ident + string + string + brace.
    No special block-header token kind needed.
  - Standard arithmetic / equality / comparison / logical /
    ternary operators.
- **5 new tcyr probes** — resource ident, kebab-case ident,
  both comment markers (`#` + `//`), `=>` for-expression
  operator, `...` spread. 822 → 830 passing.
- **1 new M3 corpus** — Terraform config exercising
  resource blocks, variables, locals, outputs, dynamic
  blocks, `for` expressions, `for_each`, conditionals, both
  comment forms, attribute/block distinction. Round-trips
  with zero error tokens.
- **Detection wired** — `.tf` (3-byte) → `_detect_short`,
  `.hcl` (4-byte) → `_detect_4byte`, `.tfvars` (7-byte) →
  `_detect_5plus`. All map to `terraform`.

### Documented gaps

- **Heredocs** `<<EOT … EOT` / `<<-EOT … EOT` — variable
  terminator. Same scanner-shape gap as Lua / Ruby / PHP /
  Crystal heredocs.
- **String interpolation** `${expr}` — body tokenizes as
  part of the surrounding string.
- **Splat shorthand** `aws_instance.web.*.id` — `*`
  tokenizes as a 1-byte op amidst dotted access; theme can
  re-pair.

### Status

- **2.1.x grammar wave is closed.** PowerShell / Crystal /
  Julia (2.1.0); Vue / Svelte SFC (2.1.1); Nix (2.1.2);
  Terraform / HCL (2.1.3). 38 → 45 bundled grammars in the
  2.1.x window — 7 new in four cuts.

## [2.1.2] — 2026-05-08

Third grammar batch of the 2.1.x window. **Nix** language
(`.nix`) — the functional, lazy-evaluated configuration
language behind NixOS, home-manager, and the Nix package
ecosystem. Bundled grammar count: 43 → 44.

### Added

- **`grammars/nix.cyml`** + `tests/corpus/concept.nix`.
  Nix-specific quirks handled:
  - **`//` is set merge / update**, NOT a line comment.
    Listed first in operators (longest-match) so `a // b`
    tokenizes as ident + 2-byte op + ident, not as a line
    comment of the rest of file.
  - **`++` list concatenation** — Haskell-style; 2-byte op.
  - **`->` implication**, **`?` has-attribute test**, **`@`**
    "as" pattern in function args (`{ pkgs, ... }@args:`).
  - **Idents accept `'` and `-`** — Haskell-prime (`iter'`,
    `prev'`) and kebab-case (`home-manager`,
    `nixpkgs-unstable`). Both in `ident_cont`.
  - **`''…''` indented multi-line strings** — 2-byte pair
    rule. Greedy match closes at first plain `''`.
    Documented limitation: doubled `'''` (escape sequence)
    inside a body would close early.
  - **`/* … */` block + `#` line comments.**
- **6 new tcyr probes** covering let-keyword, `//` set
  merge, `++` list concat, prime-suffix idents,
  kebab-case idents, indented strings. 811 → 822 passing.
- **1 new M3 corpus** — round-trips with zero error tokens,
  coverage invariant satisfied (2633 bytes / 596 tokens).

### Documented gaps (corpus doesn't trigger)

- String interpolation `${expr}` — body tokenizes as part of
  the surrounding string. Same trade-off as Vue / JS template
  literals.
- Path literals (`./foo`, `~/cfg`, `<nixpkgs>`) — split into
  separate punct + ident pieces; theme can re-pair on token
  adjacency.
- Indented-string escapes (`''$`, `'''`, `''\n`) — pathological
  cases would close the pair early. Not in real-world corpora.

## [2.1.1] — 2026-05-08

Second grammar batch of the 2.1.x window. **Vue** and
**Svelte** single-file components — both prime
`compose`-rule consumers, routing `<script>` bodies through
JavaScript and `<style>` bodies through CSS. Bundled
grammar count: 41 → 43.

### Added

- **`grammars/vue.cyml`** + `tests/corpus/concept.vue`.
  HTML-shaped outer tokenizer with Vue-shorthand prefixes
  (`@` v-on, `#` v-slot) in operators. `<script>` →
  javascript and `<style>` → css via compose rules.
  `<template>` deliberately NOT a compose rule — routing
  through html would drop Vue's own `@`/`#` operators on
  the template content, so the outer Vue tokenizer handles
  template bytes directly. Documented gaps: Vue directives
  (`v-if`, `v-for`), `{{ … }}` mustache interpolation,
  attribute-bearing block tags (`<script lang="ts">`).
- **`grammars/svelte.cyml`** + `tests/corpus/concept.svelte`.
  Same shape as Vue but no `<template>` block — Svelte's
  template content lives at the top level of the file.
  `$` in operators for reactive declarations (`$:`).
  Documented gaps: logic blocks (`{#if}`, `{#each}`),
  single-brace interpolation, reactive `$:` semantics,
  bind/on/class/use directives.
- **9 new tcyr probes** in the `2.1.1 Vue / Svelte SFC
  grammars` group — Vue script routes to JS keyword, Vue
  style routes to CSS hex-ident, Vue `@click` tokenizes via
  outer grammar (not html-routed), Svelte script routes to
  JS, Svelte `bind:value` tokenizes as ident-punct-ident.
  799 → 811 passing.
- **2 new M3 corpora** added to the smoke list — both
  round-trip with zero error tokens, coverage invariant
  satisfied.

### Fixed

- **CSS missing `%` operator.** Surfaced when adding Vue's
  `concept.vue` corpus — `width: 100%;` in the `<style>`
  block emitted a TK_ERROR for `%`. Added to css.cyml's
  operator list. Same fix benefits any CSS / SCSS corpus
  that uses percentage units.

### Notes

- The compose rules use literal start markers (`<script>`,
  `<style>`); attribute-bearing forms (`<script lang="ts">`,
  `<style scoped>`) fall back to plain outer-grammar
  tokenization. Same documented limitation as ADR 0013
  §When to revisit, now with one more consumer pushing on
  it. A future cut could add captured-attribute composition
  (similar to compose_fenced's tag capture) so
  `<script lang="ts">` routes through TypeScript.

## [2.1.0] — 2026-05-08

First grammar batch of the 2.1.x window. **PowerShell**,
**Crystal**, and **Julia** grammars added — three new
general-purpose languages, no breaking changes. Bundled
grammar count: 38 → 41.

### Added

- **`grammars/powershell.cyml`** + `tests/corpus/concept.ps1`.
  Verb-Noun cmdlets tokenize as one ident (`-` in
  `ident_cont`); alphabetic operators (`-eq` / `-and` /
  `-match` / etc.) longest-match before bare `-`. Variables
  via `$` in `ident_start`. Block + line comments. Both
  string forms (single literal, double interpolated). Case-
  insensitive keywords. Extensions: `.ps1` / `.psm1` /
  `.psd1`. Shebangs: `pwsh`, `powershell`. Documented
  limitations: here-strings (`@'…'@`), string interpolation
  body, cmdlet-parameter context.
- **`grammars/crystal.cyml`** + `tests/corpus/concept.cr`.
  Ruby-shaped tokenizer with `?` and `!` in `ident_cont`
  (predicate-style and mutating-method names — `empty?`,
  `push!`, `is_a?`). `@` in `ident_start` for instance
  vars. `<=>`, `===`, `=~`, range `..`/`...`, splat `**`
  operators. Documented limitations: heredocs, string
  interpolation, macro markers (`{% %}` / `{{ }}`).
- **`grammars/julia.cyml`** + `tests/corpus/concept.jl`.
  `@` in `ident_start` for macros (`@show`, `@time`,
  `@inbounds`). `!` in `ident_cont` for mutating-method
  names (`push!`, `sort!`). `::` type annotations. Triple-
  quoted strings (`"""..."""`) and backtick command
  literals. Block comments (`#=...=#`) and line comments
  (`#`) — both expressed as pair rules so the longer `#=`
  wins over `#`, mirroring the Lua `--`/`--[[` pair-vs-line
  collision pattern (architecture note 003). Documented
  limitations: nested block comments (greedy match closes
  at first `=#`), Unicode operators (tokenize as ident).
- **15 new tcyr probes** in three groups: PowerShell
  basic shapes (cmdlet ident, alphabetic operator,
  variable-as-ident, block comment); Crystal basic shapes
  (predicate ident with `?`, instance var with `@`);
  Julia basic shapes (function keyword, type annotation,
  macro and mutating idents, triple-quoted string).
  778 → 799 passing.
- **3 new smoke corpora** added to the M3 list: clean-tokenize
  with zero error tokens, coverage invariant satisfied
  (corpus byte count == sum of token lengths).

### Changed

- **`detect_language` refactored into length-bucket helpers.**
  Cyrius caps return statements per function at 64; the
  growing extension list pushed past that. Split into
  `_detect_short` / `_detect_4byte` / `_detect_5plus` /
  `_detect_basename` helpers, each well under the cap.
  `detect_language` becomes a 4-call dispatcher preserving
  first-match-wins ordering.
- **`fuzz/grammar_load.fcyr` blob-count assertion updated**
  from 38 → 41 to match the new bundled count.
- **Bundle size** (`dist/vyakarana.cyr`): grew with the three
  inlined grammars per ADR 0014.

### Notes

- PowerShell's `special_vars` flag is **off** (unlike shell):
  the shell-pipeline lone-`$` step at scanner stage 5 emits
  `$` as a 1-byte operator before stage-6 ident scan can fire,
  splitting `$args` into `$` op + `args` ident. With
  `special_vars = false` and `$` in `ident_start`, `$args`
  tokenizes as one 5-byte ident. Trade-off: `$?` / `$$`
  no longer get the shell-style 2-byte operator emission and
  split as `$` ident + `?` op (theme can re-pair).

## [2.0.4] — 2026-05-08

Closes the 2.0.x streaming wave with the **post-2.0
security audit** (triggered by the 2026-05-09 1.13-closeout
audit's recommendation to revisit buffer-bound semantics
after streaming lands). Two LOW findings, both fixed in the
audit pass. No public API change.

### Fixed

- **FINDING-008 (LOW, audit pass).** `_stream_grow` would
  infinite-loop on a stream whose buffer cap was zero —
  e.g., a freed stream whose pointer was reused (every
  field zeroed by `_free`). The doubling loop
  `new_cap = new_cap * 2` makes no progress when
  `new_cap == 0`. Fix: explicit `if (cap <= 0) { return 0; }`
  before the doubling. Use-after-free is clearly caller
  error, but defending in depth is cheap.
- **FINDING-009 (LOW, audit pass).**
  `_stream_scan_close` would vacuously match at `from` if
  the pair rule's end marker was empty (`elen == 0`),
  emitting a zero-length token that violates the coverage
  invariant. Cause: `memeq(buf + j, endp, 0)` returns 1
  for any pointer pair. Fix: explicit
  `if (elen <= 0) { return (0 - 1); }` short-circuit. The
  CYML loader doesn't currently reject empty `end = ""`
  markers — the runtime guard makes this a defense-in-depth
  safety net rather than a load-time validation.

### Added

- **`docs/audit/2026-05-09-2.0.x-closeout-audit.md`** — full
  surface review of every 2.0.x change. Per-function
  bounds analysis on `_stream_grow`, `_stream_scan_close`,
  `_stream_find_pair_rule`, `_stream_is_trailing_complete`,
  the rolling-buffer drain, the pull adapter, and the
  pending pair-rule fast path. Buffer-cap semantics
  documented (`VYK_STREAM_CAP` caps live buffer, not total
  input — design intent of streaming).
  **0 CRITICAL / 0 HIGH / 0 MEDIUM / 2 LOW (both fixed
  in-pass).**

### Recommendations carried forward (not addressed in 2.0.4)

- **CYML loader hardening.** Reject pair rules with empty
  `start` / `end` markers at load time. Today the runtime
  guard from FINDING-009 catches this; load-time rejection
  is cleaner. Flagged for 2.1.x or sooner if a grammar
  author trips it.
- **Streaming-aware fuzz harness.** Random feed sequences
  (varying chunk sizes, random splits across multi-byte
  tokens) would catch pending-pair edge cases the current
  corpus-based fuzz misses. Flagged for 2.1.x.
- **Discardable pull-adapter staging.** For very long
  streams the staging tokenbuf grows monotonically (~12 MB
  per million tokens). Memory pressure, not security
  finding; flagged in state.md.

### Status

- **2.0.x is closed.** Streaming-API surface (2.0.0),
  rolling buffer (2.0.1), pull adapter (2.0.2), pending-pair
  fast path (2.0.3), closeout audit (2.0.4). Ready for
  the 2.1.x grammar-batch wave.
- **Next: 2.1.0 — PowerShell / Crystal / Julia grammars.**

## [2.0.3] — 2026-05-08

Streaming optimization cut. **Pending pair-rule tracking**
drops O(N²) → O(N) for the pathological "long open span
across many chunks" case. No public API change.

### Added

- **Pending pair-rule fast path in `tokenize_stream_drain`.**
  When a drain detects an uncommitted trailing pair-rule
  partial (open string / block comment / preprocessor
  directive), the stream saves `(rule_idx, scan_resume)`.
  Subsequent drains skip the full scanner and look directly
  for the close marker, advancing `scan_resume` so body
  bytes already proven not to contain the close are never
  re-scanned. Drops total work for an N-byte open span
  spread across K chunks from O(N×K) to O(N).
- **Two new helper functions in `src/tokenize.cyr`:**
  - `_stream_find_pair_rule(g, buf, start, len, kind)` —
    matches a partial token's leading bytes against the
    grammar's pair rules to find which one was open.
  - `_stream_scan_close(buf, buf_len, from, endp, elen, escape)`
    — bounded close-marker scan honouring the rule's
    escape byte.
- **Stream record: 72 → 88 bytes.** New fields
  `pending_idx` (offset 72; -1 = no pending) and
  `scan_resume` (offset 80; bytes already known not to
  contain the close).
- **9 new tcyr probes** in the `2.0.3 streaming
  optimization — pending pair-rule fast path` group:
  - 100 chunks of 10 bytes each fed inside an open block
    comment; after the close arrives, drain emits one
    TK_COMMENT spanning all 1006 bytes.
  - Close marker straddling two feeds (`*` then `/`); the
    `elen - 1` back-off in `scan_resume` ensures it's
    found.
  - Pending state clears after the close — post-comment
    idents tokenize normally.
  769 → 778 passing.

### Changed

- **No public-API change.** `tokenize_stream_*` and
  `tokenize_stream_next` semantics preserved exactly.
  Optimization is purely internal — same tokens emitted
  for the same input bytes.
- **`tokenize_stream_free` clears the new fields** on
  release.

### Performance

- **Single-shot bench unchanged** — the pending-pair
  branch doesn't fire when finish() runs over a fully-
  buffered source. Shell 21 µs / rust 30 µs / json 6 µs /
  html-compose 11 µs (matching 2.0.2 within bench noise).
- **Streaming pathological case dramatically improved**
  but not in the bench suite yet (no streaming-style
  benches today; flagged for a future cut). The 1006-byte
  100-chunk probe completes immediately rather than
  taking 100× longer than a single-shot equivalent.

### Status

- **2.0.x closeout audit (2.0.4) is queued next.** Per the
  2026-05-09 1.13-closeout audit's recommendation, a
  dedicated audit is triggered by buffer-bound semantic
  changes from streaming. 2.0.4 will cover 2.0.0 / 2.0.1 /
  2.0.2 / 2.0.3 surfaces in one pass.
- After 2.0.4, the **2.1.x grammar batches** open: 2.1.0
  PowerShell / Crystal / Julia; 2.1.1 Vue / Svelte SFC
  (compose_fenced consumers); 2.1.2 Nix; 2.1.3 Terraform /
  HCL.

## [2.0.2] — 2026-05-08

Closes the 2.0.x streaming-prep wave with the **pull adapter**
— iterator-style API over the 2.0.1 push primitive. Closes
the followup queued from the original 2.0.0 cut.

### Added

- **`tokenize_stream_next(s)`** — advances the internal
  cursor, returning 1 if a token is now current or 0 if
  exhausted. Refills the stream's staging tokenbuf via
  `_drain` automatically when the staging is empty.
- **`tokenize_stream_kind(s)`** / **`_start(s)`** /
  **`_len(s)`** — read the kind, absolute start, and length
  of the *current* token (the one most recently returned by
  `_next == 1`). Behaviour is undefined if called before the
  first successful `_next`.
- **drain / finish accept `out_tb = 0`** — routes the drain
  into the stream's internal staging tokenbuf instead of a
  caller-supplied one. Lets the iterator pattern work without
  the caller fishing the staging out:
  ```
  tokenize_stream_finish(s, 0);
  while (tokenize_stream_next(s) == 1) {
      var k = tokenize_stream_kind(s);
      ...
  }
  ```
- **11 new tcyr probes** in the `2.0.2 pull adapter` group:
  pull-iteration matches push-baseline counts and per-token
  (kind, start, len); interleaved feed + iterate; empty
  stream returns 0 before and after finish; null-stream
  safety; absolute starts after compaction.
  758 → 769 passing.

### Changed

- **Stream record: 56 → 72 bytes.** Two new fields:
  `staging_tb` (offset 56) holds the pull-adapter's internal
  tokenbuf; `next_idx` (offset 64) tracks the iteration
  cursor. `tokenize_stream_new` allocates the staging at
  init; `_free` clears both.
- **`_drain` and `_finish` semantics extended (additive).**
  Existing callers that pass a real out_tb keep working
  exactly as before. Passing 0 is the new contract for
  iterator-style consumers — no breakage.

### Documentation

- **Consumer integration guide** gains a pull-style render
  example alongside the push-style baseline. Both produce
  identical output; choice is consumer ergonomics.

### Status

- **2.0.x prep wave is complete.** Streaming API surface
  (2.0.0), per-feed drainage (2.0.1), pull adapter (2.0.2).
  Next minor (2.1.x or whatever the user prioritizes) opens
  the post-streaming queue: scanner state-machine
  optimizations, additional consumer-driven features, etc.

## [2.0.1] — 2026-05-08

First sub-cut of the 2.0.x window. **Rolling-buffer
streaming** lands — `drain()` actually drains tokens
incrementally as they're committed, the buffer compacts
after each commit so memory is bounded by the longest
in-progress span instead of the total input size, and the
1 MB cap on total input is gone.

### Added

- **Rolling-buffer scanner via rescan-and-commit.** Each
  `tokenize_stream_drain(s, out_tb)` re-runs the existing
  scanner over the current buffer, commits every token
  whose extent is fully present, and compacts the buffer by
  sliding unconsumed bytes to offset 0. `abs_offset`
  tracks the absolute byte position of `buf_ptr[0]` so
  token starts emit absolute (cumulative bytes since
  stream creation), not buffer-relative.
- **Trailing-complete heuristic** (`_stream_is_trailing_complete`).
  A token whose end == buf_len is dropped in feed mode by
  default — its bytes might extend with subsequent feeds,
  changing the token's kind or length. Exception: pair-rule
  tokens (TK_STRING / TK_COMMENT / TK_PREPROCESSOR) whose
  trailing bytes match the rule's end marker are
  definitively complete and commit early. Same for line-rule
  tokens ending in LF. Operators / punctuation /
  identifiers / keywords / numbers / whitespace are treated
  conservatively as potentially-extending — they wait for
  finish().
- **12 new tcyr probes** in the `2.0.1 rolling-buffer
  streaming — per-feed drainage` group:
  - feed → drain → feed → finish; verifies absolute starts
    after compaction.
  - Block comment crossing a feed boundary; verifies the
    comment commits as one TK_COMMENT spanning both
    chunks.
  - Byte-at-a-time stream (each byte in its own feed); the
    final tokenbuf is byte-equivalent to a single-shot
    feed of the same source.
  746 → 758 passing.

### Changed

- **`VYK_STREAM_CAP`: 1 MB → 16 MB** (live-buffer cap, not
  total input). The cap now bounds the longest in-progress
  span — block comments, multi-line strings, fence bodies —
  rather than the cumulative byte count. A 100 MB log file
  with normal line-comment density streams comfortably
  under 4 KB live buffer.
- **Stream record: 48 → 56 bytes.** Replaced the 2.0.0
  `drained` flag (offset 40) with `cursor`. Added
  `abs_offset` at offset 48 — total bytes committed prior
  to current buffer.
- **`tokenize_stream_drain` semantics.** 2.0.0 returned 0
  until finish; 2.0.1 returns the count appended by this
  call. Drains can run between feeds; tokens land
  incrementally.
- **2.0.0 streaming probe updated** — the assertion that
  drain-before-finish returns 0 was removed (was testing
  the deferred 2.0.0 implementation). Replaced with checks
  that drain emits some tokens early but holds the
  trailing partial.
- **Bench overhead per call:** ~10% regression on top of
  2.0.0 (shell 19 → 21 µs, rust 28 → 30 µs, json 5 → 6 µs,
  html-compose 10 → 11 µs). Cost of the per-drain rescan;
  amortized away in true streaming use cases where drain
  runs once per chunk rather than per token.

### Status of 2.0.x followups

- **2.0.2 — Pull adapter (`tokenize_stream_next`).** Now
  meaningful because drain actually streams. Trivial
  wrapper over the push primitive once it lands.

## [2.0.0] — 2026-05-08

🎉 **First major version bump.** The 1.x line shipped 14
versions across the bundled-grammar growth (1.0.0–1.9.0) and
the pre-2.0 prep wave (1.10.x–1.13.x). 2.0.0 delivers the
**streaming tokenizer** that's been spec'd since M0 — the only
scheduled API break in the entire roadmap.

### BREAKING

- **`tokenize_source(src, lang)` removed.** Replaced by the
  push-based streaming primitive (see Added). Migration is
  mechanical; the 1.x → 2.0 recipe is in
  [ADR 0017](docs/adr/0017-streaming-api.md). Consumers that
  can't migrate yet should pin `1.13.3` indefinitely — that
  cut closed the 1.x line cleanly with 0 audit findings.

### Added

- **Streaming tokenizer API
  ([ADR 0017](docs/adr/0017-streaming-api.md)).** Push-based
  primitive, five entries:
  - `tokenize_stream_new(lang)` — returns an opaque stream
    handle, or 0 if the grammar isn't registered.
  - `tokenize_stream_feed(s, chunk, n)` — appends `n` bytes
    from `chunk` to the stream's internal buffer. Returns
    `VYK_OK` (0), `VYK_ERR_OVERFLOW` (-1) on cap exceeded,
    `VYK_ERR_FINISHED` (-2) after finish has run.
  - `tokenize_stream_drain(s, out_tb)` — emits tokens for
    completed spans into `out_tb`. Returns count appended.
    **2.0.0 implementation:** scanner runs at finish, so
    drain returns 0 until then. 2.0.1+ delivers per-feed
    drainage.
  - `tokenize_stream_finish(s, out_tb)` — marks done; runs
    the scanner; emits every remaining token.
  - `tokenize_stream_free(s)` — releases the stream handle.
  Multi-chunk feed is byte-equivalent to single-chunk feed —
  any chunking strategy produces the same `(kind, start, len)`
  tokens. Verified by 8 new tcyr probes.
- **15 new tcyr probes** in the 2.0.0 streaming-primitive
  group: single-chunk feed, multi-chunk feed, unknown
  grammar, empty grammar name, feed-after-finish error,
  empty input, drain-after-finish idempotency, split-feed
  byte-equivalence with one-shot feed. 731 → 746 passing.

### Changed

- **Sub-cut scope: API surface only.** 2.0.0 ships the new
  contract; the internal scanner is unchanged. feed() buffers
  chunks into a contiguous source; finish() runs the
  existing `tokenize_with_grammar`. Real per-token-resume
  streaming (rolling buffer, scanner state machine) lands in
  2.0.1+. The public API is stable across that internal
  refactor — consumers wire up the right shape today and
  pick up the speedup automatically.
- **Pull adapter (`tokenize_stream_next`) deferred to 2.0.1+.**
  Useful for iteration-style consumers; trivial wrapper over
  the push primitive once the per-token-resume scanner is in
  place.
- **`src/main.cyr`** — `tokenize_buf` now drives the streaming
  API for the non-`--handcoded` path. CLI behaviour is
  identical to 1.13.3 because the CLI always has the full
  source available; the stream just buffers it once.
- **`src/tokenize.cyr`** — full rewrite. Public symbols:
  `tokenize_stream_*`, `has_grammar`, `bootstrap_grammars`,
  `tokenize_source_handcoded` (internal regression oracle).
  Removed: `tokenize_source`.
- **Test harness** uses a `_t_tokenize(src, lang)` wrapper
  that performs the new/feed/finish/free dance. Test bodies
  stay readable while exercising the new API end-to-end.
- **Fuzz harnesses + bench file** migrated. Bench numbers
  regress modestly due to per-call alloc overhead:
  shell 18 → 19 µs, rust 26 → 28 µs, json 3 → 5 µs,
  html-compose 8 → 10 µs. The streaming benefit (memory
  bound by per-token state) waits for 2.0.1+; 2.0.0
  effectively still buffers everything.
- **Architecture overview + consumer guide** updated to
  describe the new entry shape. "Frozen public contracts"
  list restated for 2.x.

### Migration

```cyrius
# 1.x
var tb = tokenize_source(src, "rust");

# 2.0
var s = tokenize_stream_new("rust");
var tb = tokenbuf_new();
tokenize_stream_feed(s, src, strlen(src));
tokenize_stream_finish(s, tb);
tokenize_stream_free(s);
```

Five lines instead of one. Detection (`detect_language*`),
LSP bridge (`lsp_kind_*`), kind constants, tokenbuf accessors,
theme export, grammar load, and registry helpers are all
unchanged across 1.x → 2.x.

## [1.13.3] — 2026-05-08

Final 1.13.x sub-cut and the **last release before 2.0.0**.
Documents the actual distribution paths (after confirming
`cyrius package` is still upstream-stubware) and ships the
post-1.12 + 1.13.x security audit. No code changes — pure
RC-polish housekeeping.

### Added

- **`docs/development/distribution.md`** — describes the two
  distribution paths in current use:
  1. `dist/vyakarana.cyr` (the single-file source bundle for
     `cyrius deps` consumers; ADR 0014).
  2. The GitHub release tarball
     (`vyakarana-<VERSION>-x86_64-linux.tar.gz`) built by
     `release.yml` on every semver tag push.
  Includes a chooser table for downstream consumers, the
  release procedure for the operator, and a `cyrius package
  status` section noting the upstream stub. Verified locally:
  walked through the `release.yml` package step against the
  built `vyk` 1.13.2 binary, extracted the tarball, ran
  `vyk --version` from the extracted location.
- **`docs/audit/2026-05-09-1.13-closeout-audit.md`** — covers
  every surface added in 1.12.0 / 1.12.1 / 1.13.0 / 1.13.1 /
  1.13.2. **0 CRITICAL / 0 HIGH / 0 MEDIUM / 0 LOW (no new
  findings).** Carryover table from the 2026-04-23 pre-1.0
  audit + 2026-05-09 1.11-closeout audit. Per-surface review:
  Helix + iTerm theme emitters; bench artifact; CLI error-
  message split; man page; `match = "compose_fenced"` with
  detailed bounds analysis; toolchain pin bump.
  Recommendation: dedicated audit when 2.0.0's streaming
  tokenizer lands (changes the buffer-bound semantics that
  the existing FINDING-002/003/004 mitigations are designed
  for).

### Changed

- **state.md `## Past audits`** — adds the 1.13-closeout
  audit. Next scheduled audit moves to 2.0.0 first cut.

### Status

- `cyrius package` remains stubware upstream — produces a
  binary that SIGILLs at runtime due to unresolved stdlib
  symbols. No `.ark` format spec yet. Documented in
  `distribution.md` §`cyrius package` status; revisit when
  upstream lands the ark work.
- 731/731 tests passing, 3/3 fuzz harnesses passing, all six
  gates green from clean rebuild. **Ready for 2.0.0.**

## [1.13.2] — 2026-05-08

Third sub-cut of the 1.13.x RC-polish window. **Markdown
fence routing** — pulls the followup deferred from ADR 0013.
New `match = "compose_fenced"` rule type captures the
language tag from the fence info-string and routes the body
through the named inner grammar. Toolchain pin bumped to
match the local stdlib expectations.

### Added

- **`match = "compose_fenced"` rule type
  ([ADR 0016](docs/adr/0016-compose-fenced-rule.md)).** Same
  shape as ADR 0013's compose rule, but the inner grammar is
  captured per-fence-instance from the input bytes between
  `start` and the next LF (the CommonMark "info string"). New
  `Grammar` field `compose_fenced_rules` at offset 168
  (`GRAMMAR_SIZE` 168 → 176). New scanner step **0b** in
  `tokenize_with_grammar` — runs after compose (step 0) and
  before pair / line / words steps so the ` ``` ` start marker
  isn't eaten as inline code. Tag character class is
  `[A-Za-z0-9_+-]+` — covers all bundled grammar names plus
  common variants (`c++`, `python3`).
- **Markdown adopts compose_fenced** for triple-backtick
  fences. Verified: ` ```rust ` body now produces TK_KEYWORD
  for `fn` / `let` via the Rust grammar; ` ```python ` body
  produces TK_KEYWORD for `def`. Coverage invariant holds in
  every fence shape (with tag, without, unknown tag,
  unclosed).
- **13 new tcyr probes** in the 1.13.2 markdown-fence-routing
  group — Rust routing, Python routing, unknown-tag fallback,
  empty-tag fallback, unclosed-fence fall-through, `c++` tag
  accepts. 717 → 731 passing.
- **2 new smoke probes** (CLI-level): `vyk file.md` with a
  Rust fence surfaces the `fn` keyword; bogus tag falls back
  to TK_STRING.

### Changed

- **Toolchain pin: `cyrius = "5.10.0"`** (was `5.9.36`).
  Local cyrius and stdlib drift made 5.9.36 unbuildable on
  systems with the newer toolchain — the `cyrius deps` resync
  pulled stdlib that the older compiler couldn't validate.
  Bumping the pin matches the active toolchain. CI's
  install-toolchain step pulls 5.10.0's release tarball
  automatically.
- **`grammars/markdown.cyml`** — fence rule swapped from
  `match = "pair"` (kind = "string", whole fence as one
  TK_STRING) to `match = "compose_fenced"` (open marker as
  TK_PUNCTUATION, inner-grammar tokens, close marker as
  TK_PUNCTUATION). Existing markdown tests in
  `tests/vyakarana.tcyr` updated to the new shape (≥3 tokens
  per fence; coverage check unchanged).

### Wiring

- `src/grammar.cyr` — `compose_fenced_rules` field,
  `compose_fenced_rule_*` accessors, `_gp_close_rule`
  handles `mt = 5`.
- `src/grammars/default_scanner.cyr` —
  `_ds_try_compose_fenced_rules` helper plus four small
  scanner utilities (`_ds_is_tag_byte`, `_ds_scan_tag`,
  `_ds_scan_to_lf`, `_ds_find_fenced_close`). Wired as step
  0b in `tokenize_with_grammar`.
- `grammars/markdown.cyml` — fence rule type swap.
- `tests/vyakarana.tcyr` — 1.13.2 group + M3 markdown probe
  refreshed for the new shape.
- `scripts/smoke.sh` — 2 fence probes (rust routing,
  bogus-tag fallback).

## [1.13.1] — 2026-05-08

Second sub-cut of the 1.13.x RC-polish window. **Error
messages get useful**, `vyk --help` gets Exit-codes and
Examples sections, and a real **man page** ships under
`docs/man/vyk.1`. Every CLI failure class now produces a
specific, actionable message + the documented exit code.

### Added

- **`docs/man/vyk.1` — groff man page.** Mirrors `vyk --help`
  with NAME / SYNOPSIS / DESCRIPTION / OPTIONS / EXIT STATUS
  / EXAMPLES / OUTPUT / FILES / SEE ALSO sections. Render
  with `groff -man -Tutf8 docs/man/vyk.1`. Update procedure
  documented in the file header — refresh whenever
  `print_help` changes.
- **`vyk --help` Exit-codes section.** Lists 0/1/2/3/4 with
  one-line meanings. Was implicit in spec/state.md before;
  now explicit at the CLI surface.
- **`vyk --help` Examples section.** Five canonical
  invocations: NDJSON tokenize, themed render,
  extensionless-via-language, `--export-theme=`,
  `--list-languages | grep`.
- **`--handcoded` documented.** The M1 hand-coded shell
  oracle was always present but never appeared in `--help`.
  Now listed explicitly as a regression diagnostic.

### Changed

- **Error messages split by failure class.** The single
  `usage_error` was used for four different failure shapes
  with the same misleading "unknown option" prefix. Now:
  - `unknown_option_error(flag)` — `--bogus`
  - `bad_value_error(flag, allowed)` — `--theme=nope`
    emits `vyk: invalid value for --theme=nope` and lists
    the allowed values (`default, dark, none`).
  - `extra_arg_error(arg)` — second positional FILE
    emits `vyk: extra argument: …` + `only one FILE may
    be given`.
  - `unknown_option_error` keeps the original "unknown
    option:" + "try --help" wording for genuinely unknown
    flags.
- **`io_error` adds a reason hint.** Was bare
  `vyk: cannot read FILE`; now `vyk: cannot read FILE: file
  not found or not readable`. Cyrius doesn't expose `errno`
  beyond a negative return from `file_read_all`, so the
  message is still generic — but actionable enough that a
  user knows whether to check the path or the permissions.
- **`no_grammar_error` drops the misleading hint.** Old
  message ended in `(try --language=shell)` — telling users
  to override with shell when their file is something else
  entirely. New message points to `--language=<name>` and
  `--list-languages`.

### Wiring

- `src/main.cyr` — three new error functions; four call
  sites migrated from the catch-all `usage_error` to the
  specific variants. `usage_error` removed (was a shim per
  CLAUDE.md "no backwards-compat hacks"; nothing else in
  the codebase referenced it).
- `scripts/smoke.sh` — 9 new error-message probes covering
  every failure class + the new `--help` sections.
- No new tcyr probes — error messages are CLI-surface only.
- No ADR — error UX changes don't change the documented
  contract; just refines the wording within the same
  exit-code mapping.

## [1.13.0] — 2026-05-08

First sub-cut of the 1.13.x RC-polish window. Establishes the
performance baseline ahead of 2.0.0. No public API change; no
new ADRs. Adds `tests/bcyr/vyakarana.bcyr` and
`docs/development/performance.md` so future agents have a
reference number to diff against.

### Added

- **`tests/bcyr/vyakarana.bcyr` — eight-benchmark suite.**
  Tokenize hot paths (`tokenize/shell-small`, `rust-small`,
  `json-small`, `html-compose`); detection paths
  (`detect/path-shell`, `content-python`, `combined-asm-arm`);
  blob-load path (`blob/grammar-load-shell`). Run with
  `cyrius bench tests/bcyr/vyakarana.bcyr`. `setup()` warms the
  grammar registry so the per-iteration cost reflects the
  steady-state path, not bootstrap.
- **`docs/development/performance.md` — release-boundary
  baseline.** Captures binary size + per-call latency table for
  1.13.0 (Linux x86_64). Future cuts append a §History entry
  and refresh the table.

### Measured (1.13.0 baseline, Linux x86_64)

- **Binary size:** `build/vyk` is **325.9 KB**, ~26 KB over the
  300 KB soft target from the 1.13.x roadmap entry. The
  dominant contributor is the embedded grammar blobs (~170 KB
  of inlined CYML text per ADR 0014). 300 KB target predates
  ADR 0014; revisiting it before 2.0 is open. `dist/vyakarana.cyr`
  is 263.3 KB.
- **Tokenize latencies (small inputs):** shell 18 µs / rust
  26 µs / json 3 µs / html-with-compose 8 µs.
- **Detection latencies:** path-only 30 ns / content sniff
  184 ns / combined asm-flavour vote 5 µs.
- **Grammar load (blob path):** 32 µs per `grammar_load` call
  — one-time cost per grammar at bootstrap.

### Changed

- **CLAUDE.md §Hardening step item 3** — bench step now
  references the concrete `tests/bcyr/vyakarana.bcyr` and
  `docs/development/performance.md`. Watch for >20%
  regressions on tokenize and detect rows.

## [1.12.1] — 2026-05-08

Pulls the deferred theme-export formats from 1.11.1's
"deferred until a real consumer asks" list. Two new
emitters; CLI surface unchanged beyond accepting two more
`--export-theme=` values. No new ADR (extends 1.11.1's
design).

### Added

- **`vyk --export-theme=helix`.** Emits a Helix `theme.toml`
  for the chosen palette (pair with `--theme=<name>`). Maps
  vyakarana kinds to Helix's TextMate-adjacent scope
  vocabulary: `keyword`, `string`, `constant.numeric`,
  `comment`, `operator` (no `keyword.` prefix), `punctuation`,
  `keyword.directive` (Helix's name for preprocessor /
  `#include` style directives), `error` (not `invalid`),
  `variable`. Header comment describes the `config.toml`
  pairing pattern.
- **`vyk --export-theme=iterm`.** Emits an iTerm
  `.itermcolors` plist (Apple property list / XML) with the
  16 ANSI colours plus `Background Color`,
  `Foreground Color`, `Cursor Color`, and `Selection Color`.
  Float channel values precomputed for each canonical byte
  value in the palette (Cyrius has no float runtime; switch
  on the byte value, return a literal float-string). Default
  theme uses a light background; dark theme inverts to black
  background + light foreground.

### Changed

- **`src/theme_export.cyr`** — header comment updated to list
  three formats; emitters added below the existing
  `theme_export_vscode`. The `_te_*_hex(theme, kind)` lookups
  are unchanged (Helix shares the kind→hex mapping with VS
  Code; iTerm uses a separate fixed 16-colour palette).
- **`src/main.cyr`** — `--export-theme=` dispatch grew from
  one format to three. Unknown formats still exit 2 via
  `usage_error`.
- **`--help`** — lists `vscode`, `helix`, `iterm` under
  `--export-theme=<format>`.

### Wiring

- `scripts/smoke.sh` — 6 new probes (helix default + dark
  with brightness check, iterm default with Ansi 0/15/
  Background Color presence, iterm dark with `0.0` channel
  value verifying the inverted background, unknown-format
  rejection).
- No new tcyr probes — emitters are pure stdout writers; the
  smoke layer covers the full output shape.

## [1.12.0] — 2026-05-08

First cut of the 1.12.x window — **fuzz + stress harness**
plus the post-1.11 **security audit**. Lays the M7 prep
groundwork: every public entry now has a fuzz harness; every
known pathological-input class has a stress probe; one LOW
finding fixed in the audit pass.

### Added

- **Fuzz harnesses (`fuzz/*.fcyr`).** Three per public-API
  entry point, runnable via `cyrius fuzz`:
  - `fuzz/tokenize.fcyr` — empty buffer, 1-byte sweep across
    256 byte values × 3 grammars, pseudorandom buffers (3
    sizes × 16 iterations × 6 grammars), adversarial inputs
    (compose nesting, comment soup, escape jumble). Asserts
    the four documented invariants: non-null tokenbuf,
    positive lens, non-decreasing starts, coverage = strlen.
  - `fuzz/detect.fcyr` — pathological paths, random byte
    buffers (3 sizes × 16 iters), BOM-only inputs, NUL-
    truncated shebangs, truncated `<?xml` / `<!DOCTYPE`
    prefixes, combined dispatch with `.s` × random content.
    Asserts every non-zero return is a registered grammar
    name.
  - `fuzz/grammar_load.fcyr` — 8 known blob round-trips,
    printable-random CYML through `_gp_parse` (3 sizes × 8
    iters), pathological CYML (empty headers, runaway
    open-quote). Asserts no crash; null-or-valid handle.
  All three pass deterministically (xorshift seeded from
  fixed constants). CI runs them via a new `cyrius fuzz`
  step after the smoke test.
- **Stress probes** in `tests/vyakarana.tcyr` 1.12.0 group:
  runaway block comment, runaway string, block-comment soup,
  broken UTF-8 mid-ident, unclosed `<style>` compose,
  6× adjacent compose blocks, 4KB ident run. Coverage
  invariant holds in every case. 707 → 717 passing.
- **Audit doc** `docs/audit/2026-05-09-1.11-closeout-audit.md`
  — covers every surface added in 1.11.0 / 1.11.1 / 1.11.2.
  0 CRITICAL / 0 HIGH / 0 MEDIUM / 1 LOW (FINDING-007, fixed
  in-pass). Carryover findings table from the 2026-04-23
  pre-1.0 audit.

### Fixed

- **FINDING-007 (LOW, audit pass).** `grammar_load`'s blob
  path didn't clamp the copy loop against `GRAMMAR_FILE_CAP -
  1`. Defense-in-depth — today's largest grammar is 6.7KB vs
  a 32KB cap, but a future grammar past 32KB would overflow
  the alloc'd buffer. One-line clamp added before the copy.

### Changed

- **CI runs `cyrius fuzz` on every PR.** New step in
  `.github/workflows/ci.yml` after the smoke test. Failing
  any harness invariant blocks the merge.

## [1.11.2] — 2026-05-08

Third (and final) sub-cut of the 1.11.x window. **Content-based
language detection** — resolves the `.s` / `.S` asm flavour
ambiguity carried since 1.2.3, plus shebang and signature
sniffing for extensionless files. New ADR (0015), one new
public module, no new grammars.

### Added

- **`src/detect.cyr` module ([ADR 0015](docs/adr/0015-content-based-detection.md)).**
  Three public entries:
  - `detect_language(path)` — extension/basename suffix match
    (moved from `src/main.cyr`; same shape).
  - `detect_language_from_content(src, src_len)` — pure byte
    sniff. Strips UTF-8 BOM, then tries shebang interp lookup
    (`bash` / `zsh` / `dash` / `sh` → `shell`; `python*` →
    `python`; `node*` → `javascript`; `ruby*` → `ruby`; `lua*`
    → `lua`; `php*` → `php`) and signature peek (`<?xml` →
    `xml`; `<!DOCTYPE html` / `<!doctype html` / `<html` →
    `html`; other `<!DOCTYPE …` → `xml`). Returns 0 when
    nothing matches.
  - `detect_language_combined(path, src, src_len)` — path
    first; if path returns `asm_x86_64` the asm flavour is
    rescored from content (see below); if path returns 0
    falls through to the content sniff.
- **Asm flavour scoring.** First 4KB scan, weighted hits for
  ARM signals (`.arch armv8` / `.arch armv7` / `b.eq` / `b.ne`
  / `ldp ` / `stp ` / ` x0,` / ` x1,` / ` w0,` / ` w1,` /
  `xzr` / `wzr`) vs x86 signals (`.intel_syntax` /
  `.att_syntax` / ` rax` / ` rdi` / ` rsi` / ` rsp` / ` rbp` /
  `syscall` / `xmm0`). Higher score wins; tie / no-signal
  defaults to `asm_x86_64`. Verified: both
  `tests/corpus/asm_x86_64.s` and `tests/corpus/asm_aarch64.s`
  auto-route to the correct grammar with zero `TK_ERROR`
  tokens — closes the long-standing `.s` extension dispatch
  hack.

### Changed

- **`vyk` reads the source file before detection.** Previously
  the file read happened inside `tokenize_file`; the function
  was renamed `tokenize_buf` and now takes a pre-read buffer +
  length. Detection runs against the same buffer, no second
  read. Net behaviour: identical for path-known extensions;
  vyk now succeeds for shebang-led extensionless files and
  picks the right asm flavour automatically.
- **`src/detect.cyr` joins `[lib] modules`** so consumers
  pulling `dist/vyakarana.cyr` via `cyrius deps` get the
  three detection entries alongside `tokenize_source` and
  `lsp_kind_*`. ADR 0001's "frozen public contracts" set
  grows by three names; documented in the consumer guide.

### Wiring

- `src/detect.cyr` — new module (≈220 lines).
- `src/main.cyr` — removed inline `detect_language` (≈120
  lines), replaced with `detect_language_combined` call;
  `tokenize_file` → `tokenize_buf`.
- `cyrius.cyml [lib] modules` — added `src/detect.cyr` after
  `src/tokenize.cyr`, before `src/lsp.cyr`.
- `tests/vyakarana.tcyr` — 25 new probes (path, content
  shebang for 6 interps, signature for 5 patterns, BOM strip,
  combined dispatch including asm flavour). 682 → 707
  passing.
- `scripts/smoke.sh` — 4 new content-detect probes
  (auto-detect both asm corpora with zero error tokens,
  shebang-routed python file with `def` keyword check, `<?xml`
  signature on extensionless file).

## [1.11.1] — 2026-05-08

Second sub-cut of the 1.11.x window. **Grammar composition**
(embedded-block routing through inner grammars), **theme
export** (emit external editor theme files from the bundled
themes), and a **self-contained dist bundle** (grammars
inlined as Cyrius string literals so downstream `cyrius deps`
consumers no longer need to vendor `grammars/`). Two new ADRs
(0013, 0014) and one new public CLI flag.

### Fixed

- **`dist/vyakarana.cyr` is now actually self-contained
  ([ADR 0014](docs/adr/0014-embedded-grammar-blobs.md)).**
  Through 1.11.0 the bundle's `bootstrap_grammars()` called
  `file_read_all("grammars/<name>.cyml")` 38 times — but
  `cyrius deps` only vendors the bundle file, not the
  `grammars/` dir. A consumer following the documented
  integration path got a tokenizer that loaded zero
  grammars and silently returned empty tokenbufs from
  `tokenize_source`. Fixed by inlining each grammar as a
  Cyrius string literal.
  - New `scripts/embed-grammars.sh` — reads every
    `grammars/*.cyml`, escapes content, writes
    `src/grammar_blobs.cyr` (gitignored). Run before
    `cyrius build` / `cyrius distlib`.
  - New module `src/grammar_blobs.cyr` (generated; in
    `[lib] modules` of `cyrius.cyml` so `cyrius distlib`
    pulls it into the bundle).
  - `grammar_load(path)` consults the blob registry first;
    falls back to `file_read_all` for the grammar-author
    dev workflow (`vyk path/to/foo.cyml`).
  - New smoke probe runs `vyk` from a temp dir with no
    `grammars/` reachable: 38 languages list, shell corpus
    tokenizes to 1560 NDJSON lines. Locks the
    self-contained guarantee against future regression.
  - **Bundle size grew from 82KB to 253KB.** Acceptable
    cost for a working integration path; the alternative
    (downstream consumers maintain a `grammars/` mirror)
    leaks vyakarana internals into every consumer's tree.

### Added

- **`match = "compose"` rule type ([ADR 0013](docs/adr/0013-grammar-composition-rule.md)).**
  Routes the body bytes between `start` and `end` markers
  through a *different* grammar named in the new `inner`
  field. New `Grammar` field `compose_rules` at offset 160
  (`GRAMMAR_SIZE` 160 → 168). New scanner step **0** in
  `tokenize_with_grammar` — runs before every other step
  because outer-grammar tokenization would eat the start
  markers byte-by-byte. New helper `_ds_try_compose_rules`
  in `src/grammars/default_scanner.cyr`. Markers emit as
  `TK_PUNCTUATION`; body tokens are recursively produced via
  the inner grammar with offsets shifted into the outer
  source's coordinate system. Graceful degradation when the
  inner grammar isn't loaded — body becomes one
  `TK_STRING`.
- **HTML grammar uses compose rules** for `<style>` → `css`
  and `<script>` → `javascript`. Closes the 1.7.0 "embedded
  blocks tokenize as plain HTML" gap. Verified: `#FF6600`
  inside a `<style>` block now tokenizes as a single
  `TK_IDENT` (CSS grammar's `#`-in-`ident_start` shape) and
  `const` / `function` / `return` inside `<script>` tokenize
  as `TK_KEYWORD` (JS grammar). Literal-prefix start match
  doesn't cover attribute-bearing forms like
  `<style type="module">`; documented limitation with a
  "when to revisit" note in the ADR.
- **`vyk --export-theme=<format>` flag.** Emits a theme file
  for the named editor format and exits. **`vscode`** is
  shipped (the most universal target — VS Code, Cursor,
  Codium, and other forks consume the same `theme.json`
  format). `helix` and `iterm` deferred until a real consumer
  asks. Pair with `--theme=<name>` to pick the source palette
  (default: `default`). New module `src/theme_export.cyr`
  holds the kind → TextMate-scope mapping plus the canonical
  hex equivalents of the ANSI codes used by the bundled
  themes.

### Changed

- **`grammars/html.cyml`** — added two compose rules ahead of
  the existing pair / line / words entries. Token count for
  `tests/corpus/concept.html` shifts 249 → 243 because the
  `<style>` block previously tokenized as several HTML tokens
  and now wraps as compose markers + inner CSS tokens.
- **Architecture note 002** — pipeline-priority table extends
  with the new step 0; "Why this order is normative" gains a
  bullet for compose-before-everything-else.
- **`src/main.cyr` --help** updated with `--export-theme=`.

### Wiring

- `src/grammar.cyr` — `compose_rules` field, `compose_rule_*`
  accessors, CYML loader handles `match = "compose"` +
  `inner` field.
- `src/grammars/default_scanner.cyr` — `_ds_try_compose_rules`
  helper, step 0 in main loop.
- `src/theme_export.cyr` — new module, only wired through
  `src/main.cyr`'s `--export-theme=` flag (CLI-only; not in
  `[lib] modules`).
- `tests/vyakarana.tcyr` — 8 new compose probes
  (CSS body keyword detection, JS body keyword detection,
  marker tokens, coverage invariant). 674 → 682 passing.
- `scripts/smoke.sh` — 4 new theme-export probes
  (`--export-theme=vscode`, dark variant, unknown format
  rejection).

## [1.11.0] — 2026-05-08

Second pre-2.0 prep wave, first sub-cut. The 1.11.x window
splits the original "external integrations" plan into three
sequential cuts so each lands cleanly:
- **1.11.0 — LSP semantic-tokens bridge (this cut).**
- 1.11.1 — Grammar composition (embedded blocks) + theme
  export.
- 1.11.2 — Content-based language detection.

### Added

- **LSP semantic-tokens bridge.** New `src/lsp.cyr` module
  with two pure functions:
  - `lsp_kind_from_token_type(name)` — string lookup.
  - `lsp_kind_from_standard_index(idx)` — integer-index
    lookup using LSP 3.17's standard 23-entry legend.
  Maps the LSP semantic-token taxonomy onto vyakarana's 10
  TK_* kinds. Direct matches for `keyword` / `comment` /
  `string` / `number` / `operator`; `regexp` collapses to
  `TK_STRING`; `modifier` → `TK_KEYWORD`; `macro` and
  `decorator` → `TK_PREPROCESSOR`; the 14 ident-flavoured
  types (`function` / `method` / `variable` / `parameter` /
  `class` / `interface` / `struct` / `enum` / `enumMember` /
  `event` / `namespace` / `type` / `typeParameter` /
  `property`) all → `TK_IDENT`. Unknown / extended-legend
  names → `TK_IDENT` (safe default; never `TK_ERROR`).
  Lets editor consumers (cyim, VS Code clients, future
  AGNOS editors) present a unified palette regardless of
  whether vyakarana or a Language Server (rust-analyzer,
  gopls, pyright, clangd, etc.) classified the bytes.
  Theme files index by `kind_name` strings per
  [architecture note 004](docs/architecture/004-theme-palette-contract.md);
  the bridge means LSP output flows through the same name
  set without forking the theme. See [ADR
  0012](docs/adr/0012-lsp-semantic-tokens-bridge.md).
- **`src/lsp.cyr` is in `[lib] modules`** so it ships in
  `dist/vyakarana.cyr`. Downstream consumers get the bridge
  for free; there's no extra `[deps]` step beyond the
  existing `[deps.vyakarana]` block.

### Wiring

- `cyrius.cyml` — `[lib] modules` extended with
  `src/lsp.cyr`.
- `tests/vyakarana.tcyr` — 38 new probe assertions covering
  every standard LSP token type by name, the index-based
  path, and the unknown-name / out-of-range fallbacks.
  636 → 674 passing.

### Out of scope (deliberately)

- **JSON-RPC / wire-protocol decoding.** Consumers handle
  their own LSP transport; vyakarana doesn't include an LSP
  client.
- **Encoded semantic-tokens stream decoding.** LSP's
  `data: number[]` array is delta-encoded
  `[deltaLine, deltaStart, length, tokenType, modifiers]`
  per token. Consumers walk the array themselves and call
  `lsp_kind_from_standard_index` (or the name-based path
  via their legend).
- **Reverse mapping (vyakarana → LSP).** Different design
  space; not needed today.

## [1.10.0] — 2026-05-08

First **pre-2.0 prep wave**. Different shape from the
language batches (1.3 – 1.9): no new grammars, but a
substantial new CLI feature, an architecture-level contract
documented for downstream consumers, and a guide for building
on top of vyakarana. The 1.10 – 1.13 prep waves bring the
1.x line to the doorstep of 2.0.0 (the streaming-tokenizer
break).

### Added

- **`vyk --theme=<name>` flag.** Renders ANSI-coloured source
  bytes instead of NDJSON. Three bundled themes:
  - `default` — moderate-saturation palette tuned for
    light-background terminals. Reference palette for
    consumers writing their own themes.
  - `dark` — bright variants tuned for dark-background
    terminals.
  - `none` — strips colour entirely. Useful for piping or
    non-tty contexts.
  Implementation lives in new `src/theme.cyr`; rendering
  walks the tokenbuf, emits the theme's ANSI prefix per kind,
  the source bytes for that span, and a reset escape.
  `theme_resolve("name")` → integer tag; unknown names exit
  with `EXIT_USAGE`. The theme module is **not** in `[lib]
  modules` — it's CLI-only; downstream consumers build their
  own renderers per the guide below.
- **Architecture note 004 — theme-palette contract.** New
  document at
  [`docs/architecture/004-theme-palette-contract.md`](docs/architecture/004-theme-palette-contract.md).
  Codifies the kind → palette slot mapping (the 10 token
  kinds, indexed by `kind_name(k)` strings) as a stable
  contract across the 1.x line. **Renaming a `kind_name` is
  breaking** (silent fallback in consumer themes). Adding an
  eleventh kind is breaking. The 10-slot floor stays — finer
  distinctions are renderer-side, applied via secondary
  palettes that introspect token text (the pattern from
  [ADR 0004](docs/adr/0004-shell-builtins-as-ident.md) and
  [ADR 0007](docs/adr/0007-rust-dollar-in-ident-start.md)).
- **Consumer integration guide.** New document at
  [`docs/guides/consumer-integration.md`](docs/guides/consumer-integration.md).
  Audience: implementers of renderers / editors / themes /
  content pipelines that sit on top of vyakarana. Covers
  `[deps.vyakarana]` setup, the public API surface
  (`tokenize_source` / tokenbuf accessors / kind constants),
  how to render via the kind-name lookup, the zero-copy
  invariant, lazy registry loading, error handling against
  the coverage invariant, the corpus-sync boundary, and
  performance expectations through 2.0.0.

### Wiring

- `src/main.cyr` — added `--theme=<name>` parsing alongside
  `--language=<lang>`, and the rendering dispatch in
  `tokenize_file`. `--help` updated to document the new flag.
- `src/theme.cyr` — new file. Three theme functions
  (`theme_default_color`, `theme_dark_color`, `theme_color`),
  the resolver (`theme_resolve`), and a constant for the
  reset escape. ASCII-only ANSI colour codes; no UTF-8 in
  the theme module itself.
- `tests/vyakarana.tcyr` — 14 new probe assertions covering
  theme name resolution (5 cases including unknown / empty),
  per-kind colour lookup for `default` / `dark` / `none`,
  cross-theme differentiation, and the reset escape. 622 →
  636 passing.
- `scripts/smoke.sh` — three new probes covering
  `--theme=default` (non-empty output containing ESC bytes),
  `--theme=none` (no ESC bytes), and `--theme=nope`
  (`EXIT_USAGE`).
- `docs/architecture/README.md` — index extended with note
  004.

## [1.9.0] — 2026-05-08

AGNOS-native language batch. Two new grammars in one cut: CYML
and LLVM-IR. **Self-hosting payoff at this cut** — vyakarana
can now tokenize its own grammar files (`grammars/*.cyml`) with
its own grammar. The CYML corpus is the **first non-stand-in
sample for a 1.x post-M3 grammar**: vidya already ships
`content/cyrius/dependencies.cyml`, so we snapshotted that
directly. No new scanner extensions needed; the multi-byte
operator (`---`) and the now-familiar sigil-in-`ident_start`
trick (this time for `@`/`%`/`!` in LLVM-IR) cover both.

### Added

- **CYML grammar.** New `grammars/cyml.cyml` +
  `tests/corpus/dependencies.cyml` (vidya snapshot of
  `vidya/content/cyrius/dependencies.cyml`, 10644 B, 659
  tokens at zero errors). The format is a TOML-shaped header
  optionally followed by `---`-delimited markdown bodies, in
  alternation. **`---` is a 3-byte operator**; backtick spans
  `` `…` `` are pair rules emitting `TK_STRING`. Otherwise the
  grammar reuses TOML's surface (`[section]`, `[[array]]`,
  `key = value`, single + double-quoted strings, `#` line
  comments, decimal / hex / octal / binary numbers).
  **Self-hosting:** `build/vyk grammars/cyml.cyml` produces
  zero errors — vyakarana can now colour its own grammar
  files, yukti config, and vidya content samples through one
  bundled grammar. Also: `detect_language` now routes `.cyml`
  to the `cyml` grammar (previously routed to `toml` as a
  best-effort fallback per the old comment in `src/main.cyr`).
- **LLVM-IR grammar.** New `grammars/llvm_ir.cyml` +
  `tests/corpus/concept.ll` (1194 tokens, zero errors).
  ADR 0006 stand-in. **`@`, `%`, `!` in `ident_start`** so
  `@global_count`, `%struct.Token`, `!llvm.module.flags` all
  tokenize as one ident — the same pragmatic move that's
  paid forward across Java annotations (1.3.0), Zig builtins
  (1.2.0), Rust macros ([ADR 0007](docs/adr/0007-rust-dollar-in-ident-start.md)),
  Elixir module attributes (1.5.0), and PHP variables
  (1.4.0). `;` line comments. Comprehensive keyword list
  covering type literals (`i8`/`i32`/`i64`/`ptr`/`void`/
  `label`/`metadata`), the LLVM instruction set
  (terminators, unary/binary/atomic/cast/memory ops),
  function attributes, parameter attributes, calling
  conventions, comparison predicates (`eq`/`ne`/`ult`/`uge`/
  `slt`/`sge`/`ord`/`oeq`/etc.), and reserved literals
  (`null`/`undef`/`poison`/`zeroinitializer`).

### Wiring

- `src/tokenize.cyr` — both added to `bootstrap_grammars()`
  (now loads 38 grammars).
- `src/main.cyr` — `.cyml` redirected from `toml` to `cyml`;
  `.ll` added for LLVM-IR.
- `scripts/smoke.sh` — both added to `--list-languages` check
  (now 38 grammars) and the corpus round-trip loop.
- `tests/vyakarana.tcyr` — three CYML probes (`[[array]]`
  table header, `---` 3-byte operator, backtick string),
  five LLVM-IR probes (`define` keyword, `i32` type keyword,
  `@global` ident, `%struct.Token` ident, `!llvm.module.flags`
  ident, `getelementptr` keyword). 599 → 622 passing.

## [1.8.0] — 2026-05-08

DevOps + infrastructure language batch. Three new grammars in
one cut: Dockerfile, Makefile, INI. All three ship with
stand-in corpora per
[ADR 0006](docs/adr/0006-standin-corpus-policy.md). No new
scanner extensions; both case-insensitive keyword matching
(ADR 0011, originally for SQL) and the `special_vars` flag
(originally for shell) paid forward — Dockerfile reuses the
former for instruction heads, Makefile reuses the latter for
automatic variables.

### Added

- **Dockerfile grammar.** New `grammars/dockerfile.cyml` +
  `tests/corpus/Dockerfile` (284 tokens, zero errors).
  **Case-insensitive instruction heads via ADR 0011** —
  `FROM` / `from` / `From` all match the canonical UPPER
  keyword list. Filename-matched (Dockerfile uses no
  extension): `detect_language` checks suffix `Dockerfile` or
  `Containerfile`, covering `./Dockerfile`,
  `/path/to/Dockerfile`, `name.Dockerfile`. Variants like
  `Dockerfile.dev` need explicit `--language=dockerfile`.
- **Makefile grammar.** New `grammars/makefile.cyml` +
  `tests/corpus/Makefile` (671 tokens, zero errors). All four
  GNU Make assignment forms (`=`, `:=`, `?=`, `+=`, `!=`).
  Automatic variables `$@`/`$?`/`$*` work via the existing
  `special_vars` flag (built for shell, char-set is `#`/`?`/
  `@`/`!`/`*`/`$`/`-`). The remaining auto-vars `$<`/`$^`/
  `$%`/`$+`/`$|` gracefully degrade to `$` op + char op —
  documented as a deliberate trade-off (extending the shared
  helper would risk false positives in shell). Conditional /
  include / define / export directives in keyword list.
  Filename-matched: `Makefile`, `makefile`, `GNUmakefile`.
- **INI grammar.** New `grammars/ini.cyml` +
  `tests/corpus/concept.ini` (327 tokens, zero errors). Both
  `;` and `#` line-comment forms; `[section]` headers; quoted
  and unquoted values. `.` in `ident_cont` so dotted-key
  sections like `[auth.providers.github]` tokenize as one
  ident. Default extension covers `.ini`/`.conf`/`.cfg`/
  `.properties` — captures most modern .conf-file shapes
  (.gitconfig, .editorconfig, systemd unit files, php.ini,
  pip / setuptools config families). nginx-specific syntax
  deferred (curly-brace blocks aren't INI-shape; if a real
  nginx corpus surfaces, fork from this grammar).

### Wiring

- `src/tokenize.cyr` — all three added to `bootstrap_grammars()`
  (now loads 36 grammars).
- `src/main.cyr` — extension dispatch: `.ini`/`.conf`/`.cfg`/
  `.properties`. Filename-suffix dispatch for Dockerfile +
  Containerfile and Makefile + makefile + GNUmakefile.
- `scripts/smoke.sh` — all three added to `--list-languages`
  check (now 36 grammars) and the corpus round-trip loop.
- `tests/vyakarana.tcyr` — three Dockerfile probes (mixing
  UPPER / lower / Mixed instruction heads to exercise ADR
  0011), three Makefile probes (`:=` op, `$@` auto-var,
  `ifeq` keyword), four INI probes (section header, both
  comment forms, dotted-section ident). 577 → 599 passing.

## [1.7.0] — 2026-05-08

Markup + styling language batch. Four new grammars in one cut:
HTML, XML, CSS, SCSS. All four ship with stand-in corpora per
[ADR 0006](docs/adr/0006-standin-corpus-policy.md). No new
scanner extensions; the multi-byte-pair-rule shape introduced
for TOML triple-quoted strings ([ADR 0008](docs/adr/0008-toml-triple-quoted-strings.md))
handled HTML's `<!-- … -->` (4-byte / 3-byte) and XML's
`<![CDATA[ … ]]>` (10-byte / 3-byte) without further work.
LESS deferred — declining adoption, and most LESS files
tokenize OK with the css.cyml grammar anyway.

### Added

- **HTML grammar.** New `grammars/html.cyml` +
  `tests/corpus/concept.html` (249 tokens, zero errors).
  `<!-- … -->` block comments via 4-byte / 3-byte pair rule;
  single + double-quoted attribute strings; `<` / `>` / `=` /
  `/` / `&` / `!` / `?` / `#` as operators. Tag names
  tokenize as plain ident (HTML5's open element set + custom
  elements is too large for a keyword list). Embedded
  `<style>` and `<script>` blocks tokenize as plain HTML at
  this layer; grammar composition for routing them to CSS / JS
  is on the **1.11.0** roadmap.
- **XML grammar.** New `grammars/xml.cyml` +
  `tests/corpus/concept.xml` (380 tokens, zero errors). Same
  shape as HTML plus `<![CDATA[ … ]]>` data sections (kind =
  string; body uninterpreted) and `<?xml … ?>` processing
  instructions (kind = preprocessor). `-` added to operators
  so ISO-8601 date components (`2026-05-08T09:00:00Z`)
  tokenize cleanly. Default extension for `.xml` / `.xsl` /
  `.xsd` / `.svg`.
- **CSS grammar.** New `grammars/css.cyml` +
  `tests/corpus/concept.css` (689 tokens, zero errors).
  `/* */` only (no line-comment form). `@`/`#`/`-` in
  `ident_start` so `@media`, `#hero`, and `--color-bg`
  (CSS custom properties) all tokenize as a single ident; the
  words rule then promotes the standard CSS at-rules
  (`@charset`/`@import`/`@media`/`@supports`/`@keyframes`/
  `@layer`/`@container`/`@scope`/etc.) to keyword. `::`
  pseudo-element op; attribute matchers `^=`/`$=`/`*=`/`~=`/
  `|=`. Float literals (`1.5rem`) deferred — the number
  scanner stops at `.` (same gap as java.cyml; would benefit
  multiple grammars).
- **SCSS grammar.** New `grammars/scss.cyml` +
  `tests/corpus/concept.scss` (526 tokens, zero errors). CSS
  superset: `//` line comments, `$variable` syntax (`$` joins
  `@`/`#`/`-` in `ident_start`), and SCSS-specific at-rules
  (`@mixin`/`@include`/`@function`/`@return`/`@if`/`@else`/
  `@each`/`@for`/`@while`/`@use`/`@forward`/`@extend`/
  `@error`/`@warn`/`@debug`/`@content`/`@at-root`) added to
  the keyword list. Modern Sass `@use` / `@forward` module
  syntax exercised in the stand-in.

### Wiring

- `src/tokenize.cyr` — all four added to `bootstrap_grammars()`
  (now loads 33 grammars).
- `src/main.cyr` — extension dispatch: `.html`/`.htm`,
  `.xml`/`.xsl`/`.xsd`/`.svg`, `.css`, `.scss`/`.sass`.
- `scripts/smoke.sh` — all four added to `--list-languages`
  check (now 33 grammars) and the corpus round-trip loop.
- `tests/vyakarana.tcyr` — two HTML probes (block comment +
  self-closing tag), two XML probes (CDATA + processing
  instruction), four CSS probes (`@media` keyword, `#hero`
  ident, `--color-bg` ident, `::` pseudo-element op), three
  SCSS probes (`$var` ident, `@mixin` keyword, `//` line
  comment). 544 → 577 passing.

## [1.6.0] — 2026-05-08

Data / query / IDL language batch. Three new grammars + one new
scanner default in one cut: SQL, GraphQL, Protobuf, plus
`case_insensitive_keywords` ([ADR 0011](docs/adr/0011-case-insensitive-keywords-default.md))
to make the SQL grammar work without doubling its keyword list.

### Added

- **`case_insensitive_keywords` default flag.** New
  `[defaults] case_insensitive_keywords = true|false`, wired
  through `Grammar` at offset 152 (`GRAMMAR_SIZE` 152 → 160),
  CYML loader, and `_ds_lookup_keyword` in the default
  scanner. When on, the words-rule lookup folds A–Z to a–z on
  both sides of the comparison so `SELECT` / `select` /
  `Select` all match the canonical (upper-case) keyword list.
  ASCII-only fold by design — UTF-8 case folding is out of
  scope. Defaults off; enabled in `grammars/sql.cyml`. Two new
  helpers in `src/grammars/default_scanner.cyr`:
  `_ds_to_lower(b)` and `_ds_word_match(src, start, w, wlen,
  fold)` — the latter delegates to `memeq` when fold=0 so
  existing 25 grammars hit zero new hot-path cost. See [ADR
  0011](docs/adr/0011-case-insensitive-keywords-default.md).
- **SQL grammar.** New `grammars/sql.cyml` +
  `tests/corpus/concept.sql` (599 tokens, zero errors).
  Dialect-neutral baseline (ANSI SQL:1992 core surface);
  PostgreSQL / MySQL / SQLite / T-SQL extensions documented as
  fork candidates in the grammar header. `--` line + `/* */`
  block comments. Single-quoted strings; double-quoted strings
  (which are technically identifiers in standard SQL) tokenize
  as `TK_STRING` — themes can re-classify by token text.
  Operators include `<>` (ANSI not-equal), `||` (string
  concat), `::` (PostgreSQL cast). Keyword list covers DDL,
  DML, joins, CTE/window, set-op, constraints, CASE, types,
  transaction, and reserved literals.
- **GraphQL grammar.** New `grammars/graphql.cyml` +
  `tests/corpus/concept.graphql` (623 tokens, zero errors).
  `$` and `@` in `ident_start` (operation variables /
  directives — `$id`, `@deprecated` tokenize as one ident).
  `"""…"""` block strings via pair rule ahead of `"…"`. `#`
  line comments. Minimal operator set (`!`, `=`, `|`, `&`,
  `...`). Keywords cover schema-definition (`type`/`enum`/
  `union`/`scalar`/`input`/`interface`/`directive`), operation
  heads (`query`/`mutation`/`subscription`/`fragment`),
  modifiers (`implements`/`extend`/`repeatable`).
- **Protobuf grammar.** New `grammars/protobuf.cyml` +
  `tests/corpus/concept.proto` (628 tokens, zero errors).
  Mechanical C-family at the token level. Primitive types
  (`int32`/`int64`/`uint32`/`string`/`bytes`/etc.) and SDL
  heads (`message`/`enum`/`service`/`rpc`/`oneof`/`map`/
  `repeated`/`reserved`) as keywords. Both proto2 and proto3
  surface covered.

### Wiring

- `src/tokenize.cyr` — all three added to `bootstrap_grammars()`
  (now loads 29 grammars).
- `src/main.cyr` — extension dispatch: `.sql`, `.graphql`/`.gql`,
  `.proto`.
- `scripts/smoke.sh` — all three added to `--list-languages`
  check (now 29 grammars) and the corpus round-trip loop.
- `tests/vyakarana.tcyr` — five SQL probes (mixing UPPER /
  lower / Mixed case to exercise ADR 0011), four GraphQL
  probes, three Protobuf probes. 517 → 544 passing.

## [1.5.0] — 2026-05-08

Functional tier language batch. Three new grammars in one cut:
Elixir, OCaml, Haskell. All three ship with stand-in corpora per
[ADR 0006](docs/adr/0006-standin-corpus-policy.md). **No new
scanner extensions were needed**; OCaml's `'a` type variables
fall through the existing char_literal helper's lifetime-
preservation logic ([ADR 0010](docs/adr/0010-char-literal-default.md))
exactly the way Rust's lifetimes do. Three grammar-author
findings worth recording:
- **Elixir uses `%` as a struct/map literal prefix** (NOT
  modulo). Adding it to operators avoids the error fallback;
  themes can secondary-palette by token-text.
- **Haskell allows `'` as ident-continuation** (prime suffix:
  `rest'`, `f''`). Putting `'` in `ident_cont` (not
  `ident_start`) is enough; char literals still route through
  step 7b first since `char_literal` runs before ident scan
  for cursor positions starting with `'`.
- **OCaml needs `'` in operators** so its char_literal yield
  path (no closing quote at the right offset) can fall through
  to the `'a`-as-`'`-plus-ident shape — same pattern Rust has
  used since 1.2.1.

### Added

- **Elixir grammar.** New `grammars/elixir.cyml` +
  `tests/corpus/concept.ex` (1646 tokens, zero errors). `@` in
  `ident_start` (module attributes). Operators include `|>`
  (pipe), `<-` (generator/receive), `->` (anonymous fn / case
  clause), `=>` (map key/value), `::` (type spec), `<>` (string
  concat), `++`/`--` (list concat/subtract), `..` (range), `=~`
  (regex match), `&&&`/`|||` (bitwise), `===`/`!==` (strict
  equality). **`%` in operators** (struct/map literal prefix).
  `"""…"""` heredoc strings via pair rule ahead of `"…"`.
- **OCaml grammar.** New `grammars/ocaml.cyml` +
  `tests/corpus/concept.ml` (1463 tokens, zero errors).
  `(* … *)` block comments via pair rule (nestable per spec —
  same simple-greedy gap as Rust). `'a` type variables work
  via the char_literal yield path: the helper returns 0 when
  no closing quote at offset 2, leaving `'` to tokenize as
  operator on the next pass and `a` as ident. **`'` added to
  operators** to complete that fall-through. Operators
  otherwise include `|>`, `<-`, `:=`, `->`, `@@`, `<>`, `**`.
- **Haskell grammar.** New `grammars/haskell.cyml` +
  `tests/corpus/concept.hs` (1357 tokens, zero errors). `--`
  line comments + `{- … -}` block comments via pair rule
  (nestable in spec — same Rust-shared gap). **`'` in
  `ident_cont`** so prime-suffixed names like `rest'`,
  `f''`, `xs'` tokenize as a single ident; standalone `'` for
  char literals still routes through step 7b first since the
  scanner pipeline runs char_literal before checking ident.
  Operators include the monadic / applicative surface
  (`>>=`, `>>`, `=<<`, `>=>`, `<=<`, `<$>`, `<*>`, `<|>`,
  `<>`), `::` type ascription, `\` lambda head, and `` ` ``
  for infix-function syntax.

### Wiring

- `src/tokenize.cyr` — all three added to `bootstrap_grammars()`
  (now loads 26 grammars).
- `src/main.cyr` — extension dispatch: `.ex`/`.exs`,
  `.ml`/`.mli`, `.hs`/`.lhs`.
- `scripts/smoke.sh` — all three added to `--list-languages`
  check (now 26 grammars) and the corpus round-trip loop.
- `tests/vyakarana.tcyr` — three or four probe assertions per
  grammar covering load + name + grammar-specific shapes
  (`|>` pipe, `%` struct literal, `(* *)` block comment, `'a`
  type-var-as-operator, `'a'` char-literal-as-string,
  `{- -}` block comment, prime-suffixed ident, `>>=` bind).
  495 → 517 passing. One probe miss caught during the cut:
  OCaml's `'a` test originally returned `TK_ERROR` because `'`
  wasn't in the operators list — fixed by adding it, with a
  comment explaining the lifetime-preservation fall-through.

## [1.4.0] — 2026-05-08

Scripting + mobile language batch. Four new grammars in one cut:
PHP, Ruby, Lua, Swift. All four ship with stand-in corpora per
[ADR 0006](docs/adr/0006-standin-corpus-policy.md) — vidya
doesn't yet ship reference samples for these languages. **No
new scanner extensions were needed**; existing 1.1.0 / 1.2.1
machinery handled everything except a pipeline-priority gotcha
in Lua (now documented as architecture guidance).

### Added

- **PHP grammar.** New `grammars/php.cyml` +
  `tests/corpus/concept.php` (1604 tokens, zero errors). `$` in
  `ident_start` so `$variable`, `$source`, `$this->pos`
  tokenize as a single ident. Operators include `->` (member
  access), `=>` (array key/value, match arms), `::` (scope
  resolution), `??` / `??=` (null-coalesce), `?->` (null-safe
  member access, PHP 8), `<=>` (spaceship), `**` / `**=`
  (power). **`\` added to operators** for namespace separator
  (`Vyakarana\Concept\Foo`, `\RuntimeException`); the
  string-pair `escape = "\\"` consumes `\<C>` inside string
  spans, so `\` outside strings cleanly tokenizes as a 1-byte
  op. Both `//` and `#` line comments. Keyword set covers PHP
  8: `enum`, `readonly`, `match`, `fn`, `mixed`, `never`.
- **Ruby grammar.** New `grammars/ruby.cyml` +
  `tests/corpus/concept.rb` (1111 tokens, zero errors). `@`
  and `$` in `ident_start` (instance/class vars, globals).
  `=begin`/`=end` block comments via pair rule (caveat: spec
  requires column-0; scanner has no column-state, documented
  in grammar header). Operators include `<=>`, `===`, `=~`/
  `!~` (regex match), `..`/`...` ranges, `&.` safe-nav, `**`/
  `**=`. **`\` added to operators** for inline regex bodies
  (`=~ /\s/`) and line-continuations.
- **Lua grammar.** New `grammars/lua.cyml` +
  `tests/corpus/concept.lua` (1713 tokens, zero errors).
  Smallest grammar in the batch — 22 reserved words, `..`/
  `~=`/`//` operators. **Both comment forms expressed as pair
  rules** (`--[[…]]` long comment, `--…\n` line comment) so
  the longer prefix can win — the scanner pipeline runs line
  rules at step 2 BEFORE pair rules at step 3, so a line-rule
  `--` would otherwise eat the `--` of `--[[` greedily.
  Documented in [architecture note 003](docs/architecture/003-pair-rule-ordering.md)
  with the workaround pattern for any future grammar that has
  both line and pair forms with a shared prefix. Variable-
  padded long brackets (`[==[…]==]`) deferred — would need a
  variable-length-delimiter rule shape, tracked alongside Ruby
  heredocs / PHP heredocs / Swift raw strings as a future ADR.
- **Swift grammar.** New `grammars/swift.cyml` +
  `tests/corpus/concept.swift` (1380 tokens, zero errors).
  `@` and `$` in `ident_start` (attributes / closure shorthand
  `$0`/`$1`). Multi-line strings `"""…"""` via pair rule
  ahead of `"…"` (same shape as
  [ADR 0008](docs/adr/0008-toml-triple-quoted-strings.md) for
  TOML). Operators include `..<` (half-open range), `...`
  (closed range), `??` (nil-coalesce), `?.` (optional chain),
  `&+`/`&-`/`&*` (overflow-checked arithmetic), `===`/`!==`
  (identity).

### Changed

- **Architecture note 003 expanded.** New "Pair-vs-line-rule
  prefix collisions" section documents the Lua finding: line
  rules run at pipeline step 2, pair rules at step 3, so a
  shared prefix between the two means the line rule always
  wins regardless of declaration order in the grammar file.
  Workaround: express both as pair rules and order longer
  prefix first. The architecture note 002 pipeline order stays
  normative — this is grammar-author guidance, not a scanner
  change.

### Wiring

- `src/tokenize.cyr` — all four added to `bootstrap_grammars()`
  (now loads 23 grammars).
- `src/main.cyr` — extension dispatch: `.php`/`.phtml`, `.rb`,
  `.lua`, `.swift`.
- `scripts/smoke.sh` — all four added to `--list-languages`
  check (now 23 grammars) and the corpus round-trip loop.
- `tests/vyakarana.tcyr` — three or four probe assertions per
  grammar covering load + name + grammar-specific shapes
  (variable interpolation, namespace separator, long comments,
  long strings, half-open range, etc.). 463 → 495 passing.

## [1.3.0] — 2026-05-08

JVM + C-family language batch. Four new grammars in one cut.
All four ship with stand-in corpora per
[ADR 0006](docs/adr/0006-standin-corpus-policy.md) — vidya
doesn't yet have reference samples for these languages, so each
gets a hand-rolled `concept.<ext>` mirroring the lexer+parser
theme used by every vidya `lexing_and_parsing/` sample.
**No new scanner extensions were needed** — the 1.1.0 / 1.2.1
machinery (`unicode_ident`, `char_literal`, block-comment pair
rule) covered all four languages without an ADR.

### Added

- **Java grammar.** New `grammars/java.cyml` +
  `tests/corpus/concept.java` (1705 tokens, zero errors). `@`
  in `ident_start` so `@Override`, `@Deprecated`,
  `@SuppressWarnings` tokenize as a single ident — same call as
  Zig's `@`-builtins (1.2.0) and Rust's `$`-macros
  ([ADR 0007](docs/adr/0007-rust-dollar-in-ident-start.md)).
  `$` also in `ident_start` for compiler-generated names.
  Operators include `->` (lambdas), `::` (method ref), `>>>`
  (unsigned right shift). Keyword set covers Java 21: `record`,
  `sealed`, `permits`, `non-sealed`, `yield`, `var`, plus the
  classic reserved words.
- **Kotlin grammar.** New `grammars/kotlin.cyml` +
  `tests/corpus/concept.kt` (1320 tokens, zero errors). `@` and
  `$` in `ident_start`. Operators include `?:` (Elvis), `?.`
  (safe-call), `!!` (not-null assert), `..` (range), `===` /
  `!==` (referential equality), `->` (lambda / when arms),
  `::` (callable reference). Keyword set covers data/sealed
  classes, `suspend`, `inline`/`noinline`/`crossinline`,
  contextual `in`/`out`/`as`/`by`/`where`.
- **C++ grammar.** New `grammars/cpp.cyml` +
  `tests/corpus/concept.cpp` (1686 tokens, zero errors). The
  language most likely to surface scanner ADR work in this cut
  — in practice the existing operator and identifier machinery
  handled templates / `::` / generics / namespaces without new
  defaults. `<` and `>` already tokenize as comparison
  operators (consumers handle the template-vs-shift
  disambiguation), `::` is a 2-char operator, and `auto` /
  `template` / `typename` are plain keywords. Operators include
  `<=>` (three-way compare, C++20), `->*` and `.*` (member
  pointer), `...` (parameter packs). Keyword set covers
  C++20-era surface (concepts, modules, coroutines).
- **C# grammar.** New `grammars/csharp.cyml` +
  `tests/corpus/concept.cs` (1399 tokens, zero errors).
  Operators include `??=` / `??` (null-coalesce assign /
  value), `?.` (null-conditional), `=>` (lambda /
  expression-body / switch arms), `..` (range). `@` and `$`
  added to the operator list (verbatim / interpolated string
  prefixes — the regular `"..."` rule absorbs the body).
  Keyword set covers C# 12-era surface including `record`,
  `init`-pattern words (`when`, `with`), and LINQ contextual
  keywords.

### Wiring

- `src/tokenize.cyr` — all four added to `bootstrap_grammars()`.
- `src/main.cyr` — extension dispatch: `.java`, `.kt`/`.kts`,
  `.cpp`/`.cc`/`.cxx`/`.hpp`/`.hxx`, `.cs`/`.csx`.
- `scripts/smoke.sh` — all four added to `--list-languages`
  check (now 19 grammars) and the corpus round-trip loop.
- `tests/vyakarana.tcyr` — three probe assertions per grammar
  (load + name + grammar-specific operator/keyword check).
  439 → 463 passing. One naming collision with the existing
  TypeScript probe (`saw_arrow`) renamed to `saw_jv_arrow` for
  the Java probe — Cyrius vars are function-scoped per
  CLAUDE.md and same-name redeclaration at function-top-level
  errors as a duplicate.

## [1.2.4] — 2026-05-08

Closeout / P(-1) hardening pass for the 1.2.x line. No
behavioural changes; cleanup, audit, and doc-sync only.

### Changed

- **Dead-code removal.** The compiler's "dead:" report had been
  flagging four vyakarana-owned functions for several builds:
  `registry_get`, `registry_count`, `grammar_count`,
  `_g_cstr_copy`. None had callers anywhere in `src/` /
  `tests/` / the dist bundle, and none were documented as
  public API. All four removed. `kind_is_valid` is also
  flagged as dead by the binary build but is intentionally
  retained — it's exported via `[lib] modules` for downstream
  consumers and is exercised by 5 test assertions; the
  comment now explains why.
- **Stale comment sweep.** Six source-comment references to
  pre-shipped milestones cleaned up: `src/token.cyr` (M0 stub
  / M5 streaming work), `src/main.cyr` (M3 will revisit),
  `src/tokenize.cyr` (hardening / 1.0.0 pass — M1 path
  retention), `src/grammars/shell.cyr` (M1 sample is integers),
  `scripts/smoke.sh` ("adding grammars in M3"). Each rewritten
  to point at current reality: docs/architecture pointers for
  invariants, docs/development/roadmap.md pointers for
  forward work.

### Security

- **1.2.x closeout audit** filed at
  [docs/audit/2026-05-08-1.2.x-closeout-audit.md](docs/audit/2026-05-08-1.2.x-closeout-audit.md).
  Covers every scanner-level change since the 2026-04-23
  baseline (`unicode_ident` / `char_literal` / four new
  grammar files / 1.2.4 dead-code cleanup). 0 CRITICAL, 0
  HIGH, 0 MEDIUM, 0 new LOW. The 2026-04-23 baseline findings
  carry forward unchanged. Bounds checks on every new
  `load8` / `alloc` reviewed and confirmed; known-CVE
  checklist re-run against the new code shape.

## [1.2.3] — 2026-05-08

### Added

- **`asm_aarch64` grammar.** New `grammars/asm_aarch64.cyml` +
  `tests/corpus/asm_aarch64.s` (snapshot of
  `vidya/content/lexing_and_parsing/asm_aarch64.s`, 8037 B,
  1367 tokens at zero `error` kinds). ARM 64-bit assembly. Same
  data-driven tokenizer as `asm_x86_64` with ARM-specific tuning:
  - `//` line comments (NOT `#` — `#` is the immediate-operand
    prefix in ARM, e.g. `mov w0, #5`, and tokenizes as a 1-byte
    operator).
  - `/* … */` block comments via the standard pair rule.
  - `.` is in BOTH `ident_start` and `ident_cont` (vs.
    `asm_x86_64` where it's only in `ident_start`), so ARM
    conditional branches `b.eq` / `b.ne` / `b.lt` / `b.hi` / etc.
    tokenize as a single `ident`. Same trick captures `.global`,
    `.is_digit_yes` (local label), and bare `.` (current-address)
    uniformly.
  - Operator set adds `!` (write-back addressing mode, e.g.
    `[sp, #-16]!`).
  - Keyword list shares the GAS directive set with `asm_x86_64`
    plus ARM-specific `.arch`, `.cpu`, `.fpu`, `.arm`, `.thumb`,
    `.code`, `.thumb_func`, `.req`, `.unreq`.
  - Opcodes (`mov`, `bl`, `stp`, `ldp`, `ldrb`, `ret`, …) and
    registers (`x0`-`x30`, `w0`-`w30`, `sp`, `pc`, `lr`, …)
    stay `TK_IDENT` per [ADR 0004](docs/adr/0004-shell-builtins-as-ident.md)
    — the ARM aarch64 instruction set is too large to enumerate.
  - **All 7 vidya `asm_aarch64.s` spot-checks come back at zero
    errors** (cleaner than `asm_x86_64`'s 6/7, since ARM has more
    uniform syntax across the corpus and there's no AT&T-vs-Intel
    split). Wired into `bootstrap_grammars`, the smoke loop, and
    five probe assertions in `tests/vyakarana.tcyr` (439 total
    passing). `.s` and `.S` continue to default to `asm_x86_64`
    in `detect_language`; ARM users pass
    `--language=asm_aarch64` explicitly. Content-based dispatch
    is in scope for 1.11.0 (external integrations / detection
    upgrades) per the restructured roadmap.

### Changed

- **Roadmap restructure.** `docs/development/roadmap.md` rewritten
  to reflect the rule that **2.x.x is reserved for breaking
  changes only**. The original "M4–M7 → 2.x" mapping moves into
  pre-2.0 1.x.x cuts: theme-palette contract + vidya reverse
  consumption land in 1.10.0, external integrations (LSP bridge,
  theme export, content-based detection, grammar composition) in
  1.11.0, fuzz/stress harness in 1.12.0, RC polish in 1.13.0.
  **2.0.0 is now the streaming-tokenizer return-type change
  alone** — the one scheduled break in the public API. The old
  "Released" forecast lines for 1.0.1 / 1.1.0 / 1.2.0 (which
  predicted plans that didn't quite happen) are pruned in favour
  of a terse retrospective list of what actually shipped.

## [1.2.2] — 2026-05-08

### Added

- **`asm_x86_64` grammar.** New `grammars/asm_x86_64.cyml` +
  `tests/corpus/asm_x86_64.s` (snapshot of
  `vidya/content/lexing_and_parsing/asm_x86_64.s`, 8167 B,
  1655 tokens at zero `error` kinds). Intel-syntax assembly
  (`.intel_syntax noprefix` declared at the top of the canonical
  sample). `.` is in `ident_start` so `.intel_syntax`,
  `.global`, `.is_digit_yes` (local label), and bare `.`
  (current-address marker) all tokenize as a single ident; the
  `[[rules]] match = "words"` lookup then promotes ~50 known
  GAS directives (`.section`, `.text`, `.global`, `.ascii`,
  `.skip`, `.align`, `.byte`/`.word`/`.long`/`.quad`,
  `.macro`/`.endm`, `.cfi_*`, etc.) to `TK_KEYWORD`. Opcodes
  (`mov`, `call`, `jne`, `xor`, `syscall`, …) and registers
  (`rax`, `rdi`, `eax`, `dil`, …) deliberately stay `TK_IDENT`
  per the [ADR 0004](docs/adr/0004-shell-builtins-as-ident.md)
  pattern — the x86_64 instruction set is too large to enumerate,
  and theme renderers can secondary-palette opcodes via
  token-text rules. `unicode_ident` and `char_literal` are both
  on; line comments are GAS-style `#`. Spot-check: 6 of 7 vidya
  `asm_x86_64.s` samples come back at zero errors. The seventh
  (`binary_formats/asm_x86_64.s`) uses **AT&T syntax**
  (`mov $1, %rax`); the `$` and `%` operand sigils aren't yet
  in any rule. AT&T support is documented in the grammar header
  as a future ADR candidate. Wired into `bootstrap_grammars`,
  `detect_language` (`.s` and `.S` default to `asm_x86_64`; ARM
  users pass `--language=asm_aarch64` explicitly), the smoke
  loop, and four probe assertions in `tests/vyakarana.tcyr`.

### Changed

- **Smoke corpus loop now passes `--language=` explicitly.**
  `scripts/smoke.sh` was previously testing extension dispatch
  alongside the grammar's correctness on its corpus. Splitting
  those concerns: the existing `--list-languages` loop still
  exercises name registration; the corpus round-trip now uses
  the explicit flag so it works for languages that share an
  extension (`.s` belongs to both `asm_x86_64` and the upcoming
  `asm_aarch64`). Behaviourally equivalent for the 13 grammars
  whose extensions don't collide.

## [1.2.1] — 2026-05-08

### Added

- **`char_literal` default flag.** New `[defaults] char_literal
  = true|false` (wired through `Grammar` at offset 144;
  `GRAMMAR_SIZE` 144 → 152), CYML loader, and a new step **7b**
  in the scanner pipeline (between Number and Operator). When on,
  the scanner recognises four char-literal shapes as a single
  `TK_STRING`: `'C'` (3 bytes), `'\C'` (4 bytes simple escape),
  `'\xHH'` (6 bytes hex escape), and 4-/5-/6-byte UTF-8 bodies.
  Returns 0 (yields to the operator step) when no closing `'`
  lands at the right offset, which is what preserves Rust
  lifetimes (`'a`, `'static`, `'_`) — they have no closing quote
  and tokenize as `'` operator + ident as before. Defaults off;
  enabled per-grammar in `grammars/c.cyml`, `grammars/rust.cyml`,
  `grammars/go.cyml`, and `grammars/zig.cyml`. Closes the only
  remaining gap that was producing `TK_ERROR` tokens in the
  vidya corpus: 4 known-failing samples
  (`vidya/content/binary_formats/rust.rs`,
  `vidya/content/error_handling/{rust.rs,go.go,zig.zig}`) all
  drop to zero errors. Five new probe assertions in
  `tests/vyakarana.tcyr` (422 total passing). See [ADR
  0010](docs/adr/0010-char-literal-default.md).
- **Architecture note 002 updated** with the new step 7b row in
  the pipeline-order table and the reasoning for why char-literal
  must precede operator (the lifetime-preservation argument).

## [1.2.0] — 2026-05-08

### Added

- **Go grammar.** New `grammars/go.cyml` + `tests/corpus/go.go`
  (snapshot of `vidya/content/lexing_and_parsing/go.go`, 7402 B,
  2151 tokens at zero `error` kinds). Covers `//` line comments,
  `/* … */` block comments (non-nestable per Go spec §3.4),
  double-quoted strings, the standard C-family operator set plus
  Go-specific `:=` short-var-decl, `<-` channel send/recv, `...`
  variadic, `&^` bit-clear (and their `=`-paired forms), and the
  25 reserved words. Predeclared identifiers (`true`, `false`,
  `nil`, `iota`, `len`, `cap`, `make`, `new`, `append`, …)
  tokenize as `ident`, not `keyword`, per the
  [ADR 0004](docs/adr/0004-shell-builtins-as-ident.md) pattern.
  Spot-check: 6 of 7 vidya `go.go` samples come back at zero
  errors; the seventh (`error_handling/go.go`) hits the
  pre-existing char-literal-with-escape gap (`'\n'`) that C and
  Rust also have. Wired into `bootstrap_grammars`,
  `detect_language` (`.go`), the smoke loop, and four probe
  assertions in `tests/vyakarana.tcyr`.
- **Zig grammar.** New `grammars/zig.cyml` + `tests/corpus/zig.zig`
  (snapshot of `vidya/content/lexing_and_parsing/zig.zig`,
  2279 tokens at zero `error` kinds). `@` is in `ident_start` so
  `@import`, `@as`, `@TypeOf`, etc. tokenize as one `ident`
  (same pragmatic move as Rust's `$` in
  [ADR 0007](docs/adr/0007-rust-dollar-in-ident-start.md);
  builtins-as-ident matches
  [ADR 0004](docs/adr/0004-shell-builtins-as-ident.md)). Operator
  set covers `=>`, `**`, `++`, `..`, plus saturating `+|`/`-|`/`*|`,
  wrapping `+%`/`-%`/`*%`, and their `=`-paired forms. Word-keyword
  set includes `orelse`, `try`, `catch`, `and`, `or`, `unreachable`,
  `comptime`, `errdefer`, etc. (~50 keywords). Spot-check: 6 of 7
  vidya `zig.zig` samples come back at zero errors; the seventh
  hits the same `'\n'` char-literal-escape gap. Wired into
  `bootstrap_grammars`, `detect_language` (`.zig`), the smoke
  loop, and four probe assertions.

### Changed

- **Test suite uses `VYK_VERSION` directly.** `tests/vyakarana.tcyr`
  now `include`s `src/version_str.cyr` and asserts the *shape*
  (`strlen > 4`, `starts with "vyk "`) of the live `VYK_VERSION`
  symbol instead of a stale literal. Eliminates a source of
  drift the version-bump checklist used to miss.
- **`tests/vyakarana.tcyr` "fake-name returns 0" assertions.**
  Replaced the legacy "zig not yet loaded" / "go not yet loaded"
  assertions with `nosuchlang` / empty-string assertions, since
  zig and go are now loaded. The contract being checked
  (unknown-language returns 0) is unchanged.

## [1.1.0] — 2026-05-08

### Added

- **`unicode_ident` default + C block comments.** New
  `[defaults] unicode_ident = true|false` flag (wired through
  `Grammar` record at offset 136; `GRAMMAR_SIZE` 136 → 144),
  CYML loader, and the default scanner — when on, bytes ≥0x80
  are accepted as both `ident_start` and `ident_cont`, so
  multi-byte UTF-8 sequences (em-dashes, smart quotes, accented
  characters) coalesce into a single `TK_IDENT` instead of
  fragmenting into per-byte `TK_ERROR`. Defaults off; enabled
  per-grammar in `grammars/c.cyml` and `grammars/markdown.cyml`.
  `grammars/c.cyml` also gains a `match = "pair"` rule for
  `/* … */` block comments (non-nestable, simple greedy match).
  Verified on `vidya/content/compression/c.c` (8 errors → 0)
  plus six other vidya C samples (all 0). See [ADR
  0009](docs/adr/0009-unicode-ident-default.md).
- **TOML triple-quoted strings.** `grammars/toml.cyml` gains
  `[[rules]]` entries for `"""…"""` (basic, escape-aware) and
  `'''…'''` (literal, no escapes), ordered ahead of the
  single-quoted rules so the longer prefix wins. Verified on
  `vidya/content/compression/concept.toml` (188 `error` tokens
  → 0); seven other vidya `concept.toml` samples likewise
  come back at zero. Pure grammar-file change — no scanner code
  was modified. See [ADR
  0008](docs/adr/0008-toml-triple-quoted-strings.md).
- **Rust macro metavariable support.** `grammars/rust.cyml` now
  has `$` in `ident_start`, so `$expr`, `$tok`, `$crate`, etc.
  tokenize as a single `ident`, and the bare `$` that leads
  `$( … )*` repetition tokenizes as a length-1 ident. Verified
  on `vidya/content/macro_systems/rust.rs` (79 `error` tokens →
  0); 5 of 6 other vidya rust samples come back clean as well
  (the sixth still hits the pre-existing byte-char-literal-with-
  escape gap, unchanged by this commit). See [ADR
  0007](docs/adr/0007-rust-dollar-in-ident-start.md).

### Changed

- **Single source of truth for `vyk --version`.** The CLI version
  literal moved from a hand-edited `var VYK_VERSION = "vyk X.Y.Z"`
  in `src/main.cyr` to a new auto-generated module
  `src/version_str.cyr` that `src/main.cyr` now `include`s. A new
  `scripts/version-bump.sh` (modeled on cyim's and cyrius's)
  regenerates the file from `VERSION` and inserts a CHANGELOG
  header in one shot — same-version invocation is supported as
  the documented "regenerate without bumping" path. Eliminates
  the fourth-file drift that nearly shipped 1.0.3 with `vyk
  --version` still reporting 1.0.2. `version_str.cyr` is
  deliberately not in `[lib] modules` — downstream consumers of
  `dist/vyakarana.cyr` don't need the CLI string.

## [1.0.3] — 2026-05-08

### Changed

- **Toolchain pin bumped to cyrius `5.9.36`** (was `5.6.0` on the
  1.0.2 cut; an interim bump to `5.9.32` was filed as blocked on an
  upstream `include`-graph regression — see
  `docs/development/issues/archived/2026-05-07-cyrius-include-graph-regression.md`).
  The regression is resolved on `5.9.36`: `cyrius build src/main.cyr
  build/vyk` is green, `cyrius test tests/vyakarana.tcyr` reports
  399/399 passing, and `scripts/smoke.sh` reports all M0+M1+M2+M3
  gates passing. No vyakarana sources changed for this cut — the
  release exists to track the new known-good toolchain pin.
- `dist/vyakarana.cyr` regenerated against 1.0.3 (no source-level
  drift; bundle stays at 1806 lines).

## [1.0.2] — 2026-04-23

### Added

- **`[lib]` block in `cyrius.cyml`** driving `cyrius distlib` →
  `dist/vyakarana.cyr`. Five modules concatenated in
  single-pass-safe dependency order: `token → grammar →
  default_scanner → shell (oracle) → tokenize`. Matches the
  pattern used by `bsp` and `yukti`.
- **`dist/vyakarana.cyr`** — single-file bundled distribution
  (~1800 lines, 60KB) committed to the repo. Consumers pull via
  `[deps.vyakarana] git = "..." tag = "1.0.2" modules =
  ["dist/vyakarana.cyr"]`. This unblocks owl's `[deps.vyakarana]`
  adoption.
- `cyrius distlib` invocation in `.github/workflows/ci.yml` with a
  drift check (fails if regenerated bundle differs from committed).
- `release.yml` packaging step now includes `dist/` in the release
  tarball.

## [1.0.1] — 2026-04-23

### Security

- **FINDING-006** (LOW) — `_sanitize_for_stderr` helper added in
  `src/main.cyr` replaces bytes < 0x20 (ASCII C0 controls including
  the 0x1B ESC that anchors every ANSI escape sequence) and 0x7F DEL
  with `?` before echoing user-supplied paths / flags on stderr.
  Wired through `io_error`, `no_grammar_error`, and `usage_error`.
  UTF-8 bytes (≥ 0x80) pass through so non-ASCII paths still echo
  legibly. Smoke script gains an ESC-in-path probe that fails if
  any raw ESC byte reaches stderr. See
  [docs/audit/2026-04-23-audit.md](docs/audit/2026-04-23-audit.md)
  for the original finding.

## [1.0.0] — 2026-04-23

First stable release. All eleven starter grammars ship; default
scanner is data-driven (grammars are CYML files); public API is
`tokenize_source(src, lang)` → `tokenbuf`. Pre-1.0 work compressed
into this header — see each sub-section for the M-by-M arc.

### Added (M3 — all 11 starter grammars shipped)
- `grammars/toml.cyml` + `tests/corpus/concept.toml` — TOML grammar
  as data. Tokenizes the vidya reference sample with zero `error`
  kinds (471 tokens, coverage 10341/10341).
- `grammars/json.cyml` + `tests/corpus/concept.json` — JSON grammar.
  Tokenizes a hand-rolled stand-in corpus (see
  [ADR 0006](docs/adr/0006-standin-corpus-policy.md) for why:
  vidya doesn't ship a JSON reference sample yet). 376 tokens,
  coverage 3380/3380.
- `grammars/cyrius.cyml` + `tests/corpus/cyrius.cyr` — Cyrius
  grammar (vidya-backed). Tokenizes the vidya reference sample
  with zero `error` kinds (2508 tokens, coverage 9233/9233). 7
  distinct keywords detected in corpus (`enum`, `fn`, `for`, `if`,
  `include`, `return`, `var`, `while`).
- `grammars/rust.cyml` + `tests/corpus/rust.rs` — Rust grammar
  (vidya-backed). 2219 tokens, zero errors, coverage 9473/9473.
  18 distinct keywords detected. Multi-char operators covered:
  `=>`, `->`, `::`, `..`, `..=`, `?`. Known gap: char literals
  (`'+'`, `'x'`) and lifetimes (`'_`) currently both tokenize with
  `'` as a standalone operator, so char-literals split into three
  tokens instead of one `string`. Coverage and zero-error bars
  hold. Likely promoted to an ADR once C ships with the same
  char-literal pattern.
- `grammars/yaml.cyml` + `tests/corpus/concept.yaml` — YAML grammar
  (hand-rolled stand-in per ADR 0006). 354 tokens, 0 errors,
  coverage 1863/1863. Keywords: `true`/`false`/`null`/`yes`/`no`/
  `on`/`off`. Anchors `&name`, aliases `*name`, merge key `<<`.
  Plain-scalar permissiveness: operators/punctuation list broadened
  to include ASCII characters that appear unquoted in YAML scalars
  (`;` `.` `(` `)` `/` `%` etc.).
- `grammars/markdown.cyml` + `tests/corpus/concept.md` — Markdown
  grammar (hand-rolled stand-in per ADR 0006). 472 tokens, 0
  errors, coverage 1733/1733. Fenced code blocks (triple-backtick
  pair) ordered before inline code (single backtick pair). ATX
  headings `#`..`######` as longest-match operators; emphasis
  `**`/`__`/`*`/`_`, strikethrough `~~`, blockquote `>`, list `-`
  all tokenize as operators. HTML comments `<!--...-->` via
  multi-byte pair rule → comment.
- **Known non-ASCII gap:** the default scanner treats bytes ≥ 0x80
  (UTF-8 multi-byte sequences) as `TK_ERROR` when they appear
  outside strings/comments. The markdown stand-in corpus swaps
  `—` for `--` to side-step. Next ADR candidate: `unicode_ident =
  true` default making high bytes valid `ident_cont`.
- `grammars/c.cyml` + `tests/corpus/c.c` — C grammar (vidya-backed).
  2451 tokens, 0 errors, coverage 9429/9429. 21 distinct keywords
  detected in corpus (break, case, char, const, default, else,
  enum, for, if, int, long, return, sizeof, static, struct,
  switch, typedef, union, unsigned, void, while). `//` line
  comments; `->`, `++` etc. as multi-char operators;
  `#include <stdio.h>` tokenizes as `#` op + ident + ... (no
  unified preprocessor kind in M3). Added `\` to operators to
  cover char-escape bytes in `'\0'`, `'\n'`, etc.
- `grammars/typescript.cyml` + `tests/corpus/typescript.ts` —
  TypeScript grammar (vidya-backed). 2009 tokens, 0 errors,
  coverage 8473/8473. `//` comments; three pair-rule string types
  (template `` ` ``, double `"`, single `'`) all with backslash
  escape; `$` as ident char; TS-specific multi-char operators
  (`=>`, `??`, `?.`, `**`, `===`, `!==`, `...`). Template
  interpolation `${expr}` stays inside the string span (not
  re-tokenized, per ADR 0003 convention).
- `grammars/javascript.cyml` + `tests/corpus/concept.js` —
  JavaScript grammar (hand-rolled stand-in per ADR 0006). 1275
  tokens, 0 errors, coverage 4827/4827. Shares defaults and three
  string types with TypeScript; keyword list is TS minus the type
  layer (`interface`, `type`, `enum`, `namespace`, visibility
  modifiers, `readonly`, `abstract`, `declare`, `implements`).
- `grammars/python.cyml` + `tests/corpus/python.py` — Python
  grammar (vidya-backed). 1790 tokens, 0 errors, coverage
  8528/8528. Triple-quoted strings via `"""` / `'''` pair rules
  ordered before single-quote pair rules; walrus `:=`, floor-div
  `//`, decorator `@` as operators (NOT `//` as comment — Python
  uses `#`). 22 distinct keywords detected in corpus including
  `match` / `case` (PEP 634 pattern matching).
- **Note on Python indentation:** the semantic INDENT / DEDENT
  tokens a full Python parser would want are NOT emitted —
  indentation tokenizes as plain `whitespace`. Coverage invariant
  and zero-error bars both hold. A consumer needing structural
  indent would post-process whitespace runs at line starts.
  Promoting to an ADR if a consumer actually wants it.
- F-string prefix cosmetic gap: `f"..."` tokenizes as `ident(f)` +
  `string("...")` rather than a unified f-string token. Same
  pattern for r/b/rb/fr prefixes. Coverage holds.
- `detect_language` maps `.sh`/`.bash` → shell, `.toml` → toml,
  `.json` → json, `.cyr` → cyrius, `.cyml` → toml, `.rs` → rust,
  `.yaml`/`.yml` → yaml, `.md`/`.markdown` → markdown, `.c`/`.h`
  → c, `.ts` → typescript, `.js`/`.mjs`/`.cjs` → javascript,
  `.py` → python.
- `--list-languages` emits **all 11 starter grammars**: `shell`,
  `toml`, `json`, `cyrius`, `rust`, `yaml`, `markdown`, `c`,
  `typescript`, `javascript`, `python`.
- `scripts/smoke.sh` M3 section: generic corpus-round-trip loop
  (one line per `lang:corpus` pair) checking exit 0, zero error
  tokens, and coverage invariant.
- 40 new tcyr assertions (17 toml + 17 json + 6 supporting)
  covering grammar load, dashed-ident behavior, signed numbers,
  keywords, and JSON structural tokens (307 total).
- [ADR 0006](docs/adr/0006-standin-corpus-policy.md) —
  stand-in corpus policy for languages vidya doesn't yet cover.

### Added (M2)
- CYML grammar loader: `grammar_load("grammars/<lang>.cyml")` parses
  a grammar file into a `Grammar` record with `[grammar]` / `[defaults]`
  / `[[rules]]` sections (minimal TOML dialect — quoted strings,
  booleans, string arrays; arrays may span lines).
- Data-driven default scanner (`src/grammars/default_scanner.cyr`)
  tokenizes any grammar's source with configured shebang / line /
  pair / words / ident / number / operator / punctuation /
  whitespace / special-var stages. Scanner dispatch follows
  [ADR 0005](docs/adr/0005-m2-rule-type-scope.md).
- `grammars/shell.cyml` — the shell grammar as data. Produces
  byte-identical NDJSON to the hand-coded `tokenize_shell` on
  `tests/corpus/shell.sh` (regression check enforced by smoke.sh).
- Grammar registry (`src/grammar.cyr`) with lazy bootstrap:
  `tokenize_source` / `has_grammar` / `print_list_languages` all
  trigger the load of bundled grammars on first use.
- `char_class_new(spec)` / `char_class_match(tbl, b)` — 256-byte
  lookup tables for ident starts/continuations, built from specs
  like `"A-Za-z_"`.
- `vyk --handcoded` — undocumented diagnostic flag routing through
  the M1 hand-coded path, used by the smoke-script regression diff.
- 178 new tcyr assertions covering the grammar loader, char-class
  helper, and a cross-tokenizer equality check on 5 probe inputs
  (267 total assertions).
- `cyml` added to `cyrius.cyml [deps] stdlib`.

### Changed (M2)
- `tokenize_source(src, "shell")` now goes through the CYML-loaded
  grammar rather than a hand-coded `if streq(lang, "shell")` branch.
- `--list-languages` enumerates from the registry (was hardcoded
  `println("shell")` in M1).
- `has_grammar(lang)` consults the registry.
- Hand-coded `tokenize_shell` retained on disk as a regression oracle
  (per [ADR 0005](docs/adr/0005-m2-rule-type-scope.md)); will be
  removed in a follow-up once M3 has additional grammars.

### Added (M1)
- Hand-coded shell tokenizer (`src/grammars/shell.cyr`) with full
  recognizers for shebang, comments, strings (single/double, escape-
  aware), keywords, identifiers, numbers (decimal / 0x / 0b / 0o),
  operators (1-char, 2-char, `<<<`), punctuation (including `[[`,
  `]]`, `((`, `))`, `;;`), and whitespace. Fallthrough to `TK_ERROR`
  preserves the coverage invariant.
- `tokenbuf` — contiguous 12-byte Token record buffer in
  `src/token.cyr`. Satisfies design-spec §6 "no allocations per
  token." See [ADR 0002](docs/adr/0002-token-storage-layout.md)
  for the storage choice.
- `vyk <file>` tokenizes a file and prints NDJSON tokens on stdout
  (`{"kind":"keyword","start":0,"len":2}`). Exit code 0 on success,
  1 if any `error` tokens, 3 on I/O error, 4 when no grammar matched.
- `vyk --language=<lang>` overrides extension-based detection.
- Extension detection: `.sh` and `.bash` → `shell`.
- `tests/corpus/shell.sh` — snapshot of vidya's shell sample;
  tokenizes with zero `error` kinds and holds the coverage invariant.
- 58 new M1 test assertions in `tests/vyakarana.tcyr` covering known
  offsets, shebang vs. comment, strings, numbers, operators, and the
  no-error-tokens contract.
- Smoke-script M1 section: round-trips the corpus, asserts zero
  error kinds, verifies coverage sum, checks `--language=shell`
  override on an extensionless file.

### Changed
- `tokenize_source(src, "shell")` now returns a `tokenbuf` handle
  instead of `0`. Calls for unknown languages still return `0`.
  (Pre-1.0 signature evolution; argument shape unchanged.)
- `has_grammar("shell")` returns 1.
- `--list-languages` prints `shell`.

## [0.1.0]

### Added
- Initial project scaffold
- Token kind palette (10 kinds: ident, keyword, string, number, comment,
  operator, punctuation, whitespace, preprocessor, error)
- Token/Span type stubs — layout locked for consumer imports (owl M3b)
- Grammar record stub (loader follows in M2)
- Tokenize runtime stub (hand-coded grammars land in M1)
- `vyk` demo binary — prints version + token-kind list
- CI workflow, smoke script, test harness
