{
  dotfilesLib,
  lib,
  pkgs-stable,
  ...
}@args:
dotfilesLib.mkProfile {
  path = [
    "devenv"
    "languages"
    "general"
  ];
  packages =
    pkgs:
    let
      # The main nixpkgs pin (nixos-unstable) builds devenv 2.4.0 with
      # nixComponents_git (Nix 2.37/libgit2 2.0.0) against its Nix 2.35 fork;
      # upstream fixed that in 8ce2e123397c. nixos-26.11 has a cached 2.4.0
      # build. Drop this once the main pin builds the fixed devenv.
      devenv =
        (dotfilesLib.expiry { inherit lib; } "modules/profiles/devenv/languages/general.nix").recheckWhen
          {
            stale = lib.versionAtLeast pkgs.devenv.version "2.5";
            reason = "devenv reached 2.5 (pkgs-stable pin verified needed at 2.4.0); check whether the main nixpkgs pin now builds devenv (upstream 8ce2e123397c) and drop the pkgs-stable package.";
          }
          pkgs-stable.devenv;
    in
    with pkgs;
    [
      devenv # Reproducible dev shells
      tree-sitter # Parser generator
      just-lsp # Build/recipe runner LSP
    ];
} args
