#!/usr/bin/env bash
set -euo pipefail
tag=$1
[[ $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]
pkg="heronite-${tag#v}-1-x86_64.pkg.tar.zst"
url="https://github.com/RafaelGoulartB/Heronite/releases/download/$tag"
mkdir -p public/x86_64
cp heronite.asc install.sh public/
echo "$tag" > public/version
cd public/x86_64
curl -fsSL --retry 3 -o SHA256SUMS "$url/SHA256SUMS"
curl -fsSL --retry 3 -o SHA256SUMS.minisig "$url/SHA256SUMS.minisig"
# Heronite's release key from crates/update/src/lib.rs
minisign -Vm SHA256SUMS -P 'RWSE2jZR7ZDsOydCTZOZivDlm7+0a3fALyFTGewUjbVbWGb6V4A2CALD'
grep -Fx "trusted comment: version:${tag#v} file:SHA256SUMS" SHA256SUMS.minisig
hash=$(awk -v pkg="$pkg" 'NF == 2 && $2 == pkg { print $1 }' SHA256SUMS)
[[ $hash =~ ^[a-f0-9]{64}$ ]]
curl -fsSL --retry 3 -o "$pkg" "$url/$pkg"
printf '%s  %s\n' "$hash" "$pkg" | sha256sum --check --strict
rm SHA256SUMS SHA256SUMS.minisig
