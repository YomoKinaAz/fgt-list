#!/usr/bin/env bash
# usage: split.sh input outdir name parts
# Splits a domain list into name-01.txt .. name-NN.txt, failing if any part exceeds the FortiGate limits.
set -euo pipefail
in=$1; out=$2; name=$3; n=$4; max=131072; maxb=10000000
mkdir -p "$out"; tmp=$(mktemp)
tr -d '\r' < "$in" | grep -Ev '^[[:space:]]*([#!]|$)' | tr 'A-Z' 'a-z' | grep -F . | LC_ALL=C sort -u > "$tmp"
total=$(wc -l < "$tmp")
[ "$total" -gt 50000 ] || { echo "$name: list too small: $total" >&2; exit 1; }
awk -v n="$n" -v p="$out/$name" '{f=sprintf("%s-%02d.txt",p,(NR-1)%n+1); print > f}' "$tmp"
rm "$tmp"
for f in "$out/$name"-*.txt; do
  l=$(wc -l < "$f"); b=$(wc -c < "$f"); echo "$f $l lines $b bytes"
  [ "$l" -le "$max" ] && [ "$b" -le "$maxb" ] || { echo "over limit: $f" >&2; exit 1; }
done
