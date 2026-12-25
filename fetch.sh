#!/usr/bin/env bash
set -euo pipefail
tag=$1
[[ $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]
pkg="heronite-${tag#v}-1-x86_64.pkg.tar.zst"
url="https://github.com/RafaelGoulartB/Heronite/releases/download/$tag/$pkg"
mkdir -p public/x86_64
cp heronite.asc install.sh public/
echo "$tag" > public/version
cd public/x86_64
curl -fsSL --retry 3 -o "$pkg" "$url"
curl -fsSL --retry 3 -o "$pkg.minisig" "$url.minisig"
# Heronite's release key from crates/update/src/lib.rs
minisign -Vm "$pkg" -P 'RWSE2jZR7ZDsOydCTZOZivDlm7+0a3fALyFTGewUjbVbWGb6V4A2CALD'
grep -Fx "trusted comment: version:${tag#v} file:$pkg" "$pkg.minisig"
rm "$pkg.minisig"
