# macOS apps installed through Homebrew, with their Home Manager defaults.
{
  config,
  lib,
  ...
}:
let
  cfg = config.dotfiles.profiles.apps;
in
{
  home-manager.sharedModules = lib.mkIf cfg.enable [
    ./darwin/brew-casks
  ];

  homebrew = lib.mkIf cfg.enable {
    casks = [
      "vorssaint" # Menu bar toolkit: mouse, clipboard, screenshots and more (darwin/brew-casks/vorssaint.nix)
    ];
  };
}
