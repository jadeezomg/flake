# Profile data lives in lib/nono-profiles.nix; installed under ~/.config/nono/profiles.
{
  dotfilesLib,
  host,
  lib,
  pkgs,
  ...
}:
let
  inherit ((dotfilesLib.nonoProfiles { inherit pkgs host; })) profiles;

  mkProfileFile = name: data: {
    name = "nono/profiles/${name}.json";
    value = {
      text = builtins.toJSON data;
    };
  };
in
{
  xdg.configFile = lib.mapAttrs' mkProfileFile profiles;
}
