#!/bin/sh
# Install a verified release for the current Linux architecture.
set -eu
version=33.4.2
case "$(uname -m)" in
    x86_64) arch=amd64; hash=87817a0cdc77ebb8d037784bc13544966e4a3010dd4f18ebf0ebcb306e284aa2 ;;
    aarch64|arm64) arch=arm64; hash=0b7624ee34f11d616d8d0f03a3762518d379b14e89d2d34928281975eccbd0f2 ;;
    *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
curl -fsSL --retry 3 "https://github.com/JanDeDobbeleer/oh-my-posh/releases/download/v$version/posh-linux-$arch" -o "$tmp"
printf '%s  %s\n' "$hash" "$tmp" | sha256sum -c -
install -m 0755 "$tmp" /usr/local/bin/oh-my-posh
