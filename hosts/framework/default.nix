{
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    inputs.nixos-hardware.nixosModules.framework-13-7040-amd
    ../../modules/shared
    ../../modules/nixos
    ../../modules/profiles
    ./input.nix
    ./power.nix
    ./profiles.nix
  ];

  environment.systemPackages = with pkgs; [
    framework-tool
    framework-tool-tui
  ];

  # Every desktop host gets both compositor sessions; preselect Umbriel on
  # framework's GDM login screen (the niri module sets defaultSession to niri
  # with mkDefault).
  services.displayManager.defaultSession = "umbriel";
}
