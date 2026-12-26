# Homebrew platform policy for Darwin. Profiles contribute only their own
# brews and casks; this module owns the nix-homebrew bootstrap, taps, and
# global activation settings.
{
  config,
  inputs,
  user,
  ...
}:
{
  nix-homebrew = {
    inherit user;
    enable = true;

    # Homebrew >= 6.0 refuses to load formulae and casks from untrusted
    # third-party taps. `brew bundle` trusts the entries in its own Brewfile
    # (nix-darwin's `trusted: true`) but only persists that trust as it goes, so
    # the `brew cleanup` in the same activation can still abort with "Refusing to
    # load cask ardia-browser/tap/ardia from untrusted tap ardia-browser/tap".
    # nix-homebrew runs `brew trust` during the Homebrew setup phase, before the
    # bundle step, which makes a fresh install deterministic instead of needing a
    # second switch.
    trust.taps = [
      "soirihiroka/tap" # shrimply
      "ardia-browser/tap" # ardia
    ];

    # One trust store for every brew invocation. This is baked into the brew
    # wrapper, so it covers activation — which drops XDG_CONFIG_HOME, since
    # nix-darwin runs brew under `sudo --set-home env …` — as well as interactive
    # shells. Without it the two contexts use ~/.homebrew/trust.json and
    # ~/.config/homebrew/trust.json respectively, and trust granted in one is
    # invisible in the other.
    extraEnv.XDG_CONFIG_HOME = "${config.users.users.${user}.home}/.config";

    taps = {
      "homebrew/homebrew-core" = inputs.homebrew-core;
      "homebrew/homebrew-cask" = inputs.homebrew-cask;
      "homebrew/homebrew-bundle" = inputs.homebrew-bundle;
      "soirihiroka/tap" = inputs.homebrew-shrimply-tap;
      "ardia-browser/homebrew-tap" = inputs.homebrew-ardia-tap;
    };
    mutableTaps = true;
    autoMigrate = true;
  };

  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = true;
      cleanup = "uninstall";
      # Upgrades run during activation; transient network/CDN issues can
      # fail the switch — set to false if that bites.
      upgrade = true;
    };

    taps = builtins.attrNames (config.nix-homebrew.taps or { });
  };
}
