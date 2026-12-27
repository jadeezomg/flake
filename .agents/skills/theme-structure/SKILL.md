---

name: theme-structure
description: Apply this flake's cross-application theme and palette structure. Use it to change colors, fonts, wallpapers, or palette variants. Also use it to add app themes, wire Stylix targets, or sync the hand-copied palette mirrors.
---

# Theme Structure

## Scope

Use this skill for palette, font, wallpaper, Stylix, and app theme changes.

## Sources of truth in `lib/`

- `lib/theme-palette.nix` is the canonical Birds-of-Paradise palette, exposed as `dotfilesLib.palette`.
- `lib/theme-palette-variants.nix` builds the palette variants from it, exposed as `dotfilesLib.paletteVariants`. `brown` is the canonical palette. `black` replaces only `bg-primary`.
- A host picks a variant with `dotfiles.profiles.theme.variant` in `hosts/<name>/profiles.nix`. The default is `brown`. The theme profile forwards it to Home Manager as `dotfiles.theme.variant` (`lib/home/theme.nix`).
- Home Manager modules read colors from `config.dotfiles.theme.palette`, not from `dotfilesLib.palette`, so they follow the variant. A system module that needs colors pushes a Home Manager module that reads them (the Typora module is the pattern).
- `lib/theme-base16.nix` maps palette keys to base16 slots. `theme/stylix.nix` applies `dotfilesLib.mkThemeBase16` to the selected palette. A new palette key does nothing for Stylix until you map it here.
- `lib/theme-fonts.nix` selects the fonts. `dotfilesLib.themeFonts { inherit pkgs; }` feeds `theme/stylix.nix` and `modules/profiles/fonts/default.nix`, so Stylix names only installed fonts.
- `lib/default.nix` exposes all of them. Do not import them by relative path.

## Hand-copied palette mirrors

These files repeat the hex values by hand. A palette change must update all of them:

- `scripts/src/flake_scripts/lib/palette.py` (Rich styles for the Python scripts).
- `data/agents/omp/themes/birds-of-paradise.json` (OMP agent theme).
- `modules/profiles/desktop/niri/config.kdl` (focus ring `active-color` = `ansi-bright-green` and `inactive-color` = `sidebar-border`; border `active-color`/`inactive-color` = `sidebar-border` and `urgent-color` = `accent-red`).
- `modules/profiles/desktop/umbriel/config.toml` (`colors.border.focused` = `ansi-bright-green`).
- `modules/profiles/desktop/umbriel/outputs-desktop.toml` and `outputs-framework.toml` (`colors.border.unfocused` = `sidebar-border`).

## Theme profile split (`modules/profiles/theme/`)

- `default.nix` pushes the HM modules through `home-manager.sharedModules`.
- `stylix.nix` is always pushed. It enables Stylix with `autoEnable = true`, the base16 scheme, the fonts, and the CLI targets. The headless host must keep working with only this file.
- If `theme.gui` is enabled, `default.nix` also pushes `gui.nix` and `qt-kde.nix`. `gui.nix` holds opacity, cursor, `stylix.image`, and GTK.
- `qt-kde.nix` generates `~/.config/kdeglobals` and a qt5ct/qt6ct color scheme from `config.dotfiles.theme.palette`. The Stylix `kde` target is inert outside Plasma, so Kirigami apps and qt6ct get no palette without this file.

## Stylix ownership rule

- All `stylix.targets.*` settings live in `theme/stylix.nix` and `theme/gui.nix`. App modules do not set targets.
- With `autoEnable`, do not hand-write colors for an app that a Stylix target covers. Commit 59afbdc removed the hand-written nushell theme for this reason.
- App modules can read `config.stylix.*` (for example, `ghostty.nix` reads the font names).
- App modules can post-process Stylix output. `devgui/ides/zed/theme.nix` is the pattern: an activation script after `linkGeneration` copies `zed/themes/stylix.json` out of the store and patches it with `jq`.
- One deliberate exception exists:
  - Starship: `essentials/shell-theme/starship.nix` sets `palette = lib.mkForce "birds-of-paradise"` and builds the palette from `config.dotfiles.theme.palette`. `shell-theme/` holds only this file and the `default.nix` that imports it.
- VSCode is unthemed: `stylix.nix` disables the `vscode` target. `devgui/ides/vscode/default.nix` seeds a starter `settings.json` only; the user installs marketplace extensions directly, so the module ships no theme and is not a palette source.

## Palette consumers that generate config

- `apps/notes/typora/theme.nix` renders CSS from `{ palette }`. The owning module writes it to `Typora/themes/birds-of-paradise.css`.
- `devenv/glow/theme.nix` renders a glamour style from `{ palette }`. `devenv/glow/default.nix` writes it to `glow/birds-of-paradise.json` and points `glow/glow.yml` at it. The yazi preview reads the same file by its path. Stylix has no glow target. If a Stylix update adds one, an `expireWhen` guard warns and turns the module off.
- `devenv/agents/tuicr/theme.nix` renders a tuicr local theme TOML and its `.tmTheme` syntax theme from `{ palette }`. `devenv/agents/tuicr.nix` writes both to `tuicr/themes/` and sets `tuicr/config.toml` to `theme = "birds-of-paradise"`. Stylix has no tuicr target.
- `essentials/fastfetch.nix` colors the logo and section keys from `config.dotfiles.theme.palette`.
- `apps/terminals/herdr-app.nix` writes the Herdr.app theme to `herdr-app/themes/birds-of-paradise.json` and live-links the Noctalia layout and the cloned `sheet-tabs-noctalia` entry files from `apps/terminals/herdr-app/`. Herdr rejects module imports whose realpath leaves the mod folder, so an activation step copies the mod's imported JS modules (`sidebar.js`) beside those links. Herdr keeps theme picks and saved clicks in `layouts/.state/`, which the flake does not own.
- `theme/qt-kde.nix` (see above).
- Homepage on mini: the private mini-nix repo renders it in `services/homepage/theme.nix`. That file reads `dotfilesLib.paletteVariants` with the host variant and the wallpapers through `dotfilesLib.themeWallpapersDir`. If you move `theme/wallpapers` or `desktop/noctalia/config/settings.toml`, update `themeWallpapersDir` and `noctaliaSettingsToml` in `lib/default.nix`.
- Keep generator code next to the app module. Keep shared data in `lib/`.

## Wallpapers and images

- `theme/gui.nix` sets `stylix.image = ./wallpapers/wallpaper.jpg`.
- Assets live in `modules/profiles/theme/wallpapers` and `modules/profiles/theme/images`. `gui.nix` live-symlinks them to `~/Pictures/Wallpapers` and `~/Pictures/Images`.
- Noctalia keeps its own absolute wallpaper paths in `desktop/noctalia/config/settings.toml`. The GUI writes this file, so it drifts. Review the diff before you commit it.

## Theme delivery through live symlinks

The helper module `lib/home/live-xdg-symlinks.nix` is exposed as `config.lib.dotfiles` (`mkLiveSymlink`, `xdgConfigDirSymlinks`). Edits to a live-symlinked file apply without a switch.

- OMP: `devenv/agents/global-config.nix` links `~/.omp/agent/themes/birds-of-paradise.json` to the `data/agents` file.
- Noctalia: `desktop/noctalia/default.nix` links `~/.local/state/noctalia/settings.toml` with `mkLiveSymlink`. This file wins over the HM-generated `config.toml`.

## Noctalia config layers

Noctalia reads built-in defaults, then `~/.config/noctalia/config.toml`, then the GUI file `settings.toml`. Only Stylix writes `programs.noctalia.settings`, so the generated `config.toml` holds the Stylix keys: theme, font, wallpaper, and opacity. `desktop/noctalia/config/settings.toml` is the full source of truth.

Do not feed `settings.toml` into `programs.noctalia.settings`. When the GUI saves a page, Noctalia removes every key that matches a lower layer. With `settings.toml` as its own lower layer, unchanged keys matched themselves, and the next rebuild removed them from `config.toml` as well. A GUI save can still remove a key that equals a Noctalia default or a Stylix value. The effective value stays the same.

## Change rules

- Use semantic palette names (`bg-primary`, `accent-yellow`, `ansi-blue`), not one-off hex values.
- If you add a color for Stylix, map it in `lib/theme-base16.nix`.
- If you change a hex value, update every mirror in the list above.
- If you add a font, change `lib/theme-fonts.nix` only. Both consumers follow it.
- Do not add a second palette source for one app.

## Checks

1. Run `just fmt` after Nix or Python edits.
2. Ask the user to build the affected Home Manager output. Do not run build or switch commands yourself.
3. Read the generated theme file and make sure that the hex values match `lib/theme-palette.nix`.
4. For live-symlinked desktop configs, run `just symlink-check` (Noctalia settings and niri). For the strict Noctalia settings check, run `uv run --project scripts symlink-check noctalia-settings`; it has no recipe.
