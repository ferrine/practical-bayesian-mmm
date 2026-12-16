#!/usr/bin/env bash
# Compile every lecture deck of both courses:
#   bayes/lectures/aNN/aNN.typ and mmm/lectures/bNN/bNN.typ -> .pdf beside the source.
# Run inside the course shell:  nix-shell --run ./build.sh
set -euo pipefail
cd "$(dirname "$0")"
shopt -s nullglob

for src in bayes/lectures/a[0-9][0-9]/a[0-9][0-9].typ mmm/lectures/b[0-9][0-9]/b[0-9][0-9].typ; do
  typst compile --root . "$src"
  echo "built ${src%.typ}.pdf"
done
