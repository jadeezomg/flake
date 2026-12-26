# Herdr.app (herdr-desktop) theme, built from the host palette variant.
# Herdr reads every file in ~/.config/herdr-app/themes/ and derives the panel
# colors that `colors` does not set. You pick the theme once in the theme
# menu. Herdr saves that choice in the layout file, which it writes itself, so
# this module does not own the layout.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  p = config.dotfiles.theme.palette;
in
{
  # Herdr checks which agents are installed by running a POSIX script (`2>&1`)
  # with $SHELL. The user's shell is nushell (modules/nixos/user.nix), which
  # rejects that syntax, so the + menu reports every agent as not installed.
  # Give the app bash; herdr-core still starts terminals with the OS login shell.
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

    # Herdr's built-in program table has no omp entry, so its + menu never
    # offers omp even though herdr-core detects the process. Add it through the
    # table's own extension file.
    configFile = {
      "herdr-app/programs.json".text = builtins.toJSON {
        programs = {
          omp = {
            name = "omp";
            icon = "icons/agent.svg";
            run = [ "omp" ];
            tint = true;
            tile = "#1c1d21";
            color = "#ffffff";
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
}
