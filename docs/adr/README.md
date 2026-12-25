# Architecture Decision Records

Decisions whose rationale needs to outlive the conversation that
produced them. Format roughly follows the
[Michael Nygard template](https://github.com/joelparkerhenderson/architecture-decision-record/blob/main/locales/en/templates/decision-record-template-by-michael-nygard/index.md):
Context → Decision → Consequences, with a Status line at the top.

Start a new ADR by copying [`template.md`](template.md) — it
captures the section shape we use here (Context, Decision,
Consequences with positive / negative / when-to-revisit
sub-blocks).

## Index

| #    | Title                                                                                     | Status   | Date       |
|------|-------------------------------------------------------------------------------------------|----------|------------|
| 0001 | [Corpus sync policy — checked-in snapshot](0001-corpus-sync-policy.md)                    | Accepted | 2026-04-23 |
| 0002 | [Token storage — contiguous 12-byte records via `tokenbuf`](0002-token-storage-layout.md) | Accepted | 2026-04-23 |
| 0003 | [Shell string expansions are not re-tokenized in M1](0003-string-expansion-not-retokenized.md) | Accepted | 2026-04-23 |
| 0004 | [Shell built-ins emit as `ident`, not `keyword`](0004-shell-builtins-as-ident.md)         | Accepted | 2026-04-23 |
| 0005 | [M2 rule-type scope — narrow spec rules + configured default scanner](0005-m2-rule-type-scope.md) | Accepted | 2026-04-23 |
| 0006 | [Stand-in corpus when vidya doesn't cover a bundled language](0006-standin-corpus-policy.md) | Accepted | 2026-04-23 |
| 0007 | [Rust grammar treats `$` as `ident_start`](0007-rust-dollar-in-ident-start.md)            | Accepted | 2026-05-08 |
| 0008 | [TOML grammar handles triple-quoted strings](0008-toml-triple-quoted-strings.md)         | Accepted (amended 2.10.2) | 2026-05-08 |
| 0009 | [`unicode_ident` default + C block comments](0009-unicode-ident-default.md)               | Accepted | 2026-05-08 |
| 0010 | [`char_literal` default](0010-char-literal-default.md)                                    | Accepted (escape forms widened by 0024) | 2026-05-08 |
| 0011 | [`case_insensitive_keywords` default](0011-case-insensitive-keywords-default.md)         | Accepted (amended 2.10.2) | 2026-05-08 |
| 0012 | [LSP semantic-tokens bridge mapping](0012-lsp-semantic-tokens-bridge.md)                  | Accepted | 2026-05-08 |
| 0013 | [Grammar composition rule](0013-grammar-composition-rule.md)                              | Accepted (unclosed body amended by 0032; html's typed tags added 2.10.2) | 2026-05-08 |
| 0014 | [Embedded grammar blobs in the dist bundle](0014-embedded-grammar-blobs.md)                | Accepted (blob encoding amended by 0029) | 2026-05-08 |
| 0015 | [Content-based language detection](0015-content-based-detection.md)                        | Accepted (amended 2.10.2) | 2026-05-08 |
| 0016 | [`compose_fenced` rule type for markdown fences](0016-compose-fenced-rule.md)              | Accepted (unclosed fence amended by 0032 in 2.9.10, reverted 2.9.12; where a fence opens amended 2.10.2) | 2026-05-08 |
| 0017 | [Streaming tokenizer API (2.0)](0017-streaming-api.md)                                     | Accepted | 2026-05-08 |
| 0018 | [Vendored stdlib snapshot is gitignored, not committed](0018-vendored-stdlib-gitignored.md) | Accepted | 2026-05-27 |
| 0019 | [`compose_region` rule type for open-ended regions](0019-compose-region-rule.md)           | Accepted | 2026-07-31 |
| 0020 | [When `TK_ERROR` is correct and when it is a grammar hole](0020-tk-error-adjudication.md) | Accepted (amended 2.10.2) | 2026-07-31 |
| 0021 | [`Token.start` / `Token.len` stay u32; the 4 GiB stream ceiling is deliberate](0021-token-span-width-ceiling.md) | Accepted | 2026-08-20 |
| 0022 | [`start_after`: a line rule that only opens at a word boundary](0022-line-rule-start-after.md) | Accepted (amended 2.10.2: pair rules and fences too) | 2026-10-20 |
| 0023 | [`heredoc` rule type for here-documents](0023-heredoc-rule.md)                        | Accepted (search budget superseded by 0028; extended by 0030; amended 2.10.2) | 2026-10-20 |
| 0024 | [Char-literal escape forms beyond `'\C'` / `'\xHH'`](0024-char-literal-escape-forms.md) | Accepted (amends 0010) | 2026-10-20 |
| 0025 | [Grammars declare their detection routes; `detect.cyr` stays compiled](0025-detection-declared-by-grammars.md) | Accepted (amended 2.10.2) | 2026-10-20 |
| 0026 | [Number literal shapes: floats, digit separators, datetimes](0026-number-literal-shapes.md) | Accepted (amended 2.10.2) | 2026-10-20 |
| 0027 | [String prefixes, identifier lead bytes, next-byte line rules](0027-prefixes-lead-bytes-next-byte-rules.md) | Accepted (amended 2.10.2) | 2026-10-20 |
| 0028 | [Streaming engine: scanner-reported holds, watches and groups](0028-streaming-holds-watches-groups.md) | Accepted (supersedes 0023's search budget; open regions stream since 2.9.10, 0032; amended 2.10.2) | 2026-10-20 |
| 0029 | [Compacted grammar blobs, a POSIX generator, a checked size budget](0029-compacted-blobs-posix-generator-size-budget.md) | Accepted (amends 0014; size limit removed in 2.9.8) | 2026-10-21 |
| 0030 | [Heredoc rule: computed closers and Ruby / PHP terminators](0030-heredoc-computed-closers.md) | Accepted (extends 0023; amended 2.10.2) | 2026-10-27 |
| 0031 | [`detect_language_registered`: routing by the registry's declarations](0031-detect-language-registered.md) | Accepted (amended 2.10.2) | 2026-10-27 |
| 0032 | [Unclosed compose bodies run to the end; open regions stream](0032-resumable-compose-regions.md) | Accepted (extends 0028; amends 0013, 0016; fences excluded since 2.9.12; amended 2.10.2) | 2026-10-27 |
| 0033 | [Incremental retokenization: documents that restart their stream](0033-incremental-retokenization.md) | Accepted (amended 2.9.12, 2.10.2) | 2026-10-27 |
| 0034 | [Reusing streams and tokenbufs; the registry's order is a contract](0034-reusing-streams-and-registry-order.md) | Accepted (amended 2.10.2) | 2026-12-24 |

## Conventions

- **Filename:** `NNNN-short-kebab-title.md`, zero-padded to four digits.
- **Never rewrite an Accepted ADR's decision in place** — if a
  decision needs to change, open a new ADR that marks the old one
  Superseded (or amended, as 0024 does 0010) and update this index.
  A factual correction goes in beside the text it corrects as a
  dated *(Amended X.Y.Z: …)* note that keeps the original wording.
- **Keep them short.** An ADR is a record, not an essay. If you
  find yourself writing more than a page of Context, the decision
  is probably more than one decision.
- **Small decisions don't need ADRs.** File these for choices with
  cross-module or cross-milestone blast radius: data layouts, on-disk
  formats, policy picks, anything that'll confuse a future reader
  who asks "why did they do it that way?"
