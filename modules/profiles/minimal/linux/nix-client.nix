# Linux-only minimal HM leaf: user-level ~/.config/nix/nix.conf so `nix` / `nh`
# match `modules/shared/environment.nix` before the next switch (needed to
# evaluate mini closures that use CA derivations). Darwin HM would require
# `nix.package` to emit nix.conf; Determinate leaves Nix alone there.
{
  dotfilesLib,
  ...
}:
{
  nix.settings.experimental-features = dotfilesLib.nixExperimentalFeatures;
}
