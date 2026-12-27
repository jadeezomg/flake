# Theme GUI payload (HM half) — pushed only when theme.gui is enabled; the
# headless server keeps the ./stylix.nix baseline without any of this.
{
  config,
  isDarwin ? false,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.lib.dotfiles)
    mkLiveSymlink
    ;

  # Wallpaper/image data lives in ./wallpapers and ./images; the live
  # symlinks below expose them under ~/Pictures.
  assetsDir = "${config.dotfiles.flakeRoot}/modules/profiles/theme";

  palette = config.dotfiles.theme.palette;

  # Stylix's Noctalia target maps mPrimary = base0D, mSecondary = base0E,
  # mTertiary/mHover = base0C, and mError = base08. The base16 slots are the
  # blue, magenta, cyan, and cream accents every other app uses. Override those
  # slots for Noctalia only: the shell accents are the palette greens and
  # errors use the ANSI red. Keep the base16 scheme itself unchanged so the
  # terminals and other Stylix targets keep their semantic colors.
  noHash = lib.removePrefix "#";
  noctaliaPaletteColors = {
    base08 = noHash palette.ansi-red;
    base0C = noHash palette.ansi-green;
    base0D = noHash palette.ansi-bright-green;
    base0E = noHash palette.ansi-green;
  };
  # The Stylix Noctalia target reads colors.withHashtag, so the override must
  # patch that nested view too; a top-level baseXX override alone is ignored.
  noctaliaPaletteOverride = noctaliaPaletteColors // {
    withHashtag = lib.mapAttrs (_: v: "#${v}") noctaliaPaletteColors;
  };
in
{
  stylix = {
    # Apps draw their content at 90% alpha themselves. Umbriel window rule
    # opacity would also fade the window border, which stays fully opaque.
    # 90% and not 80%: the HDR ultrawide mixes in linear light, so the same
    # alpha looks more transparent there than on the SDR portrait screen.
    opacity = {
      applications = 0.9;
      desktop = 0.9;
      popups = 0.9;
      terminal = 0.9;
    };

    cursor = {
      package = pkgs.phinger-cursors;
      name = "phinger-cursors-dark";
      size = 24;
    };

    image = ./wallpapers/wallpaper.jpg;

    targets = {
      noctalia.colors.override = noctaliaPaletteOverride;

      gtk = {
        enable = true;
        # GTK apps draw their own translucent background, so the compositor
        # border stays opaque. Only the window background carries the
        # opacity. Views are transparent on top of it, and header bars,
        # sidebars, and cards add a light base01 tint: opaque base01 layers
        # would hide the transparency, like the stacked layers in Zen.
        # Popovers are their own surface. In-window dialogs stay opaque.
        # Stylix gives unfocused header bars and sidebars the window color,
        # which is a second layer on the window. They are transparent instead.
        # Nautilus puts the view class on its window, so the window paints the
        # transparent view color. The window.view rule paints the window color.
        extraCss =
          let
            p = config.dotfiles.theme.palette;
            alpha = toString config.stylix.opacity.applications;
          in
          ''
            @define-color window_bg_color alpha(${p.bg-primary}, ${alpha});
            @define-color view_bg_color transparent;
            @define-color headerbar_bg_color alpha(${p.bg-secondary}, 0.4);
            @define-color headerbar_backdrop_color transparent;
            @define-color sidebar_bg_color alpha(${p.bg-secondary}, 0.4);
            @define-color sidebar_backdrop_color transparent;
            @define-color card_bg_color alpha(${p.bg-secondary}, 0.4);
            @define-color popover_bg_color alpha(${p.bg-secondary}, ${alpha});

            window.view {
              background-color: @window_bg_color;
            }
          '';
      };
      zen-browser = {
        profileNames = [ "default" ];
        # opacity.applications = 0.5;
      };
    };
  };

  home.pointerCursor.enable = lib.mkIf (!isDarwin) true;

  home.file = {
    "Pictures/Images" = mkLiveSymlink "${assetsDir}/images";
    "Pictures/Wallpapers" = mkLiveSymlink "${assetsDir}/wallpapers";
  };
  gtk = lib.mkIf (!isDarwin) {
    iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
  };
}
