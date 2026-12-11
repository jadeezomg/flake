{ host, ... }: {
  # Host-specific NixOS state version. The same host fact also feeds
  # home.stateVersion in parts/hosts.nix. Do not change it on an installed host.
  system.stateVersion = host.stateVersion;

  imports = [
    ./boot.nix
    ./gc.nix
    ./guest-users.nix
    ./hardware.nix
    ./home-wifi.nix
    ./networking.nix
    ./nix-ld.nix
    ./nix-tracing.nix
    ./openssh.nix
    ./security.nix
    ./shells.nix
    ./sops.nix
    ./usrbinenv.nix
    ./user.nix
    ./virtualization.nix
  ];
}
