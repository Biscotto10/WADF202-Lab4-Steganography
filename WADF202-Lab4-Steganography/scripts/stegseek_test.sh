#!/usr/bin/env bash
# Run a controlled StegSeek dictionary test against a stego image.
# usage: ./stegseek_test.sh stego.bmp wordlist.txt
set -eu
STEGO=${1:?stego image}
WORDLIST=${2:?wordlist file}
if ! command -v stegseek >/dev/null 2>&1; then
  echo "stegseek is not installed. On Kali/Debian: sudo apt install stegseek"
  exit 1
fi
stegseek "$STEGO" "$WORDLIST"
