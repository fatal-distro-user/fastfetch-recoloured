#!/usr/bin/env bash
# Build shareable .deb and .tar.gz release packages for fastfetch-recoloured.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="2.57.1"
DEB_VERSION="${VERSION}-recoloured1"
ARCH="$(dpkg --print-architecture 2>/dev/null || uname -m)"
BUILD_DIR="$ROOT/build"
DIST_DIR="$ROOT/dist"
STAGE_DIR="$BUILD_DIR/pkg-stage"

if ! command -v cmake >/dev/null 2>&1 && [[ -d /tmp/ff-build-venv/bin ]]; then
  export PATH="/tmp/ff-build-venv/bin:$PATH"
fi

GEN_ARGS=()
if command -v ninja >/dev/null 2>&1; then
  GEN_ARGS=(-G Ninja)
fi

echo "==> Configuring & building Release binary (${ARCH})..."
cd "$ROOT"
cmake -B "$BUILD_DIR" "${GEN_ARGS[@]}" -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr -DINSTALL_LICENSE=ON -DBUILD_FLASHFETCH=OFF
cmake --build "$BUILD_DIR" --target fastfetch -j"$(nproc)"

echo "==> Staging install tree..."
rm -rf "$STAGE_DIR" "$DIST_DIR"
mkdir -p "$STAGE_DIR" "$DIST_DIR"
DESTDIR="$STAGE_DIR" cmake --install "$BUILD_DIR" >/dev/null
strip --strip-unneeded "$STAGE_DIR/usr/bin/fastfetch" || true

# 1. Build Debian .deb package
DEB_ROOT="$BUILD_DIR/deb-pkg"
rm -rf "$DEB_ROOT"
mkdir -p "$DEB_ROOT/DEBIAN"
cp -a "$STAGE_DIR/usr" "$DEB_ROOT/"

INSTALLED_SIZE="$(du -sk "$DEB_ROOT/usr" | awk '{print $1}')"
GLIBC_VER="$(getconf GNU_LIBC_VERSION 2>/dev/null | awk '{print $2}' || echo '2.35')"

cat > "$DEB_ROOT/DEBIAN/control" <<EOF
Package: fastfetch
Version: ${DEB_VERSION}
Section: utils
Priority: optional
Architecture: ${ARCH}
Installed-Size: ${INSTALLED_SIZE}
Depends: libc6 (>= ${GLIBC_VER})
Provides: fastfetch-recoloured
Replaces: fastfetch
Maintainer: fatal-distro-user <212594498+fatal-distro-user@users.noreply.github.com>
Homepage: https://github.com/fatal-distro-user/fastfetch-recoloured
Description: Fastfetch Recoloured with 509 truecolor logos and fast default dashboard
 A custom build of Fastfetch (v${VERSION}) with all 509 built-in OS/distro
 logos upgraded to 24-bit truecolor ASCII/half-block art (including 33
 hand-crafted geometric hero emblems), a fast sub-15ms grouped dashboard
 compiled in as the default zero-config layout, and KDE Plasma 6.6+ Wayland
 protocol compatibility.
EOF

DEB_FILE="$DIST_DIR/fastfetch-recoloured_${VERSION}-1_${ARCH}.deb"
dpkg-deb --root-owner-group --build "$DEB_ROOT" "$DEB_FILE" >/dev/null
echo "==> Created $DEB_FILE ($(du -h "$DEB_FILE" | awk '{print $1}'))"

# 2. Build universal Linux .tar.gz release archive with installer
TAR_NAME="fastfetch-recoloured-${VERSION}-linux-${ARCH}"
TAR_ROOT="$BUILD_DIR/$TAR_NAME"
rm -rf "$TAR_ROOT"
mkdir -p "$TAR_ROOT"
cp -a "$STAGE_DIR/usr/bin" "$TAR_ROOT/"
cp -a "$STAGE_DIR/usr/share" "$TAR_ROOT/"
cp "$ROOT/LICENSE" "$ROOT/README.md" "$TAR_ROOT/"

cat > "$TAR_ROOT/install.sh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ "${1:-}" == "--user" ]]; then
  PREFIX="$HOME/.local"
else
  PREFIX="${PREFIX:-/usr/local}"
fi
mkdir -p "$PREFIX/bin" "$PREFIX/share/fastfetch" "$PREFIX/share/man/man1"
install -m 755 "$SRC/bin/fastfetch" "$PREFIX/bin/fastfetch"
cp -a "$SRC/share/fastfetch/presets" "$PREFIX/share/fastfetch/"
install -m 644 "$SRC/share/man/man1/fastfetch.1" "$PREFIX/share/man/man1/fastfetch.1"
echo "Installed fastfetch-recoloured to $PREFIX/bin/fastfetch"
if [[ "$PREFIX" == "$HOME/.local" && ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
  echo "Note: add '$HOME/.local/bin' to your PATH to run 'fastfetch' directly."
fi
EOF
chmod +x "$TAR_ROOT/install.sh"

TAR_FILE="$DIST_DIR/${TAR_NAME}.tar.gz"
tar -czf "$TAR_FILE" -C "$BUILD_DIR" "$TAR_NAME"
echo "==> Created $TAR_FILE ($(du -h "$TAR_FILE" | awk '{print $1}'))"

(cd "$DIST_DIR" && sha256sum "$(basename "$DEB_FILE")" "$(basename "$TAR_FILE")" > "SHA256SUMS-${ARCH}")
echo "==> Checksums (${ARCH}):"
cat "$DIST_DIR/SHA256SUMS-${ARCH}"
