#!/bin/sh
# Packs Shardfield, checks that the archive packs the same twice and plays
# headless from outside the checkout, and writes it to dist/release/, also as
# shardfield.clutch, whose address stays the same from one release to the next,
# with SHA256SUMS. Uses `slug` on PATH.
set -eu

repo=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
mkdir "$scratch/first" "$scratch/second" "$scratch/player"
cd "$repo"
archive=$(slug pack . "$scratch/first")
repacked=$(slug pack . "$scratch/second")
cmp "$archive" "$repacked"

cd "$scratch/player"
printf '2 space\nend 30\n' >script
SLUG_ARCADE_HEADLESS=script SLUG_ARCADE_RECORD=drawn \
    slug "$archive" --shardfield.wave=5 --shardfield.scores=none
grep -q 'WAVE 5' drawn || { echo 'The packed game did not start.' >&2; exit 1; }

name=$(basename -- "$archive")
output="$repo/dist/release"
mkdir -p "$output"
cd "$scratch/first"
cp "$name" shardfield.clutch
shasum -a 256 "$name" shardfield.clutch >SHA256SUMS
cp "$name" shardfield.clutch SHA256SUMS "$output/"
echo "Prepared $name, shardfield.clutch and SHA256SUMS in dist/release/"
