# Skillshare deploys global skills and MCP servers from ~/git/flake-agents.
#
# The repo owns the skills and profiles. The flake owns the skillshare binary,
# SKILLSHARE_CONFIG, the login/daily sync, and bootstraps the checkout from the
# public repo when missing. A flake switch does not deploy the repo's skills
# itself. The first sync after the APM cutover also replaces APM's MCP entries
# and skill copies; skillshare backs up what it replaces.
{
  config,
  dotfilesLib,
  isDarwin ? false,
  lib,
  pkgs,
  ...
}:
let
  home = config.home.homeDirectory;
  agentsRepo = "${home}/git/flake-agents";
  agentsRepoUrl = "https://github.com/jadeezomg/flake-agents.git";
  profile = if isDarwin then "caya" else "linux";
  skillshareConfig = "${agentsRepo}/profiles/${profile}/config.yaml";

  stateDir = "${home}/.local/state/skillshare";
  apmCutoverMarker = "${stateDir}/apm-cutover";
  apmBackupDir = "${stateDir}/apm-backup";

  # MCP targets and servers live in profiles/<profile>/mcp.yaml. APM wrote
  # some of those entries before skillshare owned them. The first sync finds
  # actual conflicts from a dry-run plan and replaces only those entries, so
  # skillshare keeps its own backup.

  tuicr = pkgs.llm-agents.tuicr;

  # tuicr's herdr launcher types `bash -c '<script>'` into the new pane and
  # escapes each ' in the script as '\''. nu, the pane shell here, has no such
  # escape, so the end marker never reaches the pane and the launcher waits
  # forever. The patch writes the script to a file and types `bash <file>`,
  # which every shell parses the same way. The script deletes its own file.
  # Verified 2026-12-26 against tuicr 0.31.0: the launcher still uses `bash -c`.
  tuicrSkill =
    (dotfilesLib.expiry { inherit lib; } "modules/profiles/devenv/agents/skillshare.nix").recheckWhen
      {
        stale = lib.versionAtLeast tuicr.version "0.35";
        reason = "tuicr reached 0.35 (nu patch verified needed at 0.31.0); check whether skills/tuicr/tuicr-wrapper-herdr.sh still types `bash -c '...'` into the pane, and drop tuicrSkill's patch if the launcher works in nu.";
      }
      (
        pkgs.runCommand "tuicr-skill-${tuicr.version}" { } ''
          mkdir $out
          cp -r ${tuicr}/share/skills/tuicr/tuicr $out/tuicr
          chmod -R u+w $out
          substituteInPlace $out/tuicr/tuicr-wrapper-herdr.sh --replace-fail \
            ${lib.escapeShellArg ''pane_command="bash -c '$escaped_inner_script'"''} \
            ${lib.escapeShellArg (
              lib.concatStringsSep "\n  " [
                "script_file=$(mktemp /tmp/tuicr-run.XXXXXX)"
                ''printf '%s\n' 'rm -f -- "$0"' "$inner_script" >"$script_file"''
                ''pane_command="bash $script_file"''
              ]
            )}
        ''
      );

  # Skills that ship inside Nix packages stay owned by the flake packages. The
  # setup links them into the global skill directories next to skillshare's
  # links; skillshare merge mode preserves these local links.
  packageSkills = {
    context7-mcp = "${pkgs.context7-mcp}/share/skills/context7-mcp/context7-mcp";
    herdr-core = "${pkgs.herdr-core}/share/skills/herdr-core/herdr-core";
    just = "${pkgs.just}/share/skills/just/just";
    terminal-browser = "${pkgs.llm-agents.terminal-browser}/lib/terminal-browser/skills/default/terminal-browser";
    # A bare store path would name the skill after its hash, so the skill sits in $out/tuicr.
    tuicr = "${tuicrSkill}/tuicr";
  };
  skillTargets = [
    ".claude/skills"
    ".agents/skills"
    ".omp/agent/skills"
  ];

  packageSkillActions = lib.concatMap (
    base:
    let
      action = name: source: {
        inherit name source;
        target = "${home}/${base}/${name}";
        backup = "${apmBackupDir}/${lib.replaceStrings [ "/" ] [ "-" ] "${base}/${name}"}";
      };
      agentsviewSource =
        if base == ".claude/skills" then
          "${pkgs.llm-agents.agentsview}/share/agentsview/skills/claude/agentsview-finding-history"
        else
          "${pkgs.llm-agents.agentsview}/share/agentsview/skills/agents/agentsview-finding-history";
    in
    map (name: action name packageSkills.${name}) (lib.attrNames packageSkills)
    ++ [ (action "agentsview-finding-history" agentsviewSource) ]
  ) skillTargets;

  installPackageSkill = item: ''
    $DRY_RUN_CMD mkdir -p ${lib.escapeShellArg (dirOf item.target)}
    if [ -e ${lib.escapeShellArg item.target} ] && [ ! -L ${lib.escapeShellArg item.target} ]; then
      $DRY_RUN_CMD mkdir -p ${lib.escapeShellArg apmBackupDir}
      $DRY_RUN_CMD mv ${lib.escapeShellArg item.target} ${lib.escapeShellArg item.backup}
    fi
    $DRY_RUN_CMD ln -snf ${lib.escapeShellArg item.source} ${lib.escapeShellArg item.target}
  '';

  # APM named the tuicr skill directory with a package hash. Move old copies
  # aside so they do not show up as a second skill next to the new link.
  oldTuicrCleanup = lib.concatMapStringsSep "\n" (base: ''
    for old in ${lib.escapeShellArg "${home}/${base}"}/*tuicr-skill*; do
      if [ -e "$old" ] || [ -L "$old" ]; then
        $DRY_RUN_CMD mkdir -p ${lib.escapeShellArg apmBackupDir}
        $DRY_RUN_CMD mv "$old" ${lib.escapeShellArg apmBackupDir}/${
          lib.replaceStrings [ "/" ] [ "-" ] base
        }-''${old##*/}
      fi
    done
  '') skillTargets;

  syncScript = pkgs.writeShellApplication {
    name = "skillshare-sync";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.git
      pkgs.jq
      pkgs.skillshare
    ];
    text = ''
      set -euo pipefail
      repo=${lib.escapeShellArg agentsRepo}
      url=${lib.escapeShellArg agentsRepoUrl}
      config=${lib.escapeShellArg skillshareConfig}
      marker=${lib.escapeShellArg apmCutoverMarker}

      if ! git -C "$repo" rev-parse --git-dir >/dev/null 2>&1; then
        if [ -d "$repo" ] && [ -n "$(ls -A "$repo" 2>/dev/null || true)" ]; then
          echo "skillshare: $repo exists but is not a git checkout; skipping sync" >&2
          exit 0
        fi
        mkdir -p "$(dirname "$repo")"
        echo "skillshare: cloning $url into $repo"
        git clone --quiet "$url" "$repo"
      fi

      if ! git -C "$repo" remote get-url origin >/dev/null 2>&1; then
        git -C "$repo" remote add origin "$url"
        echo "skillshare: added origin $url"
      fi

      branch=$(git -C "$repo" symbolic-ref --quiet --short HEAD || true)
      if [ -n "$branch" ] && ! git -C "$repo" rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' >/dev/null 2>&1; then
        git -C "$repo" fetch --quiet origin "$branch" || true
        git -C "$repo" branch --quiet --set-upstream-to="origin/$branch" "$branch" 2>/dev/null || true
      fi

      export SKILLSHARE_CONFIG="$config"

      if [ -n "$(git -C "$repo" remote 2>/dev/null || true)" ]; then
        git -C "$repo" pull --ff-only \
          || echo "skillshare: git pull failed; syncing the current checkout" >&2
      fi

      force=()
      if [ -f "$HOME/.apm/apm.lock.yaml" ] && [ ! -f "$marker" ]; then
        # APM wrote MCP entries that skillshare sees as unmanaged. Replace
        # only real conflicts from the dry-run plan; skillshare keeps backups.
        plan=$(skillshare sync mcp -g --dry-run --json 2>/dev/null || true)
        replace_args=()
        while IFS= read -r entry; do
          if [ -n "$entry" ]; then
            replace_args+=(--replace-entry "$entry")
          fi
        done < <(
          printf '%s' "$plan" \
            | jq -r 'select(.blocked == true) | .changes[] | select(.action == "conflict") | (.target + ":" + .name)' \
              2>/dev/null \
            | sort -u || true
        )
        if [ "''${#replace_args[@]}" -gt 0 ]; then
          skillshare sync mcp -g "''${replace_args[@]}" \
            || echo "skillshare: could not replace all old APM MCP entries; run skillshare sync --all after fixing any conflict" >&2
        fi
        force=(--force)
      fi

      if skillshare sync --all --plugins "''${force[@]}"; then
        if [ "''${#force[@]}" -gt 0 ]; then
          mkdir -p "$(dirname "$marker")"
          : > "$marker"
        fi
      fi
    '';
  };
in
lib.mkMerge [
  {
    home = {
      packages = [
        pkgs.skillshare
        syncScript
      ];
      sessionVariables.SKILLSHARE_CONFIG = skillshareConfig;
      file = {
        ".claude/agents/agentsview-search-conversations.md".source =
          "${pkgs.llm-agents.agentsview}/share/agentsview/skills/claude/agentsview-search-conversations.md";
      };
      activation.packageSkills = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        ${lib.concatMapStringsSep "\n" installPackageSkill packageSkillActions}
        ${oldTuicrCleanup}
      '';
    };
  }

  (lib.mkIf (!isDarwin) {
    systemd.user.services.skillshare-sync = {
      Unit.Description = "Sync global agent skills and MCP servers from flake-agents";
      Service = {
        Type = "oneshot";
        ExecStart = lib.getExe syncScript;
      };
      Install.WantedBy = [ "default.target" ];
    };

    systemd.user.timers.skillshare-sync = {
      Unit.Description = "Sync global agent skills and MCP servers from flake-agents daily";
      Timer = {
        OnCalendar = "daily";
        RandomizedDelaySec = "15m";
        Persistent = true;
      };
      Install.WantedBy = [ "timers.target" ];
    };
  })

  (lib.mkIf isDarwin {
    launchd.agents.skillshare-sync = {
      enable = true;
      config = {
        ProgramArguments = [ (lib.getExe syncScript) ];
        RunAtLoad = true;
        StartInterval = 86400;
        ProcessType = "Background";
        StandardOutPath = "${home}/Library/Logs/skillshare-sync.log";
        StandardErrorPath = "${home}/Library/Logs/skillshare-sync.log";
      };
    };
  })
]
