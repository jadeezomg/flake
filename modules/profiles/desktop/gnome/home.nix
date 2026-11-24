{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  shell = osConfig.dotfiles.profiles.desktop.shell or "dms";
  # dms-greeter brings its own DMS units; every other login manager needs these.
  useSessionUnits =
    (osConfig.dotfiles.profiles.desktop.loginManager or "dms-greeter") != "dms-greeter";
  dmsPackage = osConfig.programs.dank-material-shell.package or pkgs.dms-shell;
in
{
  config = lib.mkIf useSessionUnits (
    lib.mkMerge [
      (lib.mkIf (shell == "dms") {
        systemd.user.services.dms = {
          Unit = {
            Description = "DankMaterialShell";
            After = [ "graphical-session.target" ];
            PartOf = [ "graphical-session.target" ];
          };
          Service = {
            ExecStart = "${dmsPackage}/bin/dms run --session";
            Restart = "on-failure";
          };
          Install = {
            WantedBy = [ "graphical-session.target" ];
          };
        };
      })
      (lib.mkIf (shell == "noctalia") {
        systemd.user.services.noctalia = {
          Unit = {
            Description = "Noctalia";
            Documentation = [ "https://docs.noctalia.dev/v5/" ];
            After = [ "graphical-session.target" ];
            PartOf = [ "graphical-session.target" ];
          };
          Service = {
            # HM's wrapper, not the system package: `extraPackages` in
            # ../noctalia/default.nix wraps it with the plugin binaries on
            # PATH. No `Environment=PATH=…` here — systemd does not expand
            # variables in Environment=, so a `…:$PATH` entry appends the
            # literal string and destroys the inherited PATH (the session
            # buttons then report "no supported command found").
            ExecStart = "${config.home.profileDirectory}/bin/noctalia";
            Restart = "on-failure";
          };
          Install = {
            WantedBy = [ "graphical-session.target" ];
          };
        };
      })
    ]
  );
}
