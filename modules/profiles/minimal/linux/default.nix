# Linux-only user baseline (HM) — pushed by ../default.nix when !isDarwin.
{
  imports = [
    ./environment.nix
    ./guest-password-reminder.nix
    ./nix-client.nix
    ./security.nix
    ./sops-keyring.nix
    ./sops-session-env.nix
  ];

  # `gio trash` exists on Linux; Homebrew's `trash` formula owns the name on
  # Darwin.
  programs = {
    bash.shellAliases.trash = "gio trash";
    nushell.shellAliases.trash = "gio trash";
    zsh.shellAliases.trash = "gio trash";
  };
}
