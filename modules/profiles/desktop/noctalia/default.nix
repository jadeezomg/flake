{
  config,
  host,
  inputs,
  pkgs,
  ...
}:
let
  inherit (config.lib.dotfiles) mkLiveSymlink;

  noctaliaPkg = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default;
  extraPackages = import ./extra-packages.nix { inherit pkgs; };

  hostSettingsFile = host.noctaliaSettingsFile or "settings.toml";
  settingsDir = "${config.dotfiles.flakeRoot}/modules/profiles/desktop/noctalia/config";
in
{
  # Noctalia's own HM module, not the older copy in Home Manager. It disables
  # HM's `programs/noctalia`, so the option is declared once, and adds
  # `extraPackages`: those binaries go on Noctalia's PATH only, through a
  # wrapper around the package, instead of the user profile. `gnome/home.nix`
  # starts the shell with that wrapper. The modules diverged: HM has no
  # `extraPackages`, and Noctalia's keeps the `validateConfig` →
  # `checkConfig` rename.
  imports = [
    inputs.noctalia.homeModules.default
    ./wow-idle-inhibit.nix
  ];

  programs.noctalia = {
    enable = true;
    package = noctaliaPkg;
    extraPackages = extraPackages;
    systemd.enable = false;
    checkConfig = true;
    # Only Stylix writes `settings` (theme, font, wallpaper), so the generated
    # ~/.config/noctalia/config.toml holds just those keys. ./config/settings.toml
    # is the full source of truth, live-symlinked below as the GUI layer.
    #
    # Do not feed settings.toml into `settings` again. When the GUI saves a
    # page, Noctalia drops every key that matches a lower layer. With
    # settings.toml as its own lower layer, unchanged keys matched themselves
    # and were dropped, and the next rebuild removed them from config.toml too.
    # That lost the panel glass mode and other settings (2026-10-24).
  };

  # Allow migration from the old live-symlink layout to HM-managed config.toml.
  xdg.configFile."noctalia/config.toml".force = true;

  # The settings the GUI writes are the ones that actually win, so point them at
  # the checkout instead of leaving them in unversioned state. Verify the link
  # survived a write with `just symlink-check` — an app that saves via
  # write-temp-then-rename would replace it with a plain file and drift again.
  home.file.".local/state/noctalia/settings.toml" =
    mkLiveSymlink "${settingsDir}/${hostSettingsFile}";
}
