{
  config,
  lib,
  ...
}:
let
  cfg = config.dotfiles.profiles.desktop;
  useGdm = cfg.loginManager == "gdm";

  # The HM half is ./home.nix (the shell's session unit). ../default.nix
  # pushes it for every desktop host, not only for GDM.
in
{
  config = lib.mkIf (cfg.enable && useGdm) {
    services.displayManager.gdm.enable = true;
  };
}
