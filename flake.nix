{
  description = "jadee | NixOS & Darwin Flake";

  # Nearly every input is a pin in .tack/pins.toml; `tack update` locks them in
  # .tack/pins.lock.json and `import ./.tack` resolves them. `determinate` is
  # the one exception: a FlakeHub `*` URL, which tack cannot express yet.
  # `nix flake update` moves only that input. Re-check at
  # modules/shared/tack-guard.nix.
  inputs = {
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
  };

  outputs =
    { self, ... }@args:
    let
      inputs = (import ./.tack) { overrides = args.tackOverrides or { }; } // {
        inherit (args) determinate self;
      };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        ./parts/hosts.nix
        ./parts/shells.nix
        ./parts/packages.nix
        ./parts/checks.nix
      ];

      systems = import inputs.systems;
    };
}
