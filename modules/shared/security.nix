{ pkgs, ... }: {
  # --- sudo (NixOS + nix-darwin) ---
  security.sudo.extraConfig = ''
    Defaults pwfeedback # Show asterisks when typing password
  '';

  # --- Encryption CLIs (system-wide) ---
  environment.systemPackages = with pkgs; [
    age
    sops
  ];
}
