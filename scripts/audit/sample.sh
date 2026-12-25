#!/bin/sh
# sample.sh — a repeatable sample of real files for the other sweeps: up
# to N files per grammar, routed by the extensions and filenames the
# grammars declare, and up to N `#!` scripts without an extension.
#
# Usage: sh scripts/audit/sample.sh [-n N] [-s SEED] DIR... > LIST
#        sh scripts/audit/coverage-sweep.sh - < LIST
#   N default 250, SEED default 1. The same tree, N and SEED give the same
#   list, whatever order the file system lists its directories in.
#
# Regular files of 1 byte to 1 MiB (the CLI's cap) that can be read;
# symlinks, .git/, node_modules/ and __pycache__/ are skipped. The paths go
# to stdout, each as DIR was given; one line per group to stderr: its
# name, files found, files taken.
#
# Exit: 0, or 2 on a bad option, a DIR that is none, or an empty sample.
set -eu

N=250; SEED=1
while [ $# -gt 0 ]; do
    case "$1" in
        -n) N=$2; shift 2 ;;
        -s) SEED=$2; shift 2 ;;
        --) shift; break ;;
        -?*) echo "sample: unknown option $1" >&2; exit 2 ;;
        *) break ;;
    esac
done
case "$N$SEED" in *[!0-9]*) echo "sample: -n and -s take a number" >&2; exit 2 ;; esac
if [ $# -eq 0 ]; then
    echo "usage: sample.sh [-n N] [-s SEED] DIR..." >&2
    exit 2
fi
for d in "$@"; do
    if [ ! -d "$d" ]; then
        echo "sample: $d: not a directory" >&2
        exit 2
    fi
done

ROOT=$(cd "$(dirname "$0")/../.." && pwd)

# The routes as `GRAMMAR<tab>KEY<tab>VALUE` lines first, a blank line, then
# the paths, byte-sorted. A directory `find` may not enter is not an error,
# and a name with a line break is left out: the lists hold a path per line.
{
    LC_ALL=C awk '
        FNR == 1 { name = "" }
        /^name[ \t]*=/ { split($0, q, "\""); if (name == "") { name = q[2] } }
        /^(extensions|filenames)[ \t]*=/ {
            key = $1; sub(/=.*/, "", key)
            k = split($0, q, "\"")
            for (i = 2; i < k; i += 2) { print name "\t" key "\t" q[i] }
        }' "$ROOT"/grammars/*.cyml
    echo
    { find "$@" \( -name .git -o -name node_modules -o -name __pycache__ -o -name '*
*' \) -prune -o -type f -size -2049 ! -size 0 -print 2> /dev/null || :; } | LC_ALL=C sort -u
} | LC_ALL=C awk -v n="$N" -v seed="$SEED" '
    # 1 .. k: a Lehmer generator, the same under every awk (rand() is not).
    function pick(k) { x = (x * 16807) % 2147483647; return x % k + 1 }
    BEGIN { x = (seed * 2654435 + 1) % 2147483646 + 1; paths = 0 }
    paths == 0 && $0 == "" { paths = 1; next }
    paths == 0 {
        split($0, r, "\t")
        if (r[2] == "filenames") { file[r[3]] = r[1] } else { ext[r[3]] = r[1] }
        next
    }
    {
        base = $0; sub(/.*\//, "", base)
        g = ""
        if (base in file) { g = file[base] }
        else if (match(base, /\.[^.]*$/)) {
            e = substr(base, RSTART)
            if (e in ext) { g = ext[e] }
        }
        else { g = "#!" }
        if (g == "") { next }
        got = (getline line < $0)
        close($0)
        if (got <= 0) { next }
        if (g == "#!" && substr(line, 1, 2) != "#!") { next }
        # Reservoir: every file of a group is as likely to be taken.
        c = ++seen[g]
        if (c <= n) { s = c } else { s = pick(c) }
        if (s <= n) { take[g, s] = $0 }
    }
    END {
        for (g in seen) {
            c = seen[g]; if (c > n) { c = n }
            for (i = 1; i <= c; i++) { print take[g, i] }
            printf "%-14s %7d %4d\n", g, seen[g], c > "/dev/stderr"
            all += c
        }
        if (all == 0) { print "sample: no file has a grammar" > "/dev/stderr"; exit 2 }
    }'
