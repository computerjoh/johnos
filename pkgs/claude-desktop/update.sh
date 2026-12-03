#!/usr/bin/env bash
# Bump default.nix to the newest claude-desktop in Anthropic's apt repo.
set -euo pipefail
cd "$(dirname "$0")"
repo=https://downloads.claude.ai/claude-desktop/apt/stable
file=$(curl -fsS "$repo/dists/stable/main/binary-amd64/Packages" \
  | grep '^Filename: pool/main/c/claude-desktop/claude-desktop_' | cut -d' ' -f2 | sort -V | tail -n1)
version=$(basename "$file" | sed -E 's/^claude-desktop_(.*)_amd64\.deb$/\1/')
current=$(sed -nE 's/^  version = "(.*)";/\1/p' default.nix)
if [ "$version" = "$current" ]; then
  echo "claude-desktop already at $current"
  exit 0
fi
hash=$(nix store prefetch-file --json "$repo/$file" | jq -r .hash)
sed -i -E "s|^  version = \".*\";|  version = \"$version\";|; s|hash = \"sha256-[^\"]*\";|hash = \"$hash\";|" default.nix
echo "claude-desktop $current -> $version"
