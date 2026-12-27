# devenv 2.4.0 pins a Nix 2.35 fork but inherits nixComponents_git, which now
# targets Nix 2.37 and overrides libgit2 to 2.0.0 (incompatible with Nix 2.35's
# fetchers). Upstream nixpkgs fixed this by basing the fork on
# nixComponents_2_35 instead. Verified 2026-12-27 against devenv 2.4.0.
{ expiry, lib }:
_final: prev: {
  devenv =
    expiry.recheckWhen
      {
        stale = lib.versionAtLeast prev.devenv.version "2.5";
        reason = "devenv reached 2.5 (build fix verified needed at 2.4.0); check whether nixpkgs now derives the Nix fork from nixComponents_2_35 and drop the nixVersions override.";
      }
      (
        prev.devenv.override {
          nixVersions = prev.nixVersions // {
            nixComponents_git = prev.nixVersions.nixComponents_2_35;
          };
        }
      );
}
