{
  config,
  lib,
  pkgs,
  ...
}:
let
  loginManager = config.dotfiles.profiles.desktop.loginManager;
  useGdm = loginManager == "gdm";
in
{
  environment.systemPackages = with pkgs; [ fprintd ];

  services.fprintd.enable = true;

  # Greeter PAM stacks are gated on the login manager so the toggle in
  # profiles.nix can be flipped either way without touching this file. Defining
  # a stack for a greeter that is not running would otherwise emit a stray
  # /etc/pam.d entry.
  security.pam.services = lib.mkMerge [
    {
      login.fprintAuth = lib.mkForce true;
      sudo.fprintAuth = true;
    }

    (lib.mkIf useGdm {
      gdm-password.fprintAuth = lib.mkForce true;
      gdm-fingerprint.fprintAuth = lib.mkForce true;
    })
  ];
}
