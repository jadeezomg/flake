# proton-vpn 4.22.0 is built from the proton-vpn-gtk-app project, so the
# Python metadata check looks for a distribution named proton-vpn and fails.
# The package does not need that check; nixpkgs master disables it too.
# Verified 2026-12-27 against nixpkgs proton-vpn 4.22.0.
{ expiry, ... }:
_final: prev: {
  proton-vpn =
    expiry.expireWhen
      {
        fixed = prev.proton-vpn.dontCheckPythonMetadata or false;
        reason = "nixpkgs proton-vpn now sets dontCheckPythonMetadata for the proton-vpn-gtk-app distribution.";
        fallback = prev.proton-vpn;
      }
      (
        prev.proton-vpn.overrideAttrs (_old: {
          dontCheckPythonMetadata = true;
        })
      );
}
