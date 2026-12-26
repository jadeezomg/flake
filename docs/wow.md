# World of Warcraft

Setup and operations notes for World of Warcraft: Forever on the `desktop` and `framework` hosts. The flake answers the "what is configured" questions: `modules/profiles/gaming.nix`, `modules/profiles/desktop/**`, `hosts/desktop/host.nix`, `hosts/framework/host.nix`, and `data/wow-addons.nix`. This file records the runtime state and the game-side steps that Nix does not express.

## Launcher and client

World of Warcraft: Forever (`wowf`) runs through Lightforge on both hosts. Lightforge is a native launcher that also runs the rest of Battle.net, installs and verifies the client (TACT/CASC), and finds an existing Proton prefix. The `lightforge` input is pinned in `.tack/pins.toml`, its overlay is gated to x86_64-linux in `parts/overlays/default.nix`, and the gaming profile installs it in `modules/profiles/gaming.nix`.

The client directory depends on the host:

- `desktop`: `~/.local/share/Steam/steamapps/compatdata/3026738831/pfx/drive_c/Program Files (x86)/World of Warcraft/_forever_`.
- `framework`: `~/Games/Blizzard/games/World of Warcraft/_forever_`, in Lightforge's default library.

`host.wowForeverDir` holds this path in `hosts/desktop/host.nix` and `hosts/framework/host.nix`. The gaming profile exports it as `WOW_DIR`. Lightforge runs the client under GE-Proton with `STEAM_COMPAT_DATA_PATH=~/Games/Blizzard/prefix` and `WINEPREFIX=~/Games/Blizzard/prefix/pfx`.

On `framework`, run `lightforge setup` and install World of Warcraft: Forever through Lightforge. If the client moves to another library, update `host.wowForeverDir` in `hosts/framework/host.nix`.

GE-Proton builds live in `~/.local/share/Steam/compatibilitytools.d/` and come from `protonup-rs`. The gaming profile also installs Steam, `steamcmd`, `mangohud`, `mangojuice`, `heroic`, `gamescope-wsi`, `wineWow64Packages.staging`, `protontricks`, and `winetricks`.

Lightforge sets `PROTON_ENABLE_NVAPI=1`, `PROTON_ENABLE_WAYLAND=1`, and `MANGOHUD=1` for the client. DXVK and VKD3D shader caches go to `~/.cache/lightforge/dxvk/wowf`. The launcher log is `~/.local/share/lightforge/logs/lightforge-gui.log`. Client logs are in `<client>/Logs/`.

## Idle and sleep

`wow-idle-inhibit` stops Noctalia from locking the screen, turning off the monitors, or suspending the machine while the game client runs. It is a user service in `modules/profiles/desktop/noctalia/wow-idle-inhibit.nix`. While a `Wow.exe` process exists, it holds `systemd-inhibit --what=idle:sleep --mode=block`: logind blocks idle actions and sleep, and Noctalia counts logind's `idle` block as an idle inhibitor, which pauses its idle behaviors. When the last client exits, the inhibitor is released and the normal timeouts resume. The launcher alone (`lightforge-gui`) does not hold it.

Check it with `systemctl --user status wow-idle-inhibit.service`, or look for the `World of Warcraft` entry in `systemd-inhibit --list`.

## Display, HDR, and windows

### Desktop

The main output is the Dell AW3926QW on DP-1 (`5120x2160@165`, `hdr = "on"`, `bit_depth = 10`). The portrait Dell S2722QC on HDMI-A-1 stays SDR. Both are configured in `modules/profiles/desktop/umbriel/outputs-desktop.toml`.

The `[environment]` block in that file exports `PROTON_ENABLE_WAYLAND=1`, `PROTON_ENABLE_HDR=1`, and `DXVK_HDR=1` to the systemd user manager. Lightforge inherits them. Restart Umbriel and the launcher after you change these values.

`umbriel color` shows the live state. Output DP-1 uses PQ and BT.2020 at 10 bits, with SDR white at 203 cd/m² and an EDID peak of 1317 cd/m² (MaxCLL 1317, MaxFALL 315). The WoW surface shows as `World of Warcraft (wow.exe) PQ, BT.2020` while native HDR is active.

Games are placed by the `xdg_tag = "^proton-game$"` and `content_type = "game"` rules in `outputs-desktop.toml`. Both rules select the AW3926QW and set `vrr = "always"`. Lightforge's client reports the app id `wow.exe`, the title `World of Warcraft`, and `xdg_tag = proton-game`, so the generic rule places it. A separate rule for app id `steam_app_3026738831` and title `World of Warcraft` remains for the Steam/Xwayland entry. That rule uses `default_maximize_to_edges = true`.

### Framework

The framework host has one output, `eDP-1` (`2880x1920@120`, scale 1.4), in `modules/profiles/desktop/umbriel/outputs-framework.toml`, with the matching rule in `modules/profiles/desktop/niri/outputs-framework.kdl`. The WoW window rule matches app id `wow.exe` and title `World of Warcraft`. It opens the window on `eDP-1`, sets maximize-to-edges, and enables VRR. Lightforge sets `PROTON_ENABLE_WAYLAND=1` itself, so the client reports the exe name. The framework host does not set the desktop HDR environment variables.

### Native HDR in the client (desktop)

The Forever client has its own HDR output, and `HDROutput` enables it. On Windows the client reads the HDR calibration from the operating system. On Linux, Wine provides no such calibration. The client logs the monitor as `Unknown` in `Logs/gx.log` and falls back to a low paper white (the forum reports about 80 nits), so the image looks dim. `HDRFactor` only changes how far highlights can push above SDR. It cannot raise that base level.

The client cvars, from the strings in `Wow.exe`:

| cvar                   | effect                                                                                                                                                                                                    |
| ---------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `HDROutput`            | Enables HDR output when the monitor and render settings support it.                                                                                                                                       |
| `useHDRBrightness`     | Makes the client use `HDRBrightness` instead of the detected brightness level.                                                                                                                            |
| `HDRBrightness`        | Brightness level for HDR rendering, as paper white in nits (cd/m²). It applies only when `useHDRBrightness` is 1.                                                                                         |
| `useHDRPeakBrightness` | Makes the client use `HDRPeakBrightness` instead of the detected peak brightness.                                                                                                                         |
| `HDRPeakBrightness`    | Peak brightness of the monitor in nits (cd/m²). It applies only when `useHDRPeakBrightness` is 1. `HDRFactor` clamps to it.                                                                               |
| `HDRFactor`            | Factor for how far above SDR lighting HDR can push. The client clamps it to the peak brightness. The default is 2, and forum posts report values up to 8. It has no effect while `useHDRBrightness` is 1. |

Enter these commands in game:

```text
/console HDROutput 1
/console useHDRBrightness 1
/console HDRBrightness 203
/console useHDRPeakBrightness 1
/console HDRPeakBrightness 1317
```

`HDRBrightness 203` matches Umbriel's SDR white on DP-1, so the game matches the brightness of the SDR desktop. Use 250 to 400 when the game still looks dim. `HDRPeakBrightness 1317` matches the peak that the panel reports in its EDID. While `useHDRBrightness` is 1, the client ignores `HDRFactor`. To tune the highlight push with `HDRFactor` instead, set `useHDRBrightness 0` and tune `HDRFactor` (the default is 2).

The client writes archived cvars to `<client>/WTF/Config.wtf` when it saves. `HDROutput`, `useHDRBrightness`, `useHDRPeakBrightness`, `HDRPeakBrightness`, and `HDRFactor` persist. The client dropped `HDRBrightness` when it rewrote `Config.wtf` on 2026-12-20, so the paper-white override does not survive a restart. Run `/console HDRBrightness 203` after each launch, or use an add-on that sets it. The client reads a `SET HDRBrightness` line from `Config.wtf` at launch, so a session uses the value that was in the file when it started. Use `/dump GetCVar("HDROutput"), GetCVar("useHDRBrightness"), GetCVar("HDRBrightness"), GetCVar("useHDRPeakBrightness"), GetCVar("HDRPeakBrightness"), GetCVar("HDRFactor")` in game to see the current values.

HDR changes apply live. If the image does not change, run `/console HDROutput 0` and then `/console HDROutput 1`, or restart the client.

As a fallback, `/console HDROutput 0` turns off the native HDR output. Umbriel then maps SDR to HDR at 203 cd/m². This matches the desktop and loses the native highlight range.

## Add-ons

The gaming profile installs `instawow` to manage the add-ons. Its runtime profile in `~/.config/instawow/profiles/__default__/config.json` selects the client directory and the `forever_classic` flavour:

```json
{
	"addon_dir": ".../World of Warcraft/_forever_/Interface/AddOns",
	"flavour_override": "forever_classic"
}
```

The manifest `data/wow-addons.nix` is the source of truth. It is a Nix list of instawow definitions:

- `curse:<numeric id>`, `github:<owner>/<repo>`, and `wago:<slug>` name managed add-ons.
- `#version_eq=<version>` pins an exact release. Unpinned entries follow the latest release.
- `local:<folder>` names a manual add-on. instawow does not manage it, and prune keeps its folder.

The Spoken add-ons are pinned to the releases before the 2026-11-30 AI voice replacement. The manual entries are `ForeverCombatTextFonts`, `SharedMedia_Iosevka`, and `auxForever_AppData`.

Use `just wow-addons` (`scripts/shell/wow-addons.bash`):

| command                         | result                                                                                                                                 |
| ------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------- |
| `just wow-addons check`         | Shows what applying the manifest would change. It is read-only.                                                                        |
| `just wow-addons apply`         | Installs missing add-ons, pins or unpins entries, and updates versions to match the manifest.                                          |
| `just wow-addons prune`         | Removes installed add-ons that are not in the manifest, after a confirmation. It keeps `local:` folders.                               |
| `just wow-addons add <url> ...` | Converts add-on page URLs to definitions, installs them, and appends them to the manifest. With no arguments it reads URLs from stdin. |

`add` accepts CurseForge add-on pages, GitHub repository and release-tag URLs, and WAGO add-on pages. Run `just fmt` after you edit the manifest by hand.

## UI settings backup

The client can wipe the `.lua` files under `WTF/` on restart. `just wow-ui save|wipe|restore` (`scripts/shell/wow-ui.bash`) works around this. It handles only `.lua` files and stores backups in `~/.local/share/wow-ui/<client dir name>/`. The gaming profile exports `WOW_DIR` from `host.wowForeverDir`. Set `WOW_DIR` to override the client directory; the script's own default is the desktop Steam path.

1. In game, run `/reload` or log out. Then run `just wow-ui save`.
2. Before you play, run `just wow-ui wipe`. This moves every `.lua` file under `WTF/` to the trash.
3. Start the client, enter the world, and return to the character select screen. The client writes fresh `.lua` files.
4. Run `just wow-ui restore`. The script overwrites the fresh files with the backup. Log in.

## SavedVariables sync

`just wow-config push` (`scripts/shell/wow-config.bash`) snapshots this host's WoW SavedVariables to Proton Drive at `/Games/WoW/wow-config-<host>/saved-variables.tar.zst`. On `desktop` that is `/Games/WoW/wow-config-desktop`. The archive contains the `.lua` files under `WTF/` (all under `SavedVariables/`) with their relative tree; `.bak` history, `Config.wtf`, and layout caches stay local. Stale remote files are removed. The client writes SavedVariables on `/reload` or logout; run `push` after saving on desktop so the snapshot has the latest settings.

`just wow-config pull` downloads `/Games/WoW/wow-config-desktop/saved-variables.tar.zst` and copies its `.lua` files into the local WTF; pass another host name to pull that host's snapshot. On `framework`, sign the Proton CLI in once with `proton account login`. Pulling asks before overwriting local `.lua` files. Use it as a starting point: adjust the interface and add-on profiles for the framework display, then keep those changes local or `push` them to `/Games/WoW/wow-config-framework`. A pull never uploads.

The local staging copy is in `$XDG_DATA_HOME/wow-config/wow-config-<host>`. `WOW_DIR` and `WOW_CONFIG_PROTON_ROOT` override the client directory and Proton Drive root.

## Multibox mode

The `desktop` host has an Umbriel multibox mode for two WoW clients. Niri has no equivalent. The `framework` host does not bind it.

`Super+M` toggles the mode:

- In the normal config, `Super+M` runs `~/.config/umbriel/wow-multibox start`. This overrides the Noctalia system panel bind from `shell.toml` on the desktop host (`outputs-desktop.toml`).
- In `multibox.toml`, `Super+M` runs `~/.config/umbriel/wow-multibox stop`.

The mode needs two WoW windows with app id `wow.exe` and title `World of Warcraft`. Start the second client with Lightforge first. The script sorts the windows by PID: the lower PID goes on the left and the higher PID goes on the right.

`wow-multibox start` does these steps:

1. Finds the enabled AW3926QW output and its active workspace.
2. Moves both WoW windows to that workspace if needed, leaves fullscreen, and unmaximizes them.
3. Tiles them with primary extents `0.65` and `0.35` in the scrolling layout. If the workspace uses the stacking layout, it uses the left and right halves instead.
4. Restores focus to the WoW window that was active before start and records its ID in `$XDG_RUNTIME_DIR/wow-multibox-$UID.active`.
5. Switches Umbriel to `~/.config/umbriel/multibox.toml` with `umbriel config-replace`.

`multibox.toml` includes `config.toml`, so all normal options and keybinds remain. It overrides only:

- `layout.gap = 0` and all layout struts to `0`.
- `appearance.border_width = 0`, `outer_border_width = 0`, and shadows are disabled.
- `Super+M` to stop the mode.
- These chords send a key to the other, currently unfocused WoW client:

| Chords                        | Key sent                     |
| ----------------------------- | ---------------------------- |
| `Super+1` to `Super+6`        | `1` to `6`                   |
| `Super+Q`, `W`, `E`, `R`, `T` | `q`, `w`, `e`, `r`, `t`      |
| `Super+A`, `S`, `D`, `F`, `G` | `a`, `s`, `d`, `f`, `g`      |
| `Super+Z`, `X`, `C`, `V`      | `z`, `x`, `c`, `v`           |
| `Super+grave`                 | The physical key left of `1` |
| `Super+F1` to `Super+F4`      | `F1` to `F4`                 |

The active client still receives normal unmodified key presses. All other binds are inherited, including `Super+7` to `Super+9` for workspaces. While multibox mode is active, the overridden chords replace their normal desktop actions: `Mod+Q` close, `Mod+T` kitty, `Mod+V` clipboard, `Mod+E`/`Mod+R` extent cycling, `Mod+W` tabbed column, `Mod+Z` Zen, `Mod+X` overview, `Mod+A` extent, `Mod+S` consume, `Mod+F` floating, and `Mod+C` center.

`Super+M` stops the mode and switches back to `config.toml`. Stop does not restore fullscreen or move the windows; they stay tiled at 65/35 and keep the normal borders, gaps, and struts again. Press `Super+M` again to re-enter the mode.

Wayland has no per-window key injection. `wow-multibox key <key>` maps the key name to a Linux evdev keycode, briefly focuses the other WoW window, calls `wow-send-key`, waits 20 ms, and restores focus. If neither WoW window is focused, it uses the main workspace's remembered focus, then the saved active window, then the lower-PID window.

`wow-send-key` (`modules/profiles/desktop/wow-send-key.c`, built in `modules/profiles/desktop/default.nix`) sends one physical evdev key press and release through the Wayland virtual-keyboard protocol. Do not replace it with `wtype -k`: `wtype -k` relies on its custom virtual-keyboard keymap, but Wine reads the raw evdev keycode (`1`, Escape), so WoW sees Escape for every key. The Nix build uses `wayland-scanner` and the `virtual-keyboard-unstable-v1.xml` protocol file from `pkgs.wtype.src`, and links against `wayland` and `libxkbcommon` with an RPATH. Changes to the C source or package need `flake switch`.

The files `multibox.toml` and `wow-multibox` in `modules/profiles/desktop/umbriel/` are symlinked into `~/.config/umbriel/` by `umbriel-hm.nix`. New files need `flake switch` to create those links. `wow-send-key` is in the desktop system packages. `WOW_MULTIBOX_CONFIG_DIR` overrides `~/.config/umbriel` for testing.

`umbriel config validate` checks the live config, and `umbriel config validate -c ~/.config/umbriel/multibox.toml` checks the multibox layer. If the config is left in multibox mode, run `umbriel config-replace ~/.config/umbriel/config.toml` to return to the normal config.

## auxForever price data

The auxForever add-on reads auction house prices from its companion app, which exists only for Windows. `aux-forever-prices` replaces it.

The feature is in `modules/profiles/desktop/aux-forever-prices.nix` and is imported by `modules/profiles/desktop/default.nix` as a Home Manager shared module. It runs only on a host that sets `host.wowForeverDir` (`hosts/desktop/host.nix` and `hosts/framework/host.nix`). The module installs:

- The `aux-forever-prices` command. It sets `WOW_DIR` to `host.wowForeverDir` and runs `modules/profiles/desktop/aux-forever-prices.py`.
- The user timer `aux-forever-prices.timer`, which runs hourly with up to 5 minutes of delay.
- The oneshot service `aux-forever-prices.service`. `ExecCondition` checks for a running `lightforge-gui` or `Wow.exe` process, so the timer does nothing while the launcher and the game are closed.

The script fetches `https://raw.githubusercontent.com/TylerHampton/aux-forever-companion/data/eu/pvp-horde.json` for region `eu` and market `pvp-horde`. It validates the response and writes `<client>/Interface/AddOns/auxForever_AppData/auxForever_AppData.toc` and `prices.lua` with atomic renames. The add-on folder is manual (`local:auxForever_AppData` in the manifest), so `just wow-addons prune` keeps it.

The timer starts after you switch the host configuration. Run `systemctl --user list-timers aux-forever-prices.timer` to see the next run.
