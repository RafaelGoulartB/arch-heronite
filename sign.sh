#!/usr/bin/env bash
set -euo pipefail
export GNUPGHOME
GNUPGHOME=$(mktemp -d)
trap 'rm -rf "$GNUPGHOME"' EXIT
key=74FB1BB90B24A2603437689F66C50A11CFDA226E
gpg --batch --import
cd public/x86_64
pkg="heronite-$(sed 's/^v//' ../version)-1-x86_64.pkg.tar.zst"
gpg --batch -u "$key" --detach-sign "$pkg"
repo-add --sign --key "$key" --include-sigs heronite.db.tar.gz "$pkg"
# Pages needs regular files at the URLs pacman requests.
for file in heronite.db heronite.files; do
  cp --remove-destination "$file.tar.gz" "$file"
  cp --remove-destination "$file.tar.gz.sig" "$file.sig"
done
gpg --verify heronite.db.sig heronite.db
gpg --verify "$pkg.sig" "$pkg"
