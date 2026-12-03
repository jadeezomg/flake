# Stylix master lags the NixOS branch-off: after Home Manager moved to 27.05,
# Stylix still reported 26.11, so its release check warned for every user. The
# guard turns the check off and warns for removal once Stylix reports the same
# release as Home Manager.
{
  config,
  dotfilesLib,
  lib,
  ...
}:
{
  stylix.enableReleaseChecks =
    (dotfilesLib.expiry { inherit lib; } "lib/home/stylix-release-check.nix").expireWhen
      {
        fixed = config.stylix.release == config.home.version.release;
        reason = "Stylix reports ${config.stylix.release} and matches Home Manager; delete this module.";
        fallback = true;
      }
      false;
}
