#!/usr/bin/env bash
# Re-check that the carrier image and the two stego images have not changed
# since the hashes were first recorded. Run from ~/WADF202-Lab4.
set -u
cd "${1:-$HOME/WADF202-Lab4}" || exit 1
echo "== carrier image (Part A)"
sha256sum partA/tower_original_image_for_lab.bmp
echo "expected: 6508bebb94bd8ec0833b9f85580cda4261d89632ddc89e7f9f7093b5e653c4db"
echo "== stego image, password 1234 (Part C)"
sha256sum partC/tower_stego_lab4.bmp
echo "expected: 847e6efd8b858d069e7f126744fd0e1531f0a3d2f5d0ddf590315c6b38de9c2c"
echo "== stego image, Part G, password admin"
sha256sum partG/my_stego_image.bmp
echo "expected: a7bad9819ee40817189a2c8ca64d66a7898c328359cf8eaed0c91c43a6b6d544"
