#!/usr/bin/env bash
# Tests deploy.sh against a fake release served from file://. Needs root,
# because deploy.sh installs as root:root; `unshare -r` is enough locally.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL: $*" >&2; exit 1; }

case $(uname -m) in
  x86_64) arch=amd64 ;;
  aarch64 | arm64) arch=arm64 ;;
esac
asset=rclone-wunder-linux-$arch
mkdir -p "$tmp/latest/download" "$tmp/download/v1.0.0-wunder.1"

# publish DIR SCRIPT-BODY: put a fake binary and its checksums in DIR
publish() {
  printf '#!/bin/sh\n%s\n' "$2" > "$1/$asset"
  (cd "$1" && sha256sum "$asset" > SHA256SUMS)
}
deploy() {
  BASE_URL="file://$tmp" INSTALL_DIR="$tmp/opt" bash "$here/deploy.sh" "$@"
}

publish "$tmp/latest/download" 'echo fake latest'
publish "$tmp/download/v1.0.0-wunder.1" 'echo fake pinned'

out=$(deploy)
[[ $out == *"fake latest"* ]] || fail "latest: printed: $out"
[[ $(stat -c '%u:%g %a' "$tmp/opt/rclone") == "0:0 755" ]] || fail "owner or mode"

out=$(deploy v1.0.0-wunder.1)
[[ $out == *"fake pinned"* ]] || fail "pinned: printed: $out"

# A corrupt download must leave the installed binary alone.
echo '# tampered' >> "$tmp/latest/download/$asset"
if deploy > /dev/null 2>&1; then fail "accepted a bad checksum"; fi
[[ $("$tmp/opt/rclone") == "fake pinned" ]] || fail "bad checksum replaced the binary"

# So must a binary that doesn't run here.
publish "$tmp/latest/download" 'exit 1'
if deploy > /dev/null 2>&1; then fail "accepted a broken binary"; fi
[[ $("$tmp/opt/rclone") == "fake pinned" ]] || fail "broken binary replaced the old one"

[[ $(ls -A "$tmp/opt") == rclone ]] || fail "left temporary files behind"
echo PASS
