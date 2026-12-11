# slidev-cli 53.2.1 fails one test on darwin in the nix sandbox:
#   FAIL test/snippet-hmr.test.ts > snippet import HMR (#2241)
#     > updates the importing slide on every snippet edit
# The test edits two snippet files in turn and expects one HMR update each.
# On darwin, a late file watcher event for the first file arrives after the
# test clears its list, so it gets [1, 2] and not [2].
# Hydra fails the same derivation on aarch64-darwin (build 355817833), but
# passes it on x86_64-linux. The docs profile pulls slidev-cli into caya.
#
# Verified 2026-12-04 against slidev-cli 53.2.1 on aarch64-darwin.
{
  expiry,
  lib,
  system,
}:
let
  isDarwin = builtins.match ".*-darwin" system != null;
in
_final: prev:
if !isDarwin then
  { }
else
  {
    slidev-cli =
      expiry.recheckWhen
        {
          stale = lib.versionAtLeast prev.slidev-cli.version "53.3";
          reason = "slidev-cli reached 53.3 (test skip verified needed at 53.2.1); check whether hydra.nixos.org builds slidev-cli.aarch64-darwin without it, and drop this overlay if so.";
        }
        (
          prev.slidev-cli.overrideAttrs (old: {
            postPatch = (old.postPatch or "") + ''
              substituteInPlace test/snippet-hmr.test.ts \
                --replace-fail "it('updates the importing slide on every snippet edit'" \
                  "it.skip('updates the importing slide on every snippet edit'"
            '';
          })
        );
  }
