#!/usr/bin/env bash
# 装 url-md binary（wexin-read-mcp 的隐式依赖）
# 不跑陌生的 install.sh，从 GitHub Releases 直拉
set -euo pipefail

VERSION="v0.2.0"
case "$(uname -m)-$(uname -s)" in
  arm64-Darwin)   ASSET="url-md-aarch64-apple-darwin.tar.gz" ;;
  x86_64-Darwin)  ASSET="url-md-x86_64-apple-darwin.tar.gz" ;;
  x86_64-Linux)   ASSET="url-md-x86_64-unknown-linux-gnu.tar.gz" ;;
  *) echo "unsupported platform: $(uname -m)-$(uname -s)"; exit 1 ;;
esac

URL="https://github.com/Bwkyd/url-md/releases/download/${VERSION}/${ASSET}"
TMP=$(mktemp -d)
cd "$TMP"
echo ">> downloading $URL"
curl -fsSL "$URL" -o url-md.tgz
tar xzf url-md.tgz
chmod +x url-md

if [[ "$(uname -s)" == "Darwin" && -d /opt/homebrew/bin ]]; then
  DEST=/opt/homebrew/bin/url-md
elif [[ -d /usr/local/bin ]]; then
  DEST=/usr/local/bin/url-md
else
  mkdir -p "$HOME/.local/bin"
  DEST="$HOME/.local/bin/url-md"
fi

echo ">> moving to $DEST (may prompt for sudo)"
if [[ -w "$(dirname "$DEST")" ]]; then
  mv url-md "$DEST"
else
  sudo mv url-md "$DEST"
fi

"$DEST" --version
echo ">> OK: url-md installed at $DEST"
