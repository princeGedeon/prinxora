#!/usr/bin/env bash
set -euo pipefail
version="${1:-0.2.1}"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[A-Za-z0-9.-]+)?$ ]] || exit 2
bundle="$(find build/linux -type d -path '*/release/bundle' -print -quit)"
test -n "$bundle"
arch="$(dpkg --print-architecture)"
mkdir -p dist
tar -czf "dist/Prinxora-$version-linux-$arch.tar.gz" -C "$bundle" .
stage="$(mktemp -d)"
trap 'rm -rf -- "$stage"' EXIT
mkdir -p "$stage/DEBIAN" "$stage/usr/lib/prinxora" "$stage/usr/bin"
cp -a "$bundle/." "$stage/usr/lib/prinxora/"
ln -s /usr/lib/prinxora/prinxora "$stage/usr/bin/prinxora"
install -Dm644 linux/io.github.princegedeon.prinxora.desktop "$stage/usr/share/applications/io.github.princegedeon.prinxora.desktop"
install -Dm644 assets/brand/prinxora.png "$stage/usr/share/pixmaps/io.github.princegedeon.prinxora.png"
cat > "$stage/DEBIAN/control" <<EOF
Package: prinxora
Version: $version
Architecture: $arch
Maintainer: Prince Gedeon GUEDJE <86509263+princeGedeon@users.noreply.github.com>
Section: utils
Priority: optional
Depends: libc6 (>= 2.39), libgtk-3-0 | libgtk-3-0t64, libgstreamer1.0-0, libgstreamer-plugins-base1.0-0, gstreamer1.0-plugins-base, gstreamer1.0-plugins-good, libsecret-1-0, libstdc++6
Homepage: https://princegedeon.github.io/
Description: Prinxora local-first personal workspace
 Goals, projects, tasks, planning and research without a mandatory server.
EOF
dpkg-deb --build --root-owner-group "$stage" "dist/Prinxora-$version-linux-$arch.deb"
sha256sum dist/*.tar.gz dist/*.deb > dist/SHA256SUMS-linux.txt
