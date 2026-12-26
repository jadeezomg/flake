# AGENT SKILLS

## Purpose

Authored agent skills for global install. APM installs them from `local/`; see
`modules/profiles/devenv/agents/apm.nix`.

**Migration:** global authored skills now live in `~/git/flake-agents/skills/`
and deploy with skillshare. The `local/` layout below is the outgoing APM
setup until the cutover. Do not edit those copies.

## Use skills

- `agent-structure` — project-only `.agents/skills/` vs global-install `data/agents/skills/`, installed copies, and agent config wiring.

## Local hazards

- APM names a skill after its **directory**, not the frontmatter `name`. Rename the directory to rename the skill.
- Add a new directory under `local/` and APM installs it on the next switch; no second declaration needed.
- Upstream skills are **not** vendored here. They are Claude Code plugins, declared in `data/agents/global/settings.json` (`extraKnownMarketplaces` + `enabledPlugins`). omp loads them too. APM deploys the `local/` skills, and for pi also some plugin bundles (see `apm.nix`).
- Repo-specific skill bundles do not go here or into the global plugins. Each repo declares them in its own project `apm.yml`.
- A plugin comes whole; one skill cannot be excluded. The former `.upstream-ignore` opt-out no longer exists.
- Edit authored skills only under `local/`; project-only skills belong in `.agents/skills/`.
- `work/<name>/` holds work-only additions to a `local/` skill. `apm.nix` appends them on work hosts. Keep caya rules there, not in `local/`.
- Do not edit installed copies under `~/.claude/skills/`. APM overwrites them on switch.
- Each switch runs `apm update -g` and updates the Claude plugins. `just update` does neither.
