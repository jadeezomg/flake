# Home Manager master lags the NixOS branch-off: after nixpkgs unstable moved
# to 27.05, release.json still said 26.11, so `home.enableNixpkgsReleaseCheck`
# warned for every user. The guard re-enables the check and warns for removal
# once Home Manager reports the matching release.
{
  config,
  dotfilesLib,
  lib,
  ...
}:
{
  home.enableNixpkgsReleaseCheck =
    (dotfilesLib.expiry { inherit lib; } "lib/home/nixpkgs-release-check.nix").expireWhen
      {
        fixed = lib.versionAtLeast config.home.version.release "27.05";
        reason = "Home Manager reports 27.05 and matches nixpkgs; re-enable home.enableNixpkgsReleaseCheck and delete this module.";
        fallback = true;
      }
      false;
}
