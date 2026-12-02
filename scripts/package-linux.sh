#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 2 ]]; then
  printf 'Usage: %s BUNDLE_DIRECTORY OUTPUT_DIRECTORY\n' "$0" >&2
  exit 2
fi

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
bundle="$(realpath -- "$1")"
output="$(realpath -m -- "$2")"
version="$(sed -nE 's/^version:[[:space:]]*([^+[:space:]]+).*$/\1/p' "$root/pubspec.yaml")"
binary=codlivo-snake
icon=org.codlivo.snake

if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  printf '%s\n' 'Could not determine a release version from pubspec.yaml.' >&2
  exit 1
fi

for file in "$binary" data/icudtl.dat lib/libapp.so lib/libflutter_linux_gtk.so; do
  if [[ ! -s "$bundle/$file" ]]; then
    printf 'Missing release bundle file %s.\n' "$bundle/$file" >&2
    exit 1
  fi
done

mkdir -p -- "$output"
staging="$(mktemp -d)"
trap 'rm -rf -- "$staging"' EXIT

portable="$staging/tar/$binary"
install -d "$portable"
cp -a -- "$bundle/." "$portable/"
install -m 0644 "$root/linux/$icon.desktop" "$portable/$icon.desktop"
install -m 0644 "$root/assets/icon/codlivo-snake.png" "$portable/$icon.png"
install -m 0755 "$root/scripts/install-linux.sh" "$portable/install.sh"
install -m 0644 "$root/LICENSE" "$root/NOTICE" "$portable/"
install -m 0644 "$root/assets/fonts/OFL-Vazirmatn.txt" "$portable/"
chmod -R a+rX "$portable"
tar -C "$staging/tar" -czf "$staging/codlivo-snake-linux-x64.tar.gz" "$binary"

deb="$staging/deb"
app="$deb/usr/lib/$binary"
docs="$deb/usr/share/doc/$binary"
install -d "$deb/DEBIAN" "$app" "$docs" "$deb/usr/bin"
cp -a -- "$bundle/." "$app/"
ln -s "../lib/$binary/$binary" "$deb/usr/bin/$binary"
install -Dm644 "$root/linux/$icon.desktop" "$deb/usr/share/applications/$icon.desktop"
install -Dm644 "$root/assets/icon/codlivo-snake.png"   "$deb/usr/share/icons/hicolor/512x512/apps/$icon.png"
install -m 0644 "$root/LICENSE" "$docs/copyright"
install -m 0644 "$root/NOTICE" "$root/assets/fonts/OFL-Vazirmatn.txt" "$docs/"
chmod -R a+rX "$deb/usr"
installed_size="$(du -sk -- "$deb/usr" | cut -f 1)"
cat > "$deb/DEBIAN/control" <<CONTROL
Package: codlivo-snake
Version: $version
Section: games
Priority: optional
Architecture: amd64
Maintainer: CODLIVO
Installed-Size: $installed_size
Depends: libc6 (>= 2.34), libstdc++6, libgtk-3-0 | libgtk-3-0t64, libepoxy0, libgl1
Description: Minimal offline Snake game from CODLIVO
 Play Classic or Endless Snake at three difficulty levels. Switch between
 English and Persian and keep high scores locally.
CONTROL
dpkg-deb --root-owner-group --build "$deb" "$staging/codlivo-snake-linux-x64.deb"
mv -- "$staging/codlivo-snake-linux-x64.tar.gz" "$staging/codlivo-snake-linux-x64.deb" "$output/"
