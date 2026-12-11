{
  config,
  dotfilesLib,
  lib,
  ...
}:
let
  inherit (config.lib.dotfiles)
    mkLiveSymlink
    ;

  # Live checkout paths, not store copies: editing AGENTS.md or settings.json
  # must take effect without a rebuild.
  agentFiles = dotfilesLib.agentDataFiles config.dotfiles.flakeRoot;

  agentsLink = config.lib.file.mkOutOfStoreSymlink agentFiles.globalAgentsMd;
  claudeSettingsLink = config.lib.file.mkOutOfStoreSymlink agentFiles.claudeSettings;
in
{
  home.file = {
    # Claude Code reads ~/AGENTS.md for every project under $HOME. A
    # ~/.claude/CLAUDE.md copy would load the same text twice, so there is none.
    "AGENTS.md".source = agentsLink;
    ".codex/AGENTS.md".source = agentsLink;
    ".config/agents/AGENTS.md".source = agentsLink;
    ".pi/agent/AGENTS.md".source = agentsLink;

    ".claude/settings.json".source = claudeSettingsLink;
    # dark-ansi with the docked pane on the terminal's own background
    # (ansi:black), in place of the lighter ansi:blackBright.
    ".claude/themes/dark-ansi-dock.json" = mkLiveSymlink agentFiles.claudeTheme;

    # ponytail: sessions start at the ultra level, and its band above the
    # prompt stays hidden. `/ponytail lite|full|off` changes the level for one
    # session. settings.json turns off the band's task ledger.
    ".config/ponytail/config.json".text = builtins.toJSON { defaultMode = "ultra"; };
    ".claude/.ponytail-band".text = "off";

    ".omp/agent/config.yml" = mkLiveSymlink agentFiles.ompConfig;
    ".omp/agent/themes/birds-of-paradise.json" = mkLiveSymlink agentFiles.ompTheme;
  };

  # AGENTS.md sends work files to ~/Agents. nono drops a grant for a folder
  # that does not exist, so the folder must exist before a sandboxed agent starts.
  home.activation.agentsWorkDir = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    $DRY_RUN_CMD mkdir -p "$HOME/Agents"
  '';
}
