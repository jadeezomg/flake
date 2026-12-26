# Darwin-only leaf of devgui.agents: Zed's Delta as a Homebrew cask. Linux gets
# it from the delta-nix input (devgui/ides). Homebrew policy lives in
# modules/darwin/homebrew.nix.
{ dotfilesLib, ... }@args:
dotfilesLib.mkProfile {
  path = [ "devgui" ];
  extra.homebrew = {
    casks = [ "zed-delta" ];
  };
} args
