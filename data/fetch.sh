#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p pantheon desi
release=https://raw.githubusercontent.com/PantheonPlusSH0ES/DataRelease/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon+_Data
sn=$release/4_DISTANCES_AND_COVAR
bao=https://raw.githubusercontent.com/CobayaSampler/bao_data/bb0c1c9009dc76d1391300e169e8df38fd1096db/desi_bao_dr2/desi_gaussian_bao_ALL_GCcomb
fetch() {
  curl -fsSL --retry 3 -o "$2.part" "$1"
  mv "$2.part" "$2"
}
if [ "${1:-}" = "--redshifts" ]; then
  mkdir -p pantheon/header_overrides
  while read -r hash path; do
    fetch "$release/1_DATA/${path#pantheon/}" "$path"
  done < Redshifts.sha256
  shasum -a 256 -c Redshifts.sha256
  exit
fi
if [ "${1:-}" = "--hoyt" ]; then
  release='https://raw.githubusercontent.com/tjhoyt/panplus_CorrectedLowZ/59ccc4bbee7764094840477f5fee7b00d44ed645'
  while read -r hash path; do
    fetch "$release/${path#pantheon/}" "$path"
  done < Hoyt.sha256
  shasum -a 256 -c Hoyt.sha256
  exit
fi
for path in README Pantheon+SH0ES.dat Pantheon+SH0ES_STAT+SYS.cov; do
  fetch "$sn/$path" "pantheon/$path"
done
for part in mean cov; do
  fetch "${bao}_$part.txt" "desi/$part.txt"
done
shasum -a 256 -c SHA256SUMS
