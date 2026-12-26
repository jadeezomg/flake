---

name: agent-structure
description: Apply this flake's agent configuration layout rules. Use when editing agent skills, Claude Code mods (data/agents/mods), global agent instructions (AGENTS.md), Claude settings, OMP agent config, MCP server registration in ~/git/flake-agents/profiles or skillshare.nix, agent CLI packages, or deciding between project .agents/skills, the flake-agents repo, and package-shipped skills.
---

# Agent Structure

## Scope

Use this skill for agent-facing files: `.agents/skills/`, `data/agents/**` (including `data/agents/mods/`), `modules/profiles/devenv/agents/`, the separate `~/git/flake-agents` repo, and the installed copies in `$HOME`.

## Skill locations

- Project-only skills for this repo live in `.agents/skills/<name>/SKILL.md`.
- `.claude/skills` is a symlink to `../.agents/skills`. The `linkFlakeProjectSkills` activation step in `modules/profiles/devenv/agents/global-config.nix` creates it on switch.
- Global authored skills and their skillshare configuration live in `~/git/flake-agents`, a separate git repo. Edit a global skill in `~/git/flake-agents/skills/<name>/SKILL.md`, including its `references/` files. Host targets, MCP servers, and hooks live in `~/git/flake-agents/profiles/linux/` and `~/git/flake-agents/profiles/caya/`.
- Caya-only orchestration rules live in `~/git/flake-agents/skills/orchestrate-caya/SKILL.md`. The caya profile supplies it with `orchestrate`; the Linux profile excludes it from omp.
- Upstream global skills are Claude Code plugins. `data/agents/global/settings.json` names the marketplace under `extraKnownMarketplaces` and turns the plugin on under `enabledPlugins` (`ponytail@ponytail`, `simple-english@simple-english`, `pstack@cursor-plugins`). Claude Code installs them on start into `~/.claude/plugins`. They are not flake inputs and are not vendored in this repo.
- omp loads the Claude Code plugins too, through its `claude-plugins` source. omp treats the sources of other agents as opt-in, so `data/agents/omp/config.yml` lists it under `enabledProviders`. It loads the skills, slash commands, rules, tools, and MCP servers of each installed plugin. Of the plugin hooks, it runs only `hooks/pre/*.sh` and `hooks/post/*.sh`, not Claude's `hooks.json`. Checked with omp 18.13.2.
- omp loads an installed plugin unless `enabledPlugins` sets it to `false`. Claude Code loads it only when `enabledPlugins` sets it to `true`. So set each installed plugin that you do not use to `false`, or omp loads it.
- Repo-specific skill bundles, such as `mattpocock/skills`, are not global. Each repo declares them in its own project setup. omp reads a project's `.claude/skills` by default (`skills.enableClaudeProject`). Do not install such a bundle as a global plugin: omp would load it in every repo.
- omp does not see the claude.ai-synced plugins and skills (`~/.claude/plugins/synced/`, `~/.claude/skills/synced/`). They are not in `installed_plugins.json`.
- Skillshare deploys `~/git/flake-agents/skills/` through the host profile. Linux writes the omp target (`~/.omp/agent/skills`), `universal` (`~/.agents/skills` for ardia and cua-driver), and claude (`~/.claude/skills` for ardia and cua-driver). Caya writes claude (all skills), omp (all skills except ardia and cua-driver), and universal (ardia and cua-driver).
- Package-shipped skills stay owned by the flake packages. `modules/profiles/devenv/agents/skillshare.nix` links `terminal-browser` and `tuicr` into `~/.claude/skills`, `~/.agents/skills`, and `~/.omp/agent/skills`. Do not copy them into `~/git/flake-agents`.
- Never edit installed copies under `~/.claude/skills/`, `~/.agents/skills/`, or `~/.omp/agent/skills/`. Skillshare and the flake activation own them.

## Skill shape

```text
.agents/skills/<name>/            # project-only
└── SKILL.md

~/git/flake-agents/skills/<name>/ # global, synced by skillshare
├── SKILL.md
└── references/                   # optional, see dotfiles-tools
```

- Keep `SKILL.md` concise.
- Add a `references/` dir only when it makes `SKILL.md` much shorter.
- The frontmatter `description` must name specific triggers. Agents use it for discovery.
- Skillshare names a global skill after its directory, not after the frontmatter `name`. Rename the directory to rename the skill.

## Decision rule

Ask: must this skill follow the user into unrelated repos?

- No: put it in `.agents/skills/<name>/`.
- Yes, and it is dotfiles-specific: add `skills/<name>/SKILL.md` in `~/git/flake-agents`. Commit and push there; hosts pick it up on the next skillshare sync.
- Yes, and it ships inside a Nix package: add its folder to `packageSkills` in `modules/profiles/devenv/agents/skillshare.nix` (for example the `terminal-browser` skill from `pkgs.llm-agents.terminal-browser`). The activation links it into the global skill directories, and the link moves when the package changes.
- Yes, and it is generic: enable its Claude plugin in `settings.json`. A plugin comes whole; one skill cannot be excluded.

## How skillshare is wired (`modules/profiles/devenv/agents/skillshare.nix`)

- `pkgs.skillshare` comes from the `skillshare` pin (`github:runkids/skillshare`) in `.tack/pins.toml` and its overlay in `parts/overlays/default.nix`. It is not in nixpkgs.
- The module sets `SKILLSHARE_CONFIG` to `~/git/flake-agents/profiles/linux/config.yaml` on Linux and `.../profiles/caya/config.yaml` on Darwin.
- `skillshare-sync` pulls `~/git/flake-agents` when it has a remote and runs `skillshare sync --all --plugins`. On Linux a systemd user service runs it at login and a daily timer runs it again. On Darwin a launchd agent runs it at login and every 86400 seconds. A flake switch does not run skillshare.
- The sync script detects the old APM lock (`~/.apm/apm.lock.yaml`) once. On that first run it replaces APM's unmanaged MCP entries with `skillshare sync mcp --replace-entry`, runs `skillshare sync --all --plugins --force` to replace APM skill copies, and writes `~/.local/state/skillshare/apm-cutover`. Skillshare keeps backups of replaced files.
- The package-skill activation moves old APM package-skill copies, including hashed tuicr directories, into `~/.local/state/skillshare/apm-backup` before it creates the new store links.
- `tuicrSkill` patches the herdr launcher inside the tuicr package skill for nu and carries a `dotfilesLib.expiry` guard in `skillshare.nix`. Check its reason when tuicr changes.
- `profiles/*/mcp.yaml` is the source for MCP servers. Linux has `context7-mcp`, `agentsview`, `mcp-nixos`, and `ardia`. Caya has `context7-mcp`, `agentsview` (local server `http://127.0.0.1:8089`), `linear`, and `ardia`. Do not keep secrets there; use `fromEnv` references.
- Hook definitions live in profile `config.yaml` under `hooks.entries`. The flake owns the rest of Claude's `settings.json` and keeps the `hooks` key out of it.
- `claudePluginsUpdate` in `global-config.nix` still runs on each switch and updates the marketplaces and plugins from `settings.json`. The switch steps that run `claude` pass a settings file with `disableAllHooks`, so session hooks do not fire. `just update` does not touch either; it runs `update-packages`, `tack update`, `nix flake update`, `just fmt`, and optional `fwupdmgr`.
- Do not run `skillshare push`, `skillshare pull`, or `skillshare commit`: this repo's git root is the config root and skillshare excludes `config.yaml`. Use git in `~/git/flake-agents`.
- Never edit `~/.apm/apm.yml` or run `apm` for global skills. APM is no longer installed by the flake.

## Claude Code mods

A mod is a Claude Code plugin of function hooks: a pane, a command, or a hook on tool calls.

- Mods live in `data/agents/mods/<name>/`. Each has `.claude-plugin/plugin.json`, `hooks/hooks.json`, and the hooks module.
- `settings.json` loads them through `env.CLAUDE_CODE_PLUGIN_DIRS`. The value is a `:`-separated list of folders. Claude Code expands `~`, so one value works on every host.
- To add a mod, append its folder to that value. To turn a mod off, remove its folder.
- A saved edit reloads the mod in every open interactive session. No switch is needed. A change to `settings.json` takes effect in the next session.
- When Claude Code loads a mod, it writes `.claude-plugin/types/`. That folder holds its own `.gitignore`. Do not edit it. Keep the top-level `tsconfig.json`, which extends it.
- Before you commit a change, run `claude plugin validate <dir>` and `claude plugin test <dir>`. Type-check with `tsc -p <dir>` after Claude Code loaded the mod once.
- Mods load in Claude Code only. omp, pi, and Zed do not read them.
- The Caya account is on a Team plan, so Claude Code seats its built-in guard `cc-plugin-sec-default` ahead of every mod here. The guard skips a mod's `session.compact` hooks: Claude Code always makes its own summary. It also keeps injected rows (reminders, hook context, compaction rows) from `session.append` rewrites. `claude plugin test` runs without the guard. To make sure that a hook runs, use `claude --plugin-dir <dir> --debug-file <log> -p ...` and search the log for `bypassed`.

## MCP servers

- The source is `~/git/flake-agents/profiles/<profile>/mcp.yaml`.
- Use the skillshare schema: `command` and `args` for stdio servers, `url` for HTTP servers.
- Keep host differences in the profile. Do not add host conditionals to Nix for MCP.
- A stdio server needs its binary in `environment.systemPackages` in `default.nix` or in the host profile (`context7-mcp`, `mcp-nixos` on Linux). Keep the profile and package list in sync.
- Remote servers authenticate interactively per client. There is no secret to wire.
- Current servers: `context7-mcp` (stdio), `agentsview` (stdio, local URL on caya and archive URL on Linux), `mcp-nixos` (stdio, Linux only), `linear` (HTTP, caya only), and `ardia` (stdio).

## Global agent config

- `data/agents/global/AGENTS.md` is the source for global instructions.
- `data/agents/global/settings.json` is the source for Claude settings.
- `data/agents/global/themes/dark-ansi-dock.json` is the custom Claude theme that `settings.json` selects. It is `dark-ansi` with the docked pane on the terminal background.
- `data/agents/omp/config.yml` and `data/agents/omp/themes/birds-of-paradise.json` own the omp (oh-my-pi) agent config.
- `global-config.nix` installs these as live symlinks (`mkOutOfStoreSymlink` and `mkLiveSymlink`). Edits take effect without a rebuild.
- `global-config.nix` also writes two read-only files for ponytail: `~/.config/ponytail/config.json` (sessions start at the `ultra` level) and `~/.claude/.ponytail-band` (`off`, so the band stays hidden). Change them in the module.
- `AGENTS.md` fans out to `~/AGENTS.md`, `~/.codex/AGENTS.md`, `~/.config/agents/AGENTS.md`, and `~/.pi/agent/AGENTS.md`. Claude Code reads `~/AGENTS.md` as a parent of every project under `$HOME`, so there is no `~/.claude/CLAUDE.md`. Sessions outside `$HOME` get no global instructions.
- Do not edit the installed copies. Edit the source under `data/agents/` instead.

## Path helpers (`lib/default.nix`)

- `agentsDataDir`: `../data/agents` as a store path.
- `agentDataFiles flakeRoot`: live checkout paths. Keys: `root`, `globalAgentsMd`, `claudeSettings`, `claudeTheme`, `ompConfig`, `ompTheme`.
- `agentSessionSources`: `data/agents/session-sources.nix` as Nix data. It lists where each agent keeps its sessions. The session push and the archive on mini read it.
- Add new agent data files to `agentDataFiles`, or to `dotfilesLib` when modules import them as Nix. Do not hardcode `data/agents/...` in modules. Global skills live outside the flake in `~/git/flake-agents`.

## Sibling modules (`modules/profiles/devenv/agents/`)

- `default.nix`: registers the HM modules below in `home-manager.sharedModules` and installs agent CLI packages in `environment.systemPackages`. Most come from `pkgs.llm-agents`. A new agent CLI goes here.
- `agent-review.nix` and `agent-review.bash`: the `agent-review` command. It starts an omp reviewer in a new Herdr.app terminal for the change of the agent in the current terminal. The agents send messages to each other with `hc send`. The skills `request-review` (author) and `peer-review` (reviewer) in `~/git/flake-agents/skills/` hold the protocol. State is in `<git dir>/agent-review/<review>/`.
- `skillshare.nix`: skillshare, sync script and timer, MCP and skill deployment (above).
- `dsh.nix`: an activation step that adds the `openai-codex` provider route to the dsh web profile (`~/.dsh/profiles/web/cordis.patch.yml`). dsh writes that file itself, so the step merges with `yq` and keeps the other entries.
- `global-config.nix`: live symlinks for global config, Claude plugin updates, and the project skill link (above).
- `herdr-config.nix`: owns `~/.config/herdr/config.toml` as a read-only file, including the Caps prefix chords for Linux and macOS. herdr cannot save settings from its UI, so change the values in the module.
- `herdr-plugins.nix`: links herdr plugin folders from flake packages (`share/herdr/plugins/<id>`) with `herdr plugin link` on switch. It unlinks a store-path plugin that left the list. herdr writes its registry (`~/.config/herdr/plugins.json`) itself, so the flake cannot own that file. Hand-linked and `herdr plugin install` plugins stay as they are.
- `nono-agent.nix` and `nono-profiles.nix`: nono dispatcher and profiles. Profile data lives in `lib/nono-profiles.nix`.
- `pi-packages.nix`: declarative pi packages in `~/.pi/agent/settings.json`.
- `session-push.nix`: a systemd user timer that pushes the session folders from `agentSessionSources` to the archive on mini (`services/agent-sessions.nix` in the private mini-nix repo). Linux only. It runs only when the host has `agentPushKey` in its `host.nix`.
- `session-resume.nix`: the `agent-resume <id>` command and the `tv agent-sessions` channel. They resume a Claude session of any host from the archive on mini. Linux only.
- `tuicr.nix`: the `git review` alias for tuicr.

## Related files

- `.claude/settings.local.json` is git-ignored, machine-local permissions. Do not copy it into the flake by hand.
- `lib/host-status.nix` `skills_status` counts the directories under `$HOME/git/flake-agents/skills`.
- Keep the nested docs in sync: `.agents/skills/AGENTS.md`.
- `~/git/flake-agents/AGENTS.md` has the layout and rules for the agents repo.

## Checks

- Do not build or switch yourself. Ask the user to run `just switch` and report back.
- For `~/git/flake-agents`, inspect the plan with `SKILLSHARE_CONFIG=~/git/flake-agents/profiles/<profile>/config.yaml skillshare sync --all --plugins --dry-run`. A real sync belongs to the user's host timer or a manual run.
- For `.agents/skills/`, confirm the `SKILL.md` exists and is not duplicated in `~/git/flake-agents/skills/`.
- Stage moved skill paths with `git add -A`. Flakes only see tracked files.
