{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Seed the VS Code settings once. The file becomes user-owned after the
  # first switch, so later edits in VS Code are not overwritten.
  seedSettings = {
    "editor.cursorStyle" = "block";
    "editor.accessibilitySupport" = "off";
    "telemetry.telemetryLevel" = "off";
    "window.commandCenter" = true;

    # Ported from the Zed config in ../zed/settings, so both editors behave
    # the same. Zed's `cursor_shape = "hollow"` has no VS Code equivalent.
    "editor.lineNumbers" = "relative";
    "editor.renderWhitespace" = "selection";
    "editor.guides.indentation" = true;
    "editor.bracketPairColorization.enabled" = true;
    "editor.stickyScroll.enabled" = true;
    "editor.inlayHints.enabled" = "on";
    "editor.tabSize" = 4;
    "files.autoSave" = "onFocusChange";
    "search.smartCase" = true;

    # Font settings
    "editor.fontFamily" = "'Iosevka Nerd Font', 'Iosevka', Menlo, Monaco, 'Courier New', monospace";
    "editor.fontSize" = 13;
    "editor.fontLigatures" = true;
    "terminal.integrated.fontFamily" = "'Iosevka Nerd Font', 'Iosevka', monospace";
    "terminal.integrated.fontSize" = 13;
    "debug.console.fontFamily" = "'Iosevka Nerd Font', 'Iosevka', monospace";

    # Terminal settings - use nushell as default
    "terminal.integrated.defaultProfile.osx" = "nu";
    "terminal.integrated.profiles.osx" = {
      "nu" = {
        "path" = "/run/current-system/sw/bin/nu";
        "args" = [ "-l" ];
        "icon" = "terminal";
      };
      "zsh" = {
        "path" = "/bin/zsh";
        "args" = [ "-l" ];
      };
      "bash" = {
        "path" = "/bin/bash";
        "args" = [ "-l" ];
      };
    };

    # The NixOS hosts install VS Code through the same module, and Zed uses
    # `shell.program = "nu"` on every platform.
    "terminal.integrated.defaultProfile.linux" = "nu";
    "terminal.integrated.profiles.linux" = {
      "nu" = {
        "path" = "/run/current-system/sw/bin/nu";
        "args" = [ "-l" ];
        "icon" = "terminal";
      };
      "bash" = {
        "path" = "/run/current-system/sw/bin/bash";
        "args" = [ "-l" ];
      };
    };
    "terminal.integrated.copyOnSelection" = true;

    # Git settings
    "git.confirmSync" = false;
    "git.autofetch" = true;
    "git.enableSmartCommit" = true;
    "git.blame.editorDecoration.enabled" = true;

    # Explorer settings
    "explorer.confirmDelete" = false;
    "explorer.confirmDragAndDrop" = false;
  };

  # VS Code uses a different user directory on Darwin.
  userDir =
    if pkgs.stdenv.hostPlatform.isDarwin then
      "${config.home.homeDirectory}/Library/Application Support/Code/User"
    else
      "${config.xdg.configHome}/Code/User";

  seedFile = pkgs.writeText "vscode-seed-settings.json" (builtins.toJSON seedSettings + "\n");
in
{
  programs.vscode = {
    enable = true;
    mutableExtensionsDir = true;
  };

  # Write settings.json only when it does not exist yet. Afterwards the user
  # owns the file and installs marketplace extensions directly in VS Code.
  home.activation.vscodeSeedSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    settings_path=${lib.escapeShellArg "${userDir}/settings.json"}
    if [ ! -e "$settings_path" ] && [ ! -L "$settings_path" ]; then
      $DRY_RUN_CMD mkdir -p ${lib.escapeShellArg userDir}
      $DRY_RUN_CMD install -m 0644 ${seedFile} "$settings_path"
    fi
  '';
}
