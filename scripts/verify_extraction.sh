#!/usr/bin/env bash
# Compare an original secret file with the file extracted from a stego image.
# usage: ./verify_extraction.sh original.txt extracted.txt
set -eu
A=${1:?original file}
B=${2:?extracted file}
echo "diff:"; diff "$A" "$B" && echo "identical"
echo "sha256:"; sha256sum "$A" "$B"
