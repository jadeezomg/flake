# Browsers feature folder — zen is the daily driver (HM half in ./zen).
# firefox/chrome live in the work profile (homebrew casks on darwin).
{
  dotfilesLib,
  inputs,
  lib,
  ...
}@args:
dotfilesLib.mkProfile {
  path = [ "apps" ];
  hm = [ ./zen ];

  # Ardia's flake exposes packages for x86_64-linux only (upstream stable pin;
  # one channel at a time because stable and nightly share commands and desktop
  # files). Its launcher needs Vulkan, as the other Chromium builds do.
  linuxPackages =
    pkgs:
    lib.optionals pkgs.stdenv.hostPlatform.isx86_64 [
      inputs.ardia.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
} args
