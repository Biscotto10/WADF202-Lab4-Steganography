#!/usr/bin/env bash
# Compare a carrier image with its stego version: size, hash, first bytes, strings.
# usage: ./compare_carrier_stego.sh carrier.bmp stego.bmp
set -eu
C=${1:?carrier image}
S=${2:?stego image}
echo "== sizes"; stat -c "%s  %n" "$C" "$S"
echo "== sha256"; sha256sum "$C" "$S"
echo "== first 64 bytes"
echo "-- $C"; xxd -l 64 "$C"
echo "-- $S"; xxd -l 64 "$S"
echo "== readable strings mentioning secret/password/steghide in $S"
strings "$S" | grep -iE "secret|password|steghide" || echo "none found"
