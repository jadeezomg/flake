# television 0.15.9's build.rs writes the man page to target/assets/tv.1
# (Cargo's host build-script output layout), while nixpkgs' postInstall expects
# target/<cargoShortTarget>/assets/tv.1. Use the checked-in man/tv.1 instead.
# Verified 2026-12-27 against nixpkgs television 0.15.9.
{ expiry, lib }:
_final: prev: {
  television =
    expiry.expireWhen
      {
        fixed = !(lib.hasInfix "assets/tv.1" (prev.television.postInstall or ""));
        reason = "nixpkgs television no longer installs the missing target/<target>/assets/tv.1 path.";
        fallback = prev.television;
      }
      (
        prev.television.overrideAttrs (old: {
          postInstall =
            lib.replaceStrings
              [ "target/${prev.stdenv.hostPlatform.rust.cargoShortTarget}/assets/tv.1" ]
              [ "man/tv.1" ]
              old.postInstall;
        })
      );
}
