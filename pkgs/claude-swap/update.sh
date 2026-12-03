#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
exec nix run nixpkgs#nix-update -- --flake claude-swap "$@"
