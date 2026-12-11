{
  users = {
    jadee = {
      username = "jadee";
      fullName = "Jadee";
      email = "me@jadee.fyi";
      gitEmail = "github@jadee.fyi";
      description = "jadee";
      extraGroups = [
        "gamemode"
        "input"
        "networkmanager"
        "podman"
        "uinput"
        "video"
        "wheel"
      ];
      # Authorized SSH public keys for jadee on all NixOS hosts (see modules/nixos/openssh.nix).
      sshKeys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA+aciat7EcEICxtjz/xNiJ1sLsOT9w2GxKUPSL3bG1t"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAbIeHyzeI6Z5sD/Enn11dzBSobwFrDbPK/K56jw8R6F"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILJz+YoBDQ16FthLVSaFxBJYo3Ch8SVerQGcnPsaMkSo github.com.sincerity372@passmail.net"
        # Herdr Android app.
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF/fBbbyn/q1A+pZJM84cbTSYPuNa8s/ENeeqtR41htY herdr-mobile"
      ];
      packages = [ ];
    };

    caya-jonas = {
      username = "jonashippauf";
      fullName = "Jonas Hippauf";
      email = "jonas.hippauf@getcaya.com";
      gitEmail = "github@jadee.fyi";
      description = "Caya Darwin User";
      homeDirectory = "/Users/jonashippauf";
      stateVersion = "26.05";
      extraGroups = [ ];
      packages = [ ];
    };

    # NixOS guest: no wheel/sudo; video/audio/network for desktop login (GDM + Niri/GNOME)
    angelie = {
      username = "angelie";
      fullName = "Angelie";
      description = "Angelie";
      initialPassword = "gremlin";
      promptPasswordChange = true;
      extraGroups = [
        "audio"
        "networkmanager"
        "video"
      ];
      packages = [ ];
    };
  };
}
