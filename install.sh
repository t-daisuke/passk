#!/bin/sh
# passk のバイナリを取得して置く。
#
#   curl -fsSL https://raw.githubusercontent.com/t-daisuke/passk/main/install.sh | sh
#
#   PASSK_INSTALL_DIR  置き場所（既定は ~/.local/bin）
#   PASSK_VERSION      取得する版（例: 0.0.1。既定は最新）
#   PASSK_BASE_URL     取得元（確認用。既定は GitHub のリリース）
set -eu

repo=t-daisuke/passk
dir=${PASSK_INSTALL_DIR:-$HOME/.local/bin}

os=$(uname -s | tr '[:upper:]' '[:lower:]')
case "$os" in
  darwin | linux) ;;
  *) echo "passk: no binary for $os (darwin and linux only)" >&2; exit 1 ;;
esac
arch=$(uname -m)
case "$arch" in
  x86_64 | amd64) arch=amd64 ;;
  arm64 | aarch64) arch=arm64 ;;
  *) echo "passk: no binary for $arch (amd64 and arm64 only)" >&2; exit 1 ;;
esac

if [ -n "${PASSK_VERSION:-}" ]; then
  base=https://github.com/$repo/releases/download/v$PASSK_VERSION
else
  base=https://github.com/$repo/releases/latest/download
fi
base=${PASSK_BASE_URL:-$base}
asset=passk_${os}_${arch}.tar.gz

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL "$base/$asset" -o "$tmp/$asset"
curl -fsSL "$base/checksums.txt" -o "$tmp/checksums.txt"

# 取得したものが、リリースに載せたものと同じであることを確かめる。
if command -v sha256sum >/dev/null 2>&1; then
  got=$(sha256sum "$tmp/$asset" | cut -d ' ' -f 1)
else
  got=$(shasum -a 256 "$tmp/$asset" | cut -d ' ' -f 1)
fi
want=$(awk -v name="$asset" '$2 == name { print $1 }' "$tmp/checksums.txt")
if [ -z "$want" ] || [ "$got" != "$want" ]; then
  echo "passk: checksum of $asset does not match (got $got, want ${want:-nothing})" >&2
  exit 1
fi

tar -xzf "$tmp/$asset" -C "$tmp" passk
mkdir -p "$dir"
mv "$tmp/passk" "$dir/passk"
chmod 755 "$dir/passk"

echo "installed $("$dir/passk" version) to $dir/passk"
case ":$PATH:" in
  *":$dir:"*) ;;
  *) echo "add it to PATH:  export PATH=\"$dir:\$PATH\"" ;;
esac
echo "to remove: passk uninstall --yes && rm $dir/passk"
