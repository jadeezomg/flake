# Homebrew side of the work profile (darwin-only leaf — `homebrew.*` doesn't
# exist on NixOS). Platform policy and tap pins live in
# modules/darwin/homebrew.nix.
{
  config,
  lib,
  ...
}:
let
  cfg = config.dotfiles.profiles.work;
in
{
  home-manager.sharedModules = lib.mkIf cfg.enable [
    ./brew-casks
  ];

  homebrew = lib.mkIf cfg.enable {
    brews = [
      "trash" # Send files to Finder Trash from CLI
    ];

    casks = [
      # --- Productivity ---
      "1password" # Password manager (Mac-specific GUI)
      "1password-cli" # 1Password CLI
      "notion" # Notes and collaboration
      "slack" # Team communication (simpler via Homebrew)
      "claude" # Claude Desktop
      "linear" # Linear Desktop

      # --- Browsers ---
      "ardia-browser/tap/ardia" # Ardia browser (own tap; CLI comes from its Command Line plugin)
      "firefox"
      "google-chrome"

      # --- Utilities ---
      "handy" # Offline speech-to-text desktop app
      "soirihiroka/tap/shrimply" # Video editor (own tap)
      "vorssaint" # Menu bar toolkit: mouse, clipboard, screenshots and more (brew-casks/vorssaint.nix)

      # --- Fonts (not in nixpkgs) ---
      "font-sf-mono"
      "font-sf-pro"

      # --- Design Resources ---
      "sf-symbols" # Apple SF Symbols
    ];

    masApps = {
      # Add Mac App Store apps here by ID (find via: mas search "App Name")
      # Example: "Xcode" = 497799835;
    };
  };
}
