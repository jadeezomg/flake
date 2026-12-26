let
  inherit (import ../lib.nix) darwinUser;
in
{
  hostname = "caya";
  # No ssh alias — caya is the work laptop and nothing dials into it. Opting out
  # explicitly rather than by omission, since hosts/hosts.nix otherwise defaults
  # sshAddress to the hostname.
  sshAddress = null;
  inherit (darwinUser) username;
  system = "aarch64-darwin";
  homeDirectory = darwinUser.homeDirectory or "/Users/${darwinUser.username}";
  stateVersion = darwinUser.stateVersion or "26.05";
  buildCores = 6;

  # Host policy that is not implied by the operating system.
  use1Password = true; # all caya credentials live in the Employee vault via the op CLI
  openRouter = false; # OpenRouter is NixOS-only
  agentsviewLocal = true; # keep work sessions local instead of archiving to mini
  zenProfile = "caya";
}
