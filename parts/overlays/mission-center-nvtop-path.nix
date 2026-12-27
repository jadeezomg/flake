# Cargo 1.100 places magpie-platform-linux's build-script output under
# debug/build/magpie-platform-linux/<hash>/out, so build.rs' /../../native
# lookup expects debug/build/magpie-platform-linux/native/nvtop-src. Nixpkgs
# 2026-12-24 still copies nvtop into debug/build/native/nvtop-src, and the
# build script then tries to download nvtop and fails without network.
# Verified 2026-12-27 against nixpkgs mission-center 1.2.0.
{ expiry, lib }:
_final: prev: {
  mission-center =
    expiry.expireWhen
      {
        fixed = lib.hasInfix "debug/build/magpie-platform-linux/native/nvtop-src" (
          prev.mission-center.postPatch or ""
        );
        reason = "nixpkgs mission-center now copies nvtop into Cargo 1.100's magpie-platform-linux/native build-script directory.";
        fallback = prev.mission-center;
      }
      (
        prev.mission-center.overrideAttrs (old: {
          postPatch =
            lib.replaceStrings
              [ "$SRC_DIR/build/subprojects/magpie/src/debug/build/native/nvtop-src" ]
              [
                "$SRC_DIR/build/subprojects/magpie/src/debug/build/magpie-platform-linux/native/nvtop-src"
              ]
              old.postPatch;
        })
      );
}
