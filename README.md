# neg-gtk

A dark GTK theme built from the [neg.nvim](https://github.com/neg-serg/neg.nvim) palette:
pure black ground, neutral raised surfaces, a steel-blue text ramp and a `#005faf` accent.
The same stops recolor both GTK3 and GTK4 / libadwaita on top of
[adw-gtk3](https://github.com/lassekongo83/adw-gtk3).

## Screenshots

Captured at 1920x1055 with the theme active on Hyprland (HiDPI, downscaled from 3840x2110).
The frames are assets of the [`shots`](https://github.com/neg-serg/neg-gtk/releases/tag/shots)
release, so a clone stays lightweight.

### GTK3 — widget factory

![GTK3 widget factory](https://github.com/neg-serg/neg-gtk/releases/download/shots/gtk3-widget-factory.png)

### GTK4 — widget factory

![GTK4 widget factory](https://github.com/neg-serg/neg-gtk/releases/download/shots/gtk4-widget-factory.png)

### libadwaita — preferences rows

![libadwaita preferences](https://github.com/neg-serg/neg-gtk/releases/download/shots/libadwaita.png)

## Palette

| Stop | Hex | Use |
| --- | --- | --- |
| ground | `#000000` | windows, views, text base |
| panel | `#0f0f0f` | header bars, sidebars |
| card | `#141414` | cards, dialogs, popovers |
| border | `#272727` | borders and active rows |
| foreground | `#a4b3c6` | primary text |
| muted | `#6c7e96` | secondary text |
| accent | `#005faf` | suggested actions, switches, focus |
| link | `#5c9fdf` | links and accent text |
| selection | `#0d1824` | text selection |
| error | `#cf4f88` | destructive and error text |
| success | `#53a6a6` | success text |
| warning | `#c8a8ef` | warning text |

The full set, including hover/active surfaces and status backgrounds, lives in the two sheets.

## Layout

- `gtk-3.0/gtk.css` — GTK3 palette and widget overrides layered on `adw-gtk3-dark`.
- `gtk-4.0/gtk.css` — the same stops plus libadwaita `:root` variables; this is also the sheet installed as the user libadwaita override.
- `install.sh` — builds a standalone `neg-gtk` theme from the installed `adw-gtk3-dark` and wires the libadwaita sheet.

## Requirements

- `adw-gtk3` installed, providing the `adw-gtk3-dark` theme directory (on NixOS:
  `pkgs.adw-gtk3`).
- GTK 3.24+ and GTK 4 / libadwaita for the respective sheets.

## Install

```sh
git clone https://github.com/neg-serg/neg-gtk.git
cd neg-gtk
./install.sh
```

`install.sh` finds `adw-gtk3-dark` in the usual theme directories (override with
`ADW_GTK3_DIR=/path/to/adw-gtk3-dark`), writes the complete theme to
`${XDG_DATA_HOME:-~/.local/share}/themes/neg-gtk`, copies the libadwaita sheet to
`${XDG_CONFIG_HOME:-~/.config}/gtk-4.0/neg-gtk.css`, and adds its `@import` to
`gtk-4.0/gtk.css`. Then select the theme:

```sh
gsettings set org.gnome.desktop.interface gtk-theme 'neg-gtk'
```

or set `gtk-theme-name=neg-gtk` in `~/.config/gtk-3.0/settings.ini` and
`~/.config/gtk-4.0/settings.ini`. libadwaita apps ignore `gtk-theme-name`; they pick up
the palette through `~/.config/gtk-4.0/gtk.css`.

### Overlay on adw-gtk3-dark

The author's NixOS configuration keeps `gtk-theme-name=adw-gtk3-dark` and loads these
sheets as user CSS instead of building a standalone theme directory:

```sh
cp gtk-3.0/gtk.css ~/.config/gtk-3.0/gtk.css
cp gtk-4.0/gtk.css ~/.config/gtk-4.0/gtk.css
```

### Uninstall

Remove `~/.local/share/themes/neg-gtk`, `~/.config/gtk-4.0/neg-gtk.css`, and the
`@import url("neg-gtk.css");` line from `~/.config/gtk-4.0/gtk.css`.

## Credits

- Palette: [neg.nvim](https://github.com/neg-serg/neg.nvim) (`lua/neg/palette.lua`).
- Base theme: [adw-gtk3](https://github.com/lassekongo83/adw-gtk3) by lassekongo83 (LGPL-2.1).
  This repository ships only the palette and overrides; `install.sh` combines them with the
  installed base theme at install time.

## License

MIT — see [LICENSE](LICENSE).
