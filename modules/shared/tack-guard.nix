# tack cannot express one input yet, so it stays in flake.nix:
#
#   determinate  a FlakeHub `*` URL; tack has no flakehub scheme
#
# This guard fires a few months from now so the migration gets re-checked
# instead of forgotten. It evaluates offline and only reads the nixpkgs
# version string (`<release>.<YYYYMMDD>.<rev>` on unstable), because `pkgs`
# cannot be forced from a module's top-level without recursing through
# `_module.args`. Stable channels have no date part and stay silent.
# Once `determinate` moves to .tack/pins.toml, delete this file and its import
# in modules/shared/default.nix.
{ lib, pkgs, ... }:
let
  buildDate =
    let
      m = builtins.match ".*\\.([0-9]{8})\\.[0-9a-f]+" lib.version;
    in
    if m == null then null else builtins.elemAt m 0;
  due = buildDate != null && builtins.compareVersions buildDate "20270301" >= 0;

  # .tack/default.nix is locally owned and carries a resolver patch. Re-check
  # upstream resolver changes on every tack bump, then update this version.
  verifiedTackVersion = "2.0.0";
  tackChanged = pkgs.tack.version != verifiedTackVersion;
in
lib.warnIf due
  ''
    modules/shared/tack-guard.nix needs re-checking: nixpkgs ${lib.version}.
    Still outside .tack: determinate, a FlakeHub `*` URL. Check tack for a
    flakehub url scheme, migrate it to .tack/pins.toml, then delete this file and
    its import in modules/shared/default.nix.
  ''
  {
    # `warnings` is evaluated after the module fixpoint, so pkgs.tack.version is
    # safe here; forcing pkgs at this file's top level recurses through _module.args.
    warnings = lib.optionals tackChanged [
      ''
        modules/shared/tack-guard.nix needs re-checking: tack is ${pkgs.tack.version}, resolver verified against ${verifiedTackVersion}.
        Review https://github.com/manic-systems/tack for resolver changes and open issues/PRs, port anything needed into .tack/default.nix, then update verifiedTackVersion here.
      ''
    ];
  }
