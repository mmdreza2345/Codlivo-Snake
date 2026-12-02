#!/usr/bin/env bash
set -euo pipefail

bundle="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if [[ ! -x "$bundle/codlivo-snake" || ! -d "$bundle/data" || ! -d "$bundle/lib" ]]; then
  printf '%s\n' 'Run this script from the extracted Codlivo Snake Linux archive.' >&2
  exit 1
fi

if [[ $# -gt 1 ]]; then
  printf 'Usage: %s [PREFIX]\n' "$0" >&2
  exit 2
fi
if [[ $# -eq 1 ]]; then
  prefix="$(realpath -m -- "$1")"
  data_home="$prefix/share"
else
  prefix="$HOME/.local"
  data_home="${XDG_DATA_HOME:-$prefix/share}"
fi
app_dir="$data_home/codlivo-snake"
bin_dir="$prefix/bin"

if [[ -e "$bin_dir/codlivo-snake" || -L "$bin_dir/codlivo-snake" ]]; then
  if [[ ! -L "$bin_dir/codlivo-snake" ]] ||
     [[ "$(readlink -- "$bin_dir/codlivo-snake")" != "$app_dir/codlivo-snake" ]]; then
    printf 'An existing launcher uses %s.\n' "$bin_dir/codlivo-snake" >&2
    exit 1
  fi
fi

install -d "$app_dir" "$bin_dir"
cp -a -- "$bundle/codlivo-snake" "$bundle/data" "$bundle/lib" "$app_dir/"
ln -sfn -- "$app_dir/codlivo-snake" "$bin_dir/codlivo-snake"
install -Dm644 "$bundle/org.codlivo.snake.png" \
  "$data_home/icons/hicolor/512x512/apps/org.codlivo.snake.png"
install -d "$data_home/applications"

escaped_launcher="${bin_dir//\\/\\\\}"
escaped_launcher="${escaped_launcher//\"/\\\"}"
escaped_launcher="${escaped_launcher//\$/\\\$}"
escaped_launcher="${escaped_launcher//\`/\\\`}"
escaped_launcher="${escaped_launcher//%/%%}"
desktop_file="$data_home/applications/org.codlivo.snake.desktop"
while IFS= read -r line; do
  if [[ "$line" == Exec=* ]]; then
    printf 'Exec="%s/codlivo-snake"\n' "$escaped_launcher"
  else
    printf '%s\n' "$line"
  fi
done < "$bundle/org.codlivo.snake.desktop" > "$desktop_file"
chmod 0644 "$desktop_file"
printf 'Installed Codlivo Snake. Run %s/codlivo-snake.\n' "$bin_dir"
