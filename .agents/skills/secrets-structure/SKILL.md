---

name: secrets-structure
description: Apply this flake's SOPS/age secret layout rules. Use when adding, moving, documenting, or wiring secrets, age recipients, host runtime keys, deploy keys, session-env API keys, sops templates, or keyring delivery.
---

# Secrets Structure

## Scope

Use this for `secrets/`, `.sops.yaml`, secret-consuming Nix modules, `Justfile` secret recipes, and docs that describe secret handling.

## Source files

- `secrets/secrets.yaml`: encrypted SOPS data. Edit only with `sops` or `just secret-set`.
- `secrets/SCHEMA.md`: canonical schema. It must list every key that Nix references. Update it with every key change.
- `.sops.yaml`: age recipient anchors and one creation rule.
- `docs/secrets/`: key-management procedures (`sops-age-keys.md`, `per-host-and-pass-plan.md`).
- `lib/default.nix`: `sopsFile` points at `secrets/secrets.yaml` for all modules.
- The private `mini-nix` repo (flake input `mini-nix`) holds mini's `mini/**` keys in its own `secrets/secrets.yaml`, with its own `.sops.yaml` and `secrets/SCHEMA.md`. Its `module.nix` sets `sopsFile` for each `mini/**` key. Shared keys stay in this repo. Some mini-nix services read them too.

## Key model

- Editor age key: `~/.config/sops/age/keys.txt`, anchor `&editor`. Create it with `just setup-age-editor`.
- NixOS host runtime keys: `/var/lib/private/sops/age/keys.txt`, anchors `&framework`, `&desktop`, `&mini`. Set in `modules/nixos/sops.nix`.
- Caya (`aarch64-darwin`) uses 1Password exclusively: credentials live in the `Employee` vault and are accessed through the `op` CLI (`op://Employee/<item>/credential` in nono profiles). Caya has no SOPS age key and is not a recipient in `.sops.yaml`.
- SSH login private keys stay on clients. Host age private keys stay on hosts. Never store either in SOPS.
- SSH deploy private keys can live in SOPS for daemon use only. Current example: `mini/backup/unraid-ssh-key` in mini-nix (`services/immich-backup.nix`, `services/agent-sessions.nix`). Public halves are not stored.
- The `.sops.yaml` `path_regex` matches only files directly in `secrets/`. A file in a subdirectory gets no recipients.
- Every recipient can decrypt the whole file. The schema's "Consumed on" column says who reads a value, not who can decrypt it.

## Secret layout

- Use lower_snake_case for YAML keys. Host-specific values live under `<hostKey>/...`.
- Multi-line values use YAML literal blocks (`|`).
- User password hashes live at `users/jadee/password_<hostKey>`. `modules/nixos/user.nix` maps `hostKey` to that path.
- Nesting in YAML does not decide export. The wiring form (below) decides it.

## Wiring forms

1. HM session-env secret (NixOS only). Declare `sops.secrets."<attr>" = { key = "<yaml/path>"; path = ...; }` in `modules/profiles/minimal/linux/security.nix`. `sops-session-env.nix` exports every attribute declared there. The variable name is the attribute in upper case, with `-` changed to `_` (`openrouter-api-key` -> `OPENROUTER_API_KEY`). `sessionEnvExcludeAttrs` is empty, so `kagi-api-key` and `kagi-session-token` (from nested `kagi/*`) export as `KAGI_API_KEY` and `KAGI_SESSION_TOKEN`. Fan-outs: `github-token` -> `NIX_CONFIG` only. It does not export `GITHUB_TOKEN`, because `gh` prefers that variable over `gh auth`. `hf-token` -> `HF_TOKEN`, `HUGGING_FACE_HUB_TOKEN` (`hfTokenSecretAttrs`). Delivery: shell init for bash, zsh, and nushell, plus `~/.config/environment.d/50-sops-secrets.conf` and `systemctl --user set-environment`.
2. Keyring secret (NixOS only). `minimal/linux/sops-keyring.nix` copies a curated subset into libsecret (gnome-keyring) for the nono sandbox broker. The map is `agentKeyMap`: `openrouter-api-key`, `context7-api-key`, and `agent-pat` (stored as `github_token`).
3. Plain `sops.secrets` file. Declare `sops.secrets."<yaml/path>"` and read `.path` in the consumer. Examples: `users/jadee/password_<hostKey>` (`modules/nixos/user.nix`), `mini/media/**` and `mini/backup/**` in mini-nix `services/`, and `grafana_secret_key` (mini-nix `services/tracing.nix`, `owner = "grafana"`, read through Grafana's `$__file{<path>}` syntax).
4. `sops.templates`. Declare the secrets, then render a file with `config.sops.placeholder.<attr>`. Current templates:
   - `caddy.env` (mini-nix `services/caddy.nix`): `cloudflare_dns_api_token`, `tailscale_authkey`.
   - `hermes.env` (mini-nix `services/hermes.nix`): `openrouter_api_key`, `agent_pat`, `hf_token`, `kagi/session_token`, `context7_api_key`, `matrix/hermes_*`, `telegram/*`.
   - `matrix-continuwuity.env` (mini-nix `services/matrix.nix`): `matrix/registration_token`.
   - `mini-llm-hf.env` (mini-nix `secrets.nix`): `hf_token`.
   - `ntfy.env` (mini-nix `services/ntfy.nix`): `mini/ntfy/*`.
   - `networkmanager-yukikaze.env` (`modules/nixos/home-wifi.nix`): `wifi/yukikaze_psk`.
   - `kagi.toml` (`minimal/linux/security.nix`, HM): `kagi-api-key`, `kagi-session-token` -> `~/.kagi.toml`.
   - `vicinae-github.json` (`modules/profiles/apps/vicinae.nix`, HM): `github-token`, only if that attribute exists.
   - `vicinae-ai.json` (`modules/profiles/apps/vicinae.nix`, HM): `openrouter-api-key`, only if that attribute exists.

## Procedure: add a secret

1. Choose the wiring form. Do not add a new form without a reason.
2. Set the value: `<cmd> | just secret-set <slash/path>`. The recipe refuses a terminal on stdin. For single-line values, pipe through `tr -d '\n'` first. Or edit with `sops secrets/secrets.yaml`. For a `mini/**` key, use `mini secret-set <path>`. `just secret-set` refuses `mini/**` paths.
3. Declare the secret in the consuming module.
4. Add a row to `secrets/SCHEMA.md` with path, source, consumer, and runtime host.
5. If recipients changed, run `sops updatekeys secrets/secrets.yaml`.

## Just recipes

- `secret-set <path>`: set one key from stdin, no editor.
- `setup-age-editor`: create the editor key.
- `bootstrap-sops-host-key`: first install only, host path must be empty.
- `bootstrap-sops-host-key-from-editor`: temporary copy of the editor key as host key. Rotate before production.
- `rotate-sops-host-key`: back up, generate a new host key, print the pubkey. Update `.sops.yaml` and `updatekeys` before switch.
- `verify-sops-host-key <anchor>`: compare host pubkey with the anchor. Fails if host key equals editor key.
- `sync-media-secrets-to-pass`: push `mini/media/**` from the mini-nix secrets file to Proton Pass. `MINI_SOPS_FILE` overrides the path.

Caya credentials use 1Password directly through `op`; do not add a SOPS-to-1Password sync path or a caya SOPS recipient.

## Safety rules

- Never print secret values in terminal output.
- Never commit plaintext `secrets.yaml` or `.flake-host` (`.flake-host` is gitignored).
- Do not weaken permissions to make a service start. Fix ownership, mode, or key placement.

## Checks

- Make sure that the schema row, the YAML key, and the Nix `key`/attribute agree.
- Make sure that a template consumer declares every placeholder it uses.
- For host runtime key changes, use `just verify-sops-host-key <hostKey>`.
