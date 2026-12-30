#!/usr/bin/env bash
# Build a versioned .deb package (target/deb/net-watch_<version>_<arch>.deb).
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION=$(grep -m1 '^version' Cargo.toml | sed 's/.*"\(.*\)"/\1/')
ARCH_DEB="${ARCH_DEB:-amd64}"
# Depends is overrideable. Compute a precise list on the target distro with:
#   dpkg-shlibdeps -O target/release/net-watch
DEPENDS="${DEPENDS:-libc6, libgcc-s1}"

cargo build --release

STAGE="target/deb/net-watch_${VERSION}_${ARCH_DEB}"
rm -rf "$STAGE"
mkdir -p "$STAGE/DEBIAN" \
         "$STAGE/usr/bin" \
         "$STAGE/usr/share/applications" \
         "$STAGE/usr/share/icons/hicolor/256x256/apps" \
         "$STAGE/usr/share/doc/net-watch"

install -m755 target/release/net-watch "$STAGE/usr/bin/"
install -m644 packaging/net-watch.desktop "$STAGE/usr/share/applications/net-watch.desktop"
install -m644 assets/icon.png "$STAGE/usr/share/icons/hicolor/256x256/apps/net-watch.png"
install -m644 -t "$STAGE/usr/share/doc/net-watch" LICENSE THIRD-PARTY-LICENSES.md

cat > "$STAGE/DEBIAN/control" <<CTRL
Package: net-watch
Version: ${VERSION}
Section: net
Priority: optional
Architecture: ${ARCH_DEB}
Maintainer: Net Watch contributors <noreply@example.invalid>
Homepage: https://github.com/billy1204/net-watch
Depends: ${DEPENDS}
Description: Desktop app that monitors your internet connection
 A small desktop app that sits in the tray, keeps an eye on your internet
 connection, and keeps a record you can show your provider when it drops.
CTRL

mkdir -p target/deb
OUT="target/deb/net-watch_${VERSION}_${ARCH_DEB}.deb"
if dpkg-deb --help 2>&1 | grep -q -- '--root-owner-group'; then
  dpkg-deb --build --root-owner-group "$STAGE" "$OUT"
else
  dpkg-deb --build "$STAGE" "$OUT"
fi
echo "Built $OUT"
