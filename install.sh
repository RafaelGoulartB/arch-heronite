#!/usr/bin/env bash
set -euo pipefail

fail() { echo "Heronite: $*" >&2; exit 1; }

main() {
  local base=https://rafaelgoulartb.github.io/arch-heronite
  local key=74FB1BB90B24A2603437689F66C50A11CFDA226E
  local repos existing=false
  local -a elevate=()
  [[ $(uname -m) == x86_64 ]] || fail "Only x86_64 is supported."
  for cmd in pacman pacman-key pacman-conf curl gpg; do
    command -v "$cmd" >/dev/null || fail "Missing command: $cmd"
  done
  if (( EUID != 0 )); then
    command -v sudo >/dev/null || fail "Install sudo or run as root."
    elevate=(sudo)
  fi
  repos=$(pacman-conf --repo-list)
  if grep -Fxq heronite <<<"$repos"; then
    existing=true
    [[ $(pacman-conf -r heronite Server) == "$base/x86_64" &&
       $(pacman-conf -r heronite SigLevel) == $'PackageRequired\nPackageTrustedOnly\nDatabaseRequired\nDatabaseTrustedOnly' ]] ||
      fail "Existing [heronite] settings differ. Check pacman.conf before continuing."
  fi

  echo "This will trust the Heronite signing key, configure pacman and run a full system upgrade."
  tmp=$(mktemp -d)
  trap 'rm -rf -- "$tmp"' EXIT
  curl -fsSL "$base/heronite.asc" -o "$tmp/key.asc"
  # Check the primary fingerprint before touching the system keyring.
  fingerprint=$(gpg --homedir "$tmp" --batch --with-colons --show-keys "$tmp/key.asc" |
    awk -F: '$1=="pub" {primary=1} $1=="fpr" && primary {print $10; primary=0}')
  [[ $fingerprint == "$key" ]] || fail "Unexpected signing key."
  "${elevate[@]}" pacman-key --add "$tmp/key.asc"
  "${elevate[@]}" pacman-key --lsign-key "$key"
  if [[ $existing == false ]]; then
    printf '\n[heronite]\nSigLevel = Required TrustedOnly\nServer = %s/$arch\n' "$base" |
      "${elevate[@]}" tee -a /etc/pacman.conf >/dev/null
  fi
  "${elevate[@]}" pacman -Syu --needed heronite
}

# Leave stdin for the script when invoked with curl | bash.
main </dev/tty
