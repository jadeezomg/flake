# PROJECT SKILLS

## Purpose

Project-only skills for this repository.

## Use skills

- `agent-structure`: project-only `.agents/skills/` vs global skills in `~/git/flake-agents`, and agent config wiring.

## Local hazards

- Use `.agents/skills/<name>/SKILL.md` only for skills that make sense inside this flake.
- `.claude/skills` symlinks to `.agents/skills` for Claude Code discovery.
- Global skills live in `~/git/flake-agents/skills/`, deployed by skillshare. The flake links package-shipped skills (`agentsview-finding-history`, `context7-mcp`, `herdr-core`, `just`, `terminal-browser`, `tuicr`) from `modules/profiles/devenv/agents/skillshare.nix`.
- Keep `SKILL.md` concise; add sibling reference files only when needed.

## Structure skills

- `module-structure`: `modules/profiles/**` profile/app layout.
- `flake-structure`: top-level flake layout outside profiles.
- `overlays`: `parts/overlays/` and self-expiring workaround overlays.
- `agent-structure`: `.agents/skills/`, global `~/git/flake-agents`, `data/agents/`, and installed agent config.
- `secrets-structure`: SOPS/age secret layout and wiring.
- `theme-structure`: shared palette and app theme generation.
- `xdg-default-apps`: MIME defaults and desktop app ownership.
- `llm-hosting`: mini's local LLM serving: backends, models, context/KV, embeddings, ops.
- `nix-tracing`: OpenTelemetry: Nix traces, mini's Tempo/Grafana, traced services.
- `desktop-session`: niri, umbriel, Noctalia, greeters, keybinds and per-host outputs.
- `flake-update`: input and package updates, and builds that broke after a bump.
