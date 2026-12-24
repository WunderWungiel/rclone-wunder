#!/usr/bin/env bash
# Install or update rclone-wunder from a GitHub release. Run as root on the
# server:
#
#   deploy.sh                     # latest release
#   deploy.sh v1.76.0-wunder.1    # a given release
#
# INSTALL_DIR sets the target directory (default /opt/rclone-wunder).
set -euo pipefail

base=${BASE_URL:-https://github.com/WunderWungiel/rclone-wunder/releases}
dir=${INSTALL_DIR:-/opt/rclone-wunder}
version=${1:-latest}

if [[ $EUID -ne 0 ]]; then
  echo "run this as root" >&2
  exit 1
fi

case $(uname -m) in
  x86_64) arch=amd64 ;;
  aarch64 | arm64) arch=arm64 ;;
  *) echo "no release for $(uname -m)" >&2; exit 1 ;;
esac
asset=rclone-wunder-linux-$arch

if [[ $version == latest ]]; then
  url=$base/latest/download
else
  url=$base/download/$version
fi

# Stage next to the target, so the final mv is an atomic rename and a running
# rclone keeps its old file.
mkdir -p "$dir"
stage=$(mktemp -d "$dir/.deploy.XXXXXX")
trap 'rm -rf "$stage"' EXIT

curl -fsSL -o "$stage/$asset" "$url/$asset"
curl -fsSL -o "$stage/SHA256SUMS" "$url/SHA256SUMS"
(cd "$stage" && sha256sum --check --strict --ignore-missing SHA256SUMS)

install -o root -g root -m 0755 "$stage/$asset" "$stage/rclone"
"$stage/rclone" version
mv -f "$stage/rclone" "$dir/rclone"
echo "installed $dir/rclone"
