# Shrimply video editor. Its flake builds for x86_64-linux only, and upstream
# supports Wayland with Nvidia or Intel GPUs (README). Install it on the apps
# hosts that match; Darwin uses the Homebrew cask instead (work/darwin).
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.dotfiles.profiles.apps;
  gpu = config.dotfiles.hardware.gpu or "";
  supported =
    pkgs.stdenv.hostPlatform.isLinux
    && pkgs.stdenv.hostPlatform.isx86_64
    && builtins.elem gpu [
      "nvidia"
      "intel"
    ];
in
{
  config = lib.mkIf cfg.enable {
    environment.systemPackages = lib.optionals supported [
      inputs.shrimply.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };
}
