# Vicinae launcher (HM) — apps profile on Linux only. Darwin uses Vorssaint.
# Linux: systemd autostart + niri Mod+Space toggle (keybinds-noctalia.kdl).
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  ext = inputs.vicinae-extensions.packages.${system};

  # Store extensions previously installed via the GUI (store.vicinae.*).
  # https://docs.vicinae.com/nixos#configuring-extensions
  # systemd is in the store but omitted from vicinae-extensions.packages (dbus build).
  extensionNames = [
    "github"
    "it-tools"
    "nix"
    "podman"
    "process-manager"
    "protondb-search"
    "niri"
  ];

  vicinaeExtensions = map (name: ext.${name}) extensionNames;

  vicinaeSettings = {
    pop_to_root_on_close = true;
    activate_on_single_click = false;
    favicon_service = "twenty";
    font.rendering = "qt";
    # Square corners and a 3 px border, like the compositor windows.
    launcher_window = {
      rounding = 0;
      client_side_decorations.border_width = 3;
      compact_mode.enabled = false;
    };
    providers = {
      clipboard.preferences = {
        eraseOnStartup = false;
        ignorePasswords = false;
        monitoring = true;
      };
      core.entrypoints = {
        "report-bug".enabled = false;
        sponsor.enabled = false;
      };
      developer.enabled = false;
      power.entrypoints = {
        hibernate.enabled = false;
        "soft-reboot".enabled = false;
        suspend.enabled = false;
      };
      theme = {
        enabled = false;
        entrypoints.set.enabled = false;
      };
    };
  };

in
{
  sops.templates."vicinae-github.json" = lib.mkIf (config.sops.secrets ? "github-token") {
    content = ''
      {
        "providers": {
          "@knoopx/github-0": {
            "preferences": {
              "personalAccessToken": "${config.sops.placeholder."github-token"}"
            }
          },
          "@knoopx/nix-0": {
            "preferences": {
              "githubToken": "${config.sops.placeholder."github-token"}"
            }
          }
        }
      }
    '';
    mode = "0600";
  };

  programs.vicinae = {
    enable = true;
    package = pkgs.vicinae;
    # Zen native-messaging host wiring lives in apps.browsers/zen.
    enableFirefoxIntegration = false;
    extensions = vicinaeExtensions;
    settingOverrides = lib.mkIf (config.sops.secrets ? "github-token") [
      config.sops.templates."vicinae-github.json".path
    ];
    systemd = {
      enable = true;
      autoStart = true;
      environment = {
        USE_LAYER_SHELL = 1;
      };
    };
    settings = vicinaeSettings;
  };

  # Drop GUI store copies so Vicinae does not list duplicates after switch.
  home.activation.removeVicinaeStoreExtensions = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    for ext in ${lib.concatStringsSep " " extensionNames}; do
      $DRY_RUN_CMD rm -rf "${config.xdg.dataHome}/vicinae/extensions/store.vicinae.''${ext}"
    done
  '';
}
