#!/usr/bin/env bash
# One-line installer for fastfetch-recoloured (downloads latest GitHub Release).
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/fatal-distro-user/fastfetch-recoloured/main/install.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/fatal-distro-user/fastfetch-recoloured/main/install.sh | sudo bash -s -- --system
set -euo pipefail

REPO="fatal-distro-user/fastfetch-recoloured"
MODE="user"
if [[ "${1:-}" == "--system" ]]; then
  MODE="system"
fi

ARCH_RAW="$(uname -m)"
case "$ARCH_RAW" in
  x86_64|amd64) ARCH="amd64" ;;
  aarch64|arm64) ARCH="arm64" ;;
  *)
    echo "Unsupported architecture: $ARCH_RAW (please build from source)." >&2
    exit 1
    ;;
esac

echo "==> Fetching latest release from GitHub (${REPO}, ${ARCH})..."
API_URL="https://api.github.com/repos/${REPO}/releases/latest"
RELEASE_JSON="$(curl -fsSL "$API_URL")"
TAR_URL="$(printf '%s' "$RELEASE_JSON" | grep -oE "https://[^\"]+-linux-${ARCH}\.tar\.gz" | head -n 1)"

if [[ -z "$TAR_URL" ]]; then
  echo "Could not find a linux-${ARCH}.tar.gz asset in the latest release." >&2
  exit 1
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "==> Downloading $(basename "$TAR_URL")..."
curl -fsSL "$TAR_URL" -o "$TMP/pkg.tar.gz"
tar -xzf "$TMP/pkg.tar.gz" -C "$TMP"

EXTRACTED="$(find "$TMP" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
if [[ "$MODE" == "system" ]]; then
  "$EXTRACTED/install.sh"
else
  "$EXTRACTED/install.sh" --user
fi

echo "==> Done! Run 'fastfetch' (or 'fastfetch -l arch' / 'fastfetch --list-logos')."
