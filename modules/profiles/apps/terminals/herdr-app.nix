# Herdr.app (herdr-desktop) theme, built from the host palette variant, plus
# the Noctalia layout and its cloned sheet-tabs mod. Herdr reads every file in
# themes/ and derives the panel colors that `colors` does not set. Theme picks
# and saved clicks live in layouts/.state/, which Herdr writes itself.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  p = config.dotfiles.theme.palette;
  inherit (config.lib.dotfiles) mkLiveSymlink;
  herdrDir = "${config.dotfiles.flakeRoot}/modules/profiles/apps/terminals/herdr-app";
in
{
  # Herdr checks which agents are installed by running a POSIX script (`2>&1`)
  # with $SHELL. The user's shell is nushell (modules/nixos/user.nix), which
  # rejects that syntax, so the + menu reports every agent as not installed.
  # Give the app bash; herdr-core's terminal shell is pinned below.
  # Verified 2026-12-03 with herdr-app 0.1.15: knownAgents() failed under nu and
  # found claude/codex/pi under bash.
  xdg = {
    desktopEntries.herdr-app = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      name = "Herdr";
      comment = "Terminals and coding agents that keep running";
      exec = "${pkgs.coreutils}/bin/env SHELL=${pkgs.bash}/bin/bash ${pkgs.herdr-desktop}/bin/herdr-app";
      icon = "herdr-app";
      categories = [ "Development" ];
      terminal = false;
      settings.StartupWMClass = "herdr-app";
    };

    configFile = {
      # The desktop entry sets SHELL=bash only for Herdr.app's agent detection
      # above. Pin herdr-core's shell to nushell by name so new terminals and keep
      # recovery use whatever nu is on PATH (the current system version).
      "herdr-core/config.toml".text = ''
        shell = [ "nu" ]

        # Scrollback per live terminal in MB. 10 matches the removed Herdr TUI.
        history_mb = 10
      '';

      "herdr-app/layouts/noctalia.json" = mkLiveSymlink "${herdrDir}/layouts/noctalia.json";

      # Herdr's mod loader rejects an imported JS module whose realpath is
      # outside the mod folder, so sidebar.js cannot be a symlink: "./sidebar.js"
      # would resolve into the checkout. The entry files stay live symlinks;
      # the activation below copies the imported modules beside them, and
      # Herdr writes its generated jsconfig.json and gpui-kit.d.ts into that
      # real folder instead of the repo.
      "herdr-app/mods/sheet-tabs-noctalia/main.js" =
        mkLiveSymlink "${herdrDir}/mods/sheet-tabs-noctalia/main.js";
      "herdr-app/mods/sheet-tabs-noctalia/mod.json" =
        mkLiveSymlink "${herdrDir}/mods/sheet-tabs-noctalia/mod.json";
      "herdr-app/mods/sheet-tabs-noctalia/preview.svg" =
        mkLiveSymlink "${herdrDir}/mods/sheet-tabs-noctalia/preview.svg";

      # Herdr's built-in program table now includes omp with its icon, tile,
      # colors and match entry. Keep only the local short display name.
      "herdr-app/programs.json".text = builtins.toJSON {
        programs = {
          omp = {
            name = "omp";
            run = [ "omp" ];
          };
          # Herdr's built-in Cursor entry runs `agent`, which collides with the
          # nono dispatcher (`agent` in lib/nono-profiles.nix). Point Cursor at
          # its real CLI name so the dispatcher does not look like Cursor.
          cursor.run = [ "cursor-agent" ];
        };
      };

      "herdr-app/themes/birds-of-paradise.json".text = builtins.toJSON {
        background = p.bg-primary;
        foreground = p.text-primary;
        selection = p.bg-tertiary;
        cursor = p.text-primary;
        ansi = [
          p.ansi-black
          p.ansi-red
          p.ansi-green
          p.ansi-yellow
          p.ansi-blue
          p.ansi-magenta
          p.ansi-cyan
          p.ansi-white
          p.ansi-bright-black
          p.ansi-bright-red
          p.ansi-bright-green
          p.ansi-bright-yellow
          p.ansi-bright-blue
          p.ansi-bright-magenta
          p.ansi-bright-cyan
          p.ansi-bright-white
        ];
        # Same roles as the OMP theme (data/agents/omp/themes/birds-of-paradise.json).
        colors = {
          chrome = p.bg-secondary;
          border = p.sidebar-border;
          accent = p.accent-blue;
          working = p.ansi-yellow;
          blocked = p.ansi-red;
          done = p.ansi-green;
          idle = p.ansi-bright-black;
        };
      };
    };
  };

  # Herdr owns settings.json (zoom, fonts, saved layout choices), so merge
  # only policy keys instead of linking the file. Turn off telemetry, and
  # updates because Nix owns both herdr-app and herdr-core.
  home.activation.herdrAppSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    export PATH=${
      lib.makeBinPath [
        pkgs.jq
        pkgs.coreutils
      ]
    }:$PATH
    settings=${lib.escapeShellArg "${config.xdg.configHome}/herdr-app/settings.json"}
    mkdir -p "$(dirname "$settings")"
    if [ ! -e "$settings" ]; then
      printf '%s\n' '{}' >"$settings"
    fi
    if jq -e . "$settings" >/dev/null 2>&1; then
      tmp=$(mktemp)
      jq '.telemetry = false | .updates = "off"' "$settings" >"$tmp" && mv "$tmp" "$settings"
    else
      echo "herdr-app: $settings is not valid JSON; skipping policy defaults" >&2
    fi
  '';

  # Herdr rejects module imports that resolve outside the mod folder, so the
  # imported JS modules must be real files there. The entry files are live
  # symlinks from xdg.configFile; copy every other JS module afterwards.
  home.activation.herdrAppMod = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    export PATH=${lib.makeBinPath [ pkgs.coreutils ]}:$PATH
    modDir=${lib.escapeShellArg "${config.xdg.configHome}/herdr-app/mods/sheet-tabs-noctalia"}
    srcDir=${lib.escapeShellArg "${herdrDir}/mods/sheet-tabs-noctalia"}
    $DRY_RUN_CMD mkdir -p "$modDir"
    for file in "$srcDir"/*.js; do
      name=$(basename "$file")
      if [ "$name" = "main.js" ]; then
        continue
      fi
      $DRY_RUN_CMD rm -f "$modDir/$name"
      $DRY_RUN_CMD cp "$file" "$modDir/$name"
    done
  '';
}
