{
  config,
  dotfilesLib,
  lib,
  options,
  pkgs,
  host,
  user,
  ...
}:
let
  homeDir = host.homeDirectory or "/Users/${user}";

  xdgVars = {
    XDG_CONFIG_HOME = "${homeDir}/.config";
    XDG_CACHE_HOME = "${homeDir}/.cache";
    XDG_DATA_HOME = "${homeDir}/.local/share";
    XDG_STATE_HOME = "${homeDir}/.local/state";
    XDG_BIN_HOME = "${homeDir}/.local/bin";
  };

  # Covers every `launchd.user.envVariables` entry, not just the XDG ones, so
  # other modules can add a GUI-visible variable by declaring it there alone
  # (e.g. CODIFF_CODEX_PATH in modules/profiles/work/darwin).
  setenvCommands = lib.concatStringsSep " && " (
    lib.mapAttrsToList (
      k: v: "launchctl setenv ${k} ${lib.escapeShellArg v}"
    ) config.launchd.user.envVariables
  );
in
{
  imports = [ ./nix.nix ];

  # Determinate owns /etc/nix/nix.conf. `determinateNix` (./nix.nix) also forces
  # this off; kept explicit so the intent survives if that module moves.
  nix.enable = false;
  system.primaryUser = user;

  # nix-darwin wants an integer (1..7), unlike NixOS's "26.05" string. 7 is the
  # current max, which is also what an unset option defaulted to. This is a
  # separate fact from host.stateVersion, which stays the Home Manager string.
  system.stateVersion = 7;

  users.users.${user} = {
    name = user;
    home = homeDir;
    shell = pkgs.nushell;
  };

  # home/darwin/default.nix sets xdg.enable = true so home-manager places
  # configs under ~/.config. macOS/launchd doesn't export XDG_* by default,
  # so shells launched outside a zsh chain (nushell as login shell, bash
  # spawned from a terminal app) miss their config dir entirely — nu falls
  # back to ~/Library/Application Support/nushell and runs with stock defaults.
  #
  # `launchd.user.envVariables` only fires `launchctl setenv` from the
  # activation script (lost on reboot). A LaunchAgent with RunAtLoad re-runs
  # the setenv at every user login so the vars survive reboot.
  launchd.user.envVariables = xdgVars;

  launchd.user.agents.xdg-env = {
    serviceConfig = {
      Label = "org.nix-community.xdg-env";
      ProgramArguments = [
        "/bin/sh"
        "-c"
        setenvCommands
      ];
      RunAtLoad = true;
    };
  };

  security.pam.services.sudo_local.touchIdAuth = true;
  security.sudo.extraConfig = ''
    Defaults env_keep += "SSH_AUTH_SOCK"
    Defaults env_keep += "TERMINFO TERMINFO_DIRS"
    Defaults env_keep += "LANG LANGUAGE LC_*"
    Defaults timestamp_timeout=15
  '';

  services.tailscale.enable = true;

  # tailscaled >= 1.104 writes /etc/resolver/ts.net through os.Root. os.Root
  # refuses nix-darwin's symlink ("path escapes from parent"), and tailscaled
  # then reports the whole DNS setup as failed. tailscaled owns the file instead.
  # https://github.com/nix-darwin/nix-darwin/issues/1915
  environment.etc."resolver/ts.net".enable =
    (dotfilesLib.expiry { inherit lib; } "modules/darwin/default.nix").expireWhen
      {
        fixed =
          !lib.hasInfix "resolver/ts.net" (
            builtins.readFile (lib.head options.services.tailscale.enable.declarations)
          );
        reason = "nix-darwin's tailscale module no longer writes /etc/resolver/ts.net (nix-darwin#1915).";
        fallback = true;
      }
      false;
}
