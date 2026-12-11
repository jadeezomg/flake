{ ... }:
{
  imports = [
    ./environment.nix
    ./security.nix
    ./shells.nix
    ./tack-guard.nix
  ];
  documentation.man.enable = true;
}
