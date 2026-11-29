# Desktop peripherals — audio (pipewire), printing, graphics libs, display /
# input tooling. Was unconditional Linux base; headless hosts don't need any
# of it, so it's gated on the desktop profile.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.dotfiles.profiles.desktop;
in
{
  config = lib.mkIf cfg.enable {
    hardware.graphics.enable = true;

    # --- Logitech (peripherals) ---
    # OpenLogi replaced Solaar for the G Pro X Superlight 2 Lightspeed receiver
    # (046d:c54d, known since openlogi 0.7.7). The nixpkgs module installs the
    # package and its udev rules; the agent unit is ours because the module
    # does not wire it.
    programs.openlogi.enable = true;

    systemd.user.services.openlogi-agent = {
      description = "OpenLogi background agent (Logitech HID++ device control)";
      after = [ "graphical-session.target" ];
      wantedBy = [ "graphical-session.target" ];
      serviceConfig = {
        ExecStart = "${pkgs.openlogi}/bin/openlogi-agent";
        Restart = "on-failure";
        RestartSec = 5;
      };
    };

    services = {
      # --- Audio (pipewire stack) ---
      pulseaudio.enable = false;
      pipewire = {
        enable = true;
        alsa = {
          enable = true;
          support32Bit = true;
        };
        pulse.enable = true;
        wireplumber.enable = true;
      };
      # --- Printing ---
      printing.enable = true;

      udev.extraRules = ''
        # binepad CandyPad (4249:4350) — grant access to the QMK raw HID
        # interface (usage page 0xFF60) so VIA can remap keys/encoders.
        # Nodes are root-only by default.
        #
        # GROUP/MODE do the real work here: extraRules lands in 99-local.rules,
        # but systemd's uaccess builtin already ran at 70-uaccess.rules, so a
        # bare TAG+="uaccess" is set too late to produce an ACL. GROUP/MODE are
        # applied after all rules are read, so they hold at any priority.
        KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="4249", ATTRS{idProduct}=="4350", GROUP="input", MODE="0660", TAG+="uaccess"
      '';
    };
    security.rtkit.enable = true;

    environment.systemPackages = with pkgs; [
      mission-center

      # --- Audio admin ---
      alsa-utils
      pamixer
      pavucontrol
      playerctl

      # --- Desktop schemas ---
      glib
      gsettings-desktop-schemas

      # --- Display / video ---
      autorandr
      brightnessctl
      wdisplays

      # --- Input ---
      evtest
      libinput
    ];
  };
}
