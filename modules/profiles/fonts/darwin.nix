# macOS system fonts and SF Symbols that are not in nixpkgs.
{
  config,
  lib,
  ...
}:
let
  cfg = config.dotfiles.profiles.fonts;
in
lib.mkIf (cfg.enable && cfg.full.enable) {
  homebrew.casks = [
    "font-sf-mono"
    "font-sf-pro"
    "sf-symbols" # Apple SF Symbols
  ];
}
