# 0001 — Nono as the single agent sandboxing system

**Status:** accepted, partly superseded. See "Changes since the decision" at the end.

We unify the previously parallel `nono` and `agent-sandbox.nix` paths onto **nono** as the sole sandboxing layer for coding agents (Claude Code, pi, omp). nono won on three criteria: (1) it composes via `extends` and policy groups, so adding a third agent is small and the two existing profiles stay in lockstep; (2) its native HTTPS broker (reverse proxy with header injection) lets us avoid LLM/git API keys in the sandbox env, satisfying the "broker over passthrough" principle; (3) it integrates with libsecret/secret-service, the de-facto Linux credential standard. `agent-sandbox.nix` is removed in the same change — flake input dropped, `claude-sandbox` devShell deleted.

## Coupled decisions

**Broker-mode credentials via libsecret.** OpenRouter, Context7, and GitHub credentials are loaded from sops into the gnome-keyring (libsecret) at home-manager activation by `modules/profiles/minimal/linux/sops-keyring.nix`. Profiles reference them via `keyring://nono/<account>` URIs; nono's reverse proxy injects them as headers on outbound requests, so the sandbox env never sees the value.

**Per-agent git identity with co-author trailer.** Each agent gets its own author/committer identity (`claude-jadee <claude@jadee.fyi>`, `pi-jadee <pi@jadee.fyi>`) via `GIT_AUTHOR_*` / `GIT_COMMITTER_*` env vars set in the agent profile. omp shares pi's identity since both are pi-derived ("the pi family"); differentiation is via config dir (`~/.omp` vs `~/.pi`), not author. A flake-built `prepare-commit-msg` hook (referenced via `GIT_CONFIG_GLOBAL` → `core.hooksPath`) appends `Co-Authored-By: jadeezomg <github@jadee.fyi>` to every commit, idempotently via `git interpret-trailers --if-exists doNothing`. The host's `~/.gitconfig` remains visible inside the sandbox via the inherited `git_config` policy group; env vars override identity at git's resolution layer, so leaked aliases are not a security concern.

**Profile composition pattern.** Agent profiles are emitted by a single `mkAgentProfile` Nix helper in `lib/nono-profiles.nix`, parameterized by name, base profiles, agent-specific filesystem paths, git identity, and extra credentials. nono itself sees only the materialized child profiles (`claude-flake`, `pi-flake`, `omp-flake`); the shared base lives at the Nix layer. This keeps nono's profile surface minimal while ensuring the agents stay in lockstep.

**omp coexists with pi.** oh-my-pi (binary `omp`) is a fork of pi-mono with extended built-ins (LSP, Python kernel, native browser/MCP, plugin manager). It runs alongside pi rather than replacing it: separate config dir (`~/.omp/agent`), separate nono profile (`omp-flake`), separate Zed agent_server. They share the `pi-jadee` git identity and the OpenRouter broker route. Two intentional asymmetries: (1) omp ships native `--mode acp` so its Zed integration goes direct (`omp --mode acp`) instead of through `pi-acp`; (2) we don't manage omp's plugins declaratively — omp moved from pi's `settings.json .packages` array to a bun-driven plugin manager (`omp plugin install <pkg>` writes `~/.omp/plugins/package.json` and runs `bun install`), which can't cleanly be driven from HM activation. omp's MCP config still mirrors pi's (`omp-mcp.nix` writes the same `mcpServers` shape to `~/.omp/agent/mcp.json`). Plugin install is a one-shot manual step.

**oh-my-pi as a multi-platform binary release.** omp ships as a Bun-compiled standalone executable per platform (203–512 MB), not as an npm package. The flake fetches the upstream release binary directly and patches it (`autoPatchelfHook` on Linux, no-op on Darwin). Only the two platforms that match this flake's hosts are packaged: `x86_64-linux` and `aarch64-darwin`. Updates flow through the standard `just update-packages oh-my-pi` path via a small extension to `update_packages.py`'s `binary_channel` handler — `version_jsonpath` reads `tag_name` from the GitHub `/releases/latest` endpoint, and a short-circuit avoids re-downloading the multi-hundred-MB blobs when the version hasn't moved.

**Capability surface.** Both profiles grant the rootless podman socket (`$XDG_RUNTIME_DIR/podman/podman.sock`), `port_localhost` for host-service access, container spawn (`podman` CLI usable), and open egress. Filesystem stays explicit — only the agent's own dot-dirs are writable beyond the workdir. Claude Code is invoked with `--dangerously-skip-permissions` because nono is now the security boundary; Claude's internal permission prompts become friction.

## Out of scope / future work

1. **Per-tool human-CLI wrappers.** The "every credential-using process gets its own scoped sandbox" model extends naturally to human-invoked CLIs (`kagi-ken-cli`, `ctx7`). Deferred: define `kagi-cli-flake` and `ctx7-cli-flake` profiles, ship `mkSandboxedCli` shims via home-manager so they shadow the bare CLIs on `PATH`, then remove the corresponding entries from `sops-session-env.nix`. Until that lands, the human runs those CLIs unsandboxed and they read keys from session env (status quo).

2. **Anthropic OAuth → broker promotion.** Claude Code persists its OAuth credentials in `~/.claude/.credentials.json` (a `stateDirs`-bound file inside the sandbox), so the `anthropic` broker is decorative for Claude until empirically tested. Test: write a custom `anthropic-oauth` credential definition with `Authorization: Bearer {}`, drop the credentials file from `stateDirs`, and verify Claude Code starts and authenticates. If yes — promote. If no — keep the file and document the asterisk.

3. **Kagi cookie-injection broker.** Kagi (via `kagi-ken-cli`) authenticates with a session-token cookie, not a Bearer header. Test: nono's `inject_mode: header` with `inject_header: Cookie` and `credential_format: kagisid={}` against `kagi.com`. If injection works, kagi joins the keyring and `kagi-cli-flake` is broker-only; if not, fall back to a scoped env-credential (`--env-credential kagi_api_key`) inside the tool profile, never in the user's session env. Tied to item 1.

4. **`sops-session-env.nix` → `sops-keyring.nix` Phase 2.** As tool wrappers land (item 1), the corresponding sops entries migrate from session-env exports to keyring-only entries. Goal state: `sops-session-env.nix` carries only non-credential env vars (locale, paths). `OPENROUTER_API_KEY`, `CONTEXT7_API_KEY`, `KAGI_API_KEY`, and the GitHub agent PAT continue to be exported in session env in Phase 1.

5. **`mini` host integration.** The headless server has no user session and therefore no libsecret keyring daemon. If we later run agents on `mini` (unattended overnight workflows, scheduled runs), the credential pipeline needs an alternative — `pass-secret-service`, a system-level secret store, or sops-decrypted-at-runtime files. Not on the roadmap.

6. **Per-project nono policy overlays.** Today an agent invocation uses one of three static profiles (`claude-flake`, `pi-flake`, `omp-flake`). A project may legitimately need additional `--allow <path>` (e.g. an out-of-tree shared dir) or extra `--open-port` (e.g. a non-standard dev server). Several mechanism options on the table — direnv layer that reads `./.nono/extra.json`, project-local `.envrc` exporting `NONO_ALLOW_*`, or unifying with whatever per-project context is being provisioned more broadly. Not yet designed; will need its own grilling round.

7. **Codex OAuth login broker route.** When `codex` lands in the agents profile (already shipped, broker-side TBD), it'll need its own OpenAI/Anthropic login flow. Likely path: extend `mkAgentProfile`'s `extraCredentials` with codex-specific routes once we have the auth surface mapped. Tracked alongside item 2 since both are "OAuth, not API key" workflows.

8. **Declarative omp plugins.** Skipped at intro time because omp's plugin manager (`bun install` against `~/.omp/plugins/package.json`) doesn't fit a JSON-rewrite activation model cleanly. If this becomes painful (multiple machines drifting on plugin sets), revisit by either: (a) pre-populating `~/.omp/plugins/package.json` declaratively + running `bun install` at HM activation, or (b) shipping a small wrapper that runs `omp plugin install` for missing entries on first launch. No omp plugins are managed declaratively today.

## Changes since the decision (2026-11-02)

The code moved past four parts of this ADR. The decision itself, nono as the single agent sandbox, still holds.

- omp packaging: the flake does not fetch the omp release binary now. `lib/nono-profiles.nix` takes `pkgs.llm-agents.omp` from the `llm-agents` input (commit 2a431e59, 2026-07-27), so `update-packages` does not handle omp. This replaces "oh-my-pi as a multi-platform binary release".
- omp MCP: `omp-mcp.nix` does not exist now. Skillshare syncs the servers from `~/git/flake-agents/profiles/<profile>/mcp.yaml` into `~/.omp/agent/mcp.json` (and `~/.claude.json` on caya). omp reads the user configs of other tools, such as `~/.claude.json`, only for the providers in `enabledProviders`. This replaces the MCP sentence in "omp coexists with pi".
- mini: agents run on mini now, in herdr sessions (mode `mini` in `docs/agents/session-management-plan.md`). Item 5 is on the roadmap again. This ADR does not record how those agents get their credentials.
- Names: the profiles use `open_port`, not `port_localhost`. The Kagi CLI is `kagi` (package `kagi-cli`), not `kagi-ken-cli`.

## Amendment 2026-12-26: `pi` removed

The flake dropped `pi` completely. The nono profiles are now `claude-flake` and `omp-flake`; `pi-flake` and `pi-packages.nix` no longer exist, and the flake no longer creates or manages `~/.pi` (an existing directory is leftover user state). `omp` keeps the `pi-jadee` git identity. The earlier passages that name `pi` record the original state.
