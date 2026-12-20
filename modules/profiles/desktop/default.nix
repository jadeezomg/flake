{
  config,
  inputs,
  host,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.dotfiles.profiles.desktop;
  shell = host.desktopShell or cfg.shell;
  useDms = shell == "dms";
  useNoctalia = shell == "noctalia";
  useDmsGreeter = cfg.loginManager == "dms-greeter";
  dmsShell = inputs.dms.packages.${pkgs.stdenv.hostPlatform.system}.dms-shell;
  noctaliaPkg = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  imports = [
    ./dms/greeter-acl.nix
    ./gnome
    ./mime.nix
    ./nas.nix
    ./noctalia/greeter.nix
    ./peripherals.nix
  ];

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = !(useNoctalia && useDmsGreeter);
        message = "dms-greeter is DMS-only; use gdm or noctalia-greeter with the Noctalia shell.";
      }
    ];

    home-manager.sharedModules = [
      ./niri-hm.nix
      ./umbriel-hm.nix
      ./gnome/dconf.nix
      ./gnome/home.nix
      ./easyeffects.nix
      ./aux-forever-prices.nix
    ]
    ++ lib.optionals useDms [
      ./dms
      ./dms/dankcalendar.nix
    ]
    ++ lib.optionals useNoctalia [
      ./noctalia
    ];

    programs = {
      dms-greeter = {
        enable = useDms && useDmsGreeter;
        compositor.name = "niri";
        configHome = host.homeDirectory;
        configFiles = [ "${host.homeDirectory}/.config/dms/settings.json" ];
      };

      niri.enable = true;

      # Second session next to niri, picked on the login screen. The module
      # installs the session, its systemd units, and xdg-desktop-portal-umbriel.
      umbriel.enable = true;

      dank-material-shell = lib.mkIf useDms {
        enable = true;
        package = dmsShell;
        quickshell.package = inputs.quickshell.packages.${pkgs.stdenv.hostPlatform.system}.quickshell;
        systemd = {
          enable = useDmsGreeter;
          restartIfChanged = true;
        };
        enableSystemMonitoring = true;
        enableVPN = true;
        enableDynamicTheming = true;
        enableAudioWavelength = true;
        enableCalendarEvents = false;
      };

      noctalia = lib.mkIf useNoctalia {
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
