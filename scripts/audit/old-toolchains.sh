#!/bin/sh
# old-toolchains.sh — does the bundle still compile, and tokenize, with
# the toolchains consumers pin?
#
# Usage: sh scripts/audit/old-toolchains.sh [VERSION ...]
#   VERSION   installed cyrius versions (~/.cyrius/versions); default:
#             the oldest installed, the newest below this tree's pin that
#             a consumer checked out beside this repo pins, and the pin
#
# `dist/vyakarana.cyr` is source: a consumer compiles it with its own pin
# and that pin's stdlib. Every gate builds with this repo's, so a stdlib
# function or a piece of syntax newer than a consumer's pin passes them
# all and breaks the consumer's build. In 2.10.2 `memmove` (stdlib since
# 6.7.19) and a negative enum value did, with owl, cyim and vidya on
# 6.7.18; building those three showed it.
#
# For each VERSION a small program that uses the push API, a reset, a
# document and detection is built against the bundle as committed, and run.
# Exit: 0 when each one builds and gives the same token count, 1 when one
# does not, 2 when there is nothing to check.
set -eu

cd "$(dirname "$0")/../.."
ROOT=$(pwd)
STORE="${CYRIUS_HOME:-$HOME/.cyrius}/versions"
PIN=$(sed -n 's/^cyrius *= *"\([0-9.]*\)".*/\1/p' cyrius.cyml | head -1)

if [ ! -d "$STORE" ]; then
    echo "old-toolchains: no $STORE" >&2
    exit 2
fi
if [ $# -eq 0 ]; then
    set -- "$(ls "$STORE" | sort -t. -k1,1n -k2,2n -k3,3n | head -1)"
    for c in owl cyim vidya; do
        [ -f "../$c/cyrius.cyml" ] || continue
        v=$(sed -n 's/^cyrius *= *"\([0-9.]*\)".*/\1/p' "../$c/cyrius.cyml" | head -1)
        case " $* " in *" $v "*) ;; *) set -- "$@" "$v" ;; esac
    done
    case " $* " in *" $PIN "*) ;; *) set -- "$@" "$PIN" ;; esac
fi

fails=0
want=
for v in "$@"; do
    if [ ! -d "$STORE/$v" ]; then
        echo "old-toolchains: $v is not installed" >&2
        exit 2
    fi
    p="$ROOT/build/audit/toolchain-$v"
    rm -rf "$p"
    mkdir -p "$p/src" "$p/build"
    cp dist/vyakarana.cyr "$p/src/vyakarana.cyr"
    cat > "$p/cyrius.cyml" <<EOF
[package]
name = "old-toolchain"
version = "0.1.0"
cyrius = "$v"
[build]
entry = "src/main.cyr"
output = "build/probe"
[deps]
stdlib = ["syscalls", "alloc", "fmt", "io", "fs", "str", "string", "vec", "args"]
EOF
    cat > "$p/src/main.cyr" <<'EOF'
include "src/vyakarana.cyr"
alloc_init();
var src = "fn main() { let x = r#\"a\"#; } // it's\n";
var n = strlen(src);
var tb = tokenbuf_new();
var s = tokenize_stream_new("rust");
tokenize_stream_feed(s, src, 10);
tokenize_stream_drain(s, tb);
tokenize_stream_feed(s, src + 10, n - 10);
tokenize_stream_finish(s, tb);
var count = tokenbuf_count(tb);
tokenbuf_reset(tb);
tokenize_stream_reset(s, "markdown");
tokenize_stream_feed(s, src, n);
tokenize_stream_finish(s, tb);
var d = tokenize_doc_new("c");
tokenize_doc_set(d, src, n);
tokenize_doc_edit(d, src, n, 3, 1, 1);
var lang = detect_language_combined("x.s", src, n);
if (lang == 0) { count = 0; }
syscall(60, count);
EOF
    got=
    if (cd "$p" && cyrius deps && cyrius build) > "$p/build.log" 2>&1; then
        rc=0
        "$p/build/probe" || rc=$?
        got=$rc
    fi
    if [ -z "$got" ]; then
        echo "FAIL $v: does not build ($p/build.log)"
        grep -a 'undefined\|error' "$p/build.log" | sort -u | head -3
        fails=$((fails + 1))
        continue
    fi
    [ -n "$want" ] || want=$got
    if [ "$got" -eq 0 ] || [ "$got" -gt 127 ] || [ "$got" != "$want" ]; then
        echo "FAIL $v: $got tokens, not $want"
        fails=$((fails + 1))
    else
        echo "ok   $v ($got tokens)"
    fi
done
echo "old-toolchains: versions=$# fails=$fails"
[ "$fails" -eq 0 ]
