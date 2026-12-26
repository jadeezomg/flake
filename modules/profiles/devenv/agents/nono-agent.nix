# Dispatcher implementation lives in lib/nono-profiles.nix.
{
  dotfilesLib,
  host,
  pkgs,
  ...
}:
let
  nonoAgents = dotfilesLib.nonoProfiles { inherit pkgs host; };
in
{
  home.packages = [ nonoAgents.agent ];
}
