#!/usr/bin/env bash
# install.sh — build the standalone neg-gtk theme from adw-gtk3-dark and wire
# the libadwaita sheet into the user GTK4 config.
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
data_home=${XDG_DATA_HOME:-$HOME/.local/share}
config_home=${XDG_CONFIG_HOME:-$HOME/.config}
themes_dir=$data_home/themes
dest=$themes_dir/neg-gtk

find_base() {
  local candidate
  if [ -n "${ADW_GTK3_DIR:-}" ]; then
    if [ -f "$ADW_GTK3_DIR/gtk-3.0/gtk.css" ]; then
      printf '%s\n' "$ADW_GTK3_DIR"
      return 0
    fi
    printf 'install.sh: ADW_GTK3_DIR=%s has no gtk-3.0/gtk.css\n' "$ADW_GTK3_DIR" >&2
    return 1
  fi

  local candidates=(
    "$data_home/themes/adw-gtk3-dark"
    "$HOME/.themes/adw-gtk3-dark"
    "/run/current-system/sw/share/themes/adw-gtk3-dark"
  )
  local dir
  local IFS=:
  for dir in ${XDG_DATA_DIRS:-/usr/local/share:/usr/share}; do
    candidates+=("$dir/themes/adw-gtk3-dark")
  done

  for candidate in "${candidates[@]}"; do
    if [ -f "$candidate/gtk-3.0/gtk.css" ]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done
  return 1
}

if ! base=$(find_base); then
  printf '%s\n' \
    'install.sh: adw-gtk3-dark not found; install adw-gtk3 or set ADW_GTK3_DIR=/path/to/adw-gtk3-dark' >&2
  exit 1
fi

mkdir -p "$themes_dir" "$config_home/gtk-4.0"
tmp=$(mktemp -d "$themes_dir/.neg-gtk.XXXXXX")
trap 'rm -rf -- "$tmp"' EXIT

theme=$tmp/theme
mkdir -p "$theme"
cp -RL -- "$base/." "$theme/"
chmod -R u+rwX "$theme"

if [ ! -f "$theme/gtk-4.0/gtk.css" ]; then
  printf 'install.sh: %s has no gtk-4.0/gtk.css\n' "$base" >&2
  exit 1
fi

# Later definitions win in GTK's CSS cascade, so the palette goes after the base sheet.
cat -- "$repo/gtk-3.0/gtk.css" >> "$theme/gtk-3.0/gtk.css"
if [ -f "$theme/gtk-3.0/gtk-dark.css" ]; then
  cat -- "$repo/gtk-3.0/gtk.css" >> "$theme/gtk-3.0/gtk-dark.css"
fi

cat -- "$repo/gtk-4.0/gtk.css" >> "$theme/gtk-4.0/gtk.css"
if [ -f "$theme/gtk-4.0/gtk-dark.css" ]; then
  cat -- "$repo/gtk-4.0/gtk.css" >> "$theme/gtk-4.0/gtk-dark.css"
fi

cat > "$theme/index.theme" <<'EOF'
[X-GNOME-Metatheme]
Name=neg-gtk
Type=X-GNOME-Metatheme
Comment=neg-gtk - neg.nvim palette for GTK3 and GTK4
Encoding=UTF-8
GtkTheme=neg-gtk
EOF

chmod -R u+rwX,go+rX "$theme"
rm -rf -- "$dest"
mv -- "$theme" "$dest"

# libadwaita apps ignore gtk-theme-name and read the user GTK4 sheet instead.
install -Dm644 -- "$repo/gtk-4.0/gtk.css" "$config_home/gtk-4.0/neg-gtk.css"
gtk4_css=$config_home/gtk-4.0/gtk.css
if ! grep -qF 'neg-gtk.css' "$gtk4_css" 2>/dev/null; then
  {
    printf '@import url("neg-gtk.css");\n'
    if [ -f "$gtk4_css" ]; then
      cat -- "$gtk4_css"
    fi
  } > "$tmp/gtk.css"
  mv -- "$tmp/gtk.css" "$gtk4_css"
fi

printf 'Installed neg-gtk to %s\n' "$dest"
printf 'libadwaita sheet: %s (imported from %s)\n' "$config_home/gtk-4.0/neg-gtk.css" "$gtk4_css"
printf 'Select the theme with: gsettings set org.gnome.desktop.interface gtk-theme neg-gtk\n'
printf 'or set gtk-theme-name=neg-gtk in gtk-3.0/settings.ini and gtk-4.0/settings.ini\n'
