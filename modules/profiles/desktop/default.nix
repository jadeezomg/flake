{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.dotfiles.profiles.desktop;
  noctaliaPkg = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  imports = [
    ./gnome
    ./mime.nix
    ./nas.nix
    ./noctalia/greeter.nix
    ./peripherals.nix
  ];

  config = lib.mkIf cfg.enable {
    home-manager.sharedModules = [
      ./niri-hm.nix
      ./umbriel-hm.nix
      ./gnome/dconf.nix
      ./gnome/home.nix
      ./easyeffects.nix
      ./aux-forever-prices.nix
      ./noctalia
    ];

    programs = {
      niri.enable = true;

      # Second session next to niri, picked on the login screen. The module
      # installs the session, its systemd units, and xdg-desktop-portal-umbriel.
      umbriel.enable = true;

      noctalia = {
        enable = true;
        package = noctaliaPkg;
        systemd.enable = false;
        recommendedServices.enable = false;
      };
    };

    services = {
      desktopManager.gnome.enable = true;
      gvfs.enable = true;
      tumbler.enable = true;
      power-profiles-daemon.enable = true;
      upower.enable = true;
      orca.enable = lib.mkForce false;
      speechd.enable = false;

      xserver = {
        enable = true;
        xkb = {
          layout = "us";
          variant = "intl";
        };
      };
    };

    environment = {
      sessionVariables = {
        XDG_CURRENT_DESKTOP = "niri:GNOME";
      };

      etc."wayland-sessions/niri.desktop".text = ''
        [Desktop Entry]
        Name=Niri
        Comment=Start Niri Wayland Compositor
        Exec=${config.programs.niri.package}/bin/niri
        Type=Application
        DesktopNames=niri
      '';

      systemPackages = with pkgs; [
        libnotify
        nautilus
        xwayland-satellite
        (symlinkJoin {
          name = "handy";
          # nixpkgs, not llm-agents: the llm-agents build pins an older glibc, so
          # WebKit cannot load the host Mesa driver and the window stays blank.
          paths = [ pkgs.handy ];
          buildInputs = [ makeWrapper ];
          postBuild = ''
            wrapProgram $out/bin/handy --set GTK_THEME Adwaita:dark
          '';
        })
        (pkgs.stdenv.mkDerivation {
          pname = "wow-send-key";
          version = "0.1.0";
          dontUnpack = true;
          nativeBuildInputs = [
            pkgs.pkg-config
            pkgs.wayland-scanner
          ];
          buildInputs = [
            pkgs.wayland
            pkgs.libxkbcommon
          ];
          buildPhase = ''
            runHook preBuild
            wayland-scanner client-header \
              ${pkgs.wtype.src}/protocol/virtual-keyboard-unstable-v1.xml \
              virtual-keyboard-unstable-v1-client-protocol.h
            wayland-scanner private-code \
              ${pkgs.wtype.src}/protocol/virtual-keyboard-unstable-v1.xml \
              virtual-keyboard-protocol.c
            $CC -O2 -Wall -Wextra -o wow-send-key ${./wow-send-key.c} \
              virtual-keyboard-protocol.c -I. \
              $(pkg-config --cflags --libs wayland-client xkbcommon) \
              -Wl,-rpath,${
                lib.makeLibraryPath [
                  pkgs.wayland
                  pkgs.libxkbcommon
                ]
              }
            runHook postBuild
          '';
          installPhase = ''
            runHook preInstall
            install -Dm755 wow-send-key "$out/bin/wow-send-key"
            runHook postInstall
          '';
        })
        wtype
        wl-clipboard
      ];
    };
  };
}
