{
  config,
  dotfilesLib,
  lib,
  pkgs,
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

  flakeRoot = config.dotfiles.flakeRoot;

  # Activation runs with a minimal PATH. Claude Code clones plugins with git,
  # over HTTPS or SSH, and its wrapper brings neither git nor ssh.
  gitBinPath = lib.makeBinPath [
    pkgs.git
    pkgs.openssh
  ];

  # `claude plugin` commands can fire session hooks from settings.json or
  # installed plugins. Those hooks are for real sessions, and the activation
  # PATH is minimal, so they only fail. A settings file turns them off for
  # these runs.
  claudeNoHooks = pkgs.writeText "claude-no-hooks.json" (builtins.toJSON { disableAllHooks = true; });
  claude = "${pkgs.llm-agents.claude-code}/bin/claude --settings ${claudeNoHooks}";
in
{
  home.file = {
    # Claude Code reads ~/AGENTS.md for every project under $HOME. A
    # ~/.claude/CLAUDE.md copy would load the same text twice, so there is none.
    "AGENTS.md".source = agentsLink;
    ".codex/AGENTS.md".source = agentsLink;
    ".config/agents/AGENTS.md".source = agentsLink;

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
    ".omp/agent/extensions/tool-gap" = mkLiveSymlink agentFiles.ompToolGap;
  };

  home.activation = {
    # AGENTS.md sends work files to ~/Agents. nono drops a grant for a folder
    # that does not exist, so the folder must exist before a sandboxed agent starts.
    agentsWorkDir = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      $DRY_RUN_CMD mkdir -p "$HOME/Agents"
    '';

    # Upstream skills are Claude Code plugins (see data/agents/global/settings.json).
    # The flake does not pin them, so each switch on each host pulls the latest
    # versions. Runs after linkGeneration so that a marketplace that was just
    # added to settings.json is known. Skips `@synced` plugins: claude.ai
    # manages them. Skips `@inline` plugins: those are the mods from
    # CLAUDE_CODE_PLUGIN_DIRS, which load from the checkout and have no
    # marketplace to update from. Skips `@builtin` plugins: they come with
    # Claude Code itself. Non-fatal: it needs network.
    claudePluginsUpdate = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      claude="${claude}"
      PATH=${gitBinPath}:$PATH $DRY_RUN_CMD $claude plugin marketplace update \
        || echo "claude: marketplace update failed (will retry next switch)"
      $claude plugin list --json 2>/dev/null \
        | ${pkgs.jq}/bin/jq -r '.[].id | select(endswith("@synced") or endswith("@inline") or endswith("@builtin") | not)' \
        | while read -r p; do
            PATH=${gitBinPath}:$PATH $DRY_RUN_CMD $claude plugin update "$p" \
              || echo "claude: plugin update $p failed (will retry next switch)"
          done
    '';

    # Repo: .claude/skills → .agents/skills, so this flake's own project
    # skills stay visible.
    linkFlakeProjectSkills = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      mkdir -p "${flakeRoot}/.claude"
      $DRY_RUN_CMD ln -snf ../.agents/skills "${flakeRoot}/.claude/skills"
    '';
  };
}
