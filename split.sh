#!/usr/bin/env bash
# usage: split.sh input outdir [parts]
set -euo pipefail
in=$1; out=$2; n=${3:-10}; max=131072; maxb=10000000
mkdir -p "$out"
tr -d '\r' < "$in" | grep -Ev '^[[:space:]]*([#!]|$)' | tr 'A-Z' 'a-z' | grep -F . | LC_ALL=C sort -u > "$out/all.tmp"
total=$(wc -l < "$out/all.tmp")
[ "$total" -gt 100000 ] || { echo "list too small: $total" >&2; exit 1; }
awk -v n="$n" -v o="$out" '{f=sprintf("%s/porn-%02d.txt",o,(NR-1)%n+1); print > f}' "$out/all.tmp"
rm "$out/all.tmp"
for f in "$out"/porn-*.txt; do
  l=$(wc -l < "$f"); b=$(wc -c < "$f"); echo "$f $l lines $b bytes"
  [ "$l" -le "$max" ] && [ "$b" -le "$maxb" ] || { echo "over limit: $f" >&2; exit 1; }
done
