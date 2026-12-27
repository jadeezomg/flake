# nix-du 1.2.4's integration tests fail with rustc 1.100 because cli_test_dir
# can no longer find the test binary. Upstream 1.2.5 fixes the tests and 1.2.6
# fixes the missed version bump. Mirror nixpkgs master's 1.2.6 package.
# Verified 2026-12-27 against nixpkgs nix-du 1.2.4.
{ expiry, lib }:
_final: prev:
let
  version = "1.2.6";
  src = prev.fetchFromGitHub {
    owner = "symphorien";
    repo = "nix-du";
    tag = "v${version}";
    hash = "sha256-OnWZLx7PXi9R75w/Y1uFptuqedHUI3N2vMTosDWvRo4=";
  };
in
{
  nix-du =
    expiry.expireWhen
      {
        fixed = lib.versionAtLeast prev.nix-du.version "1.2.6";
        reason = "nixpkgs nix-du is now >= 1.2.6, which fixes the integration tests for rustc 1.100.";
        fallback = prev.nix-du;
      }
      (
        prev.nix-du.overrideAttrs (old: {
          inherit version src;
          cargoHash = "sha256-XEyUn8/zomFTn6uGYPLmra1rro7N4U9WgeLh1iIpWnA=";
          cargoDeps = prev.rustPlatform.fetchCargoVendor {
            inherit (old) pname;
            inherit version src;
            hash = "sha256-XEyUn8/zomFTn6uGYPLmra1rro7N4U9WgeLh1iIpWnA=";
          };
        })
      );
}
