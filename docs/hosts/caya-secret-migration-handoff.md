# Caya secret migration handoff

This handoff transfers the `caya` host from SOPS (the encrypted secret store) to 1Password only. Caya is the work MacBook (`aarch64-darwin`, user `jonashippauf`). OpenRouter is NixOS-only. Caya must not receive the OpenRouter key.

**Status:** completed historical handoff. The migration changes are committed; use this as reference for the caya 1Password-only setup.

## Current state

Caya host policy in `hosts/caya/host.nix`:

| Field             | Value    | Meaning                                                |
| ----------------- | -------- | ------------------------------------------------------ |
| `use1Password`    | `true`   | Nono credentials use `op://Employee/<item>/credential` |
| `openRouter`      | `false`  | OpenRouter is NixOS-only                               |
| `agentsviewLocal` | `true`   | Caya keeps agent sessions on localhost                 |
| `zenProfile`      | `"caya"` | Caya uses the `caya` Zen profile                       |

NixOS hosts inherit `openRouter = true` from `hosts/lib.nix`. Caya sets it to `false`.

The flake now does these things:

- It does not load `sops-nix` on Darwin. `parts/hosts.nix` imports the SOPS Home Manager module only on NixOS and does not load `sops-nix.darwinModules.sops`.
- It moved `security.nix`, `sops-session-env.nix`, and `sops-keyring.nix` into `modules/profiles/minimal/linux/`. These modules run only on NixOS.
- It removed the caya SOPS recipient from `.sops.yaml` and rekeyed `secrets/secrets.yaml` with `sops updatekeys`. The file remains encrypted for `editor`, `framework`, `desktop`, and `mini`.
- It removed `just sync-1password`, `just setup-age-darwin`, and `scripts/shell/sync-1password.bash`.
- It gates the nono OpenRouter credential and service on `host.openRouter`. The caya `claude-flake` and `omp-flake` profiles keep only `context7` and `github` credentials.
- It hides the OpenRouter row in fastfetch and skips the OpenRouter `host-status` refresher and launchd agent when `host.openRouter` is `false`.
- It keeps `openrouter_api_key` in `secrets/secrets.yaml` for NixOS hosts only.
- It updates `docs/hosts/caya.md`, `docs/secrets/sops-age-keys.md`, `docs/secrets/per-host-and-pass-plan.md`, `secrets/SCHEMA.md`, and the `secrets-structure` skill.

The caya `work` profile installs the `1password` and `1password-cli` Homebrew casks. The `op` command comes from `1password-cli`.

## 1Password mapping

All caya credentials must live in the 1Password `Employee` vault and be accessed with the `op` CLI. The nono sandbox runner reads the `op://` references directly. Shell commands and GUI tools use `op read`, `op run`, or `op inject` when they need a value. The flake does not export SOPS secrets into caya shells or GUI applications anymore.

Make sure the following items exist before the switch. The old `sync-1password` script created only `context7_api_key` and `github_token`. It copied the SOPS `context7-api-key` value into `context7_api_key` and copied the SOPS `agent-pat` value into `github_token`.

| Former SOPS key      | Old caya use                                  | 1Password action                                                                                                                                                                                      |
| -------------------- | --------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `context7_api_key`   | Nono `context7` broker and `ctx7` CLI         | Make sure the `Employee` item `context7_api_key` has field `credential` with the Context7 key. Nono uses `op://Employee/context7_api_key/credential`. For a shell command, use `op read` or `op run`. |
| `agent_pat`          | Nono `github` broker                          | Make sure the `Employee` item `github_token` has field `credential` with the agent GitHub token. Nono uses `op://Employee/github_token/credential`.                                                   |
| `github_token`       | `NIX_CONFIG` access-tokens for flake fetching | The old sync script did not copy this key. If caya still needs it, create a separate 1Password item and read it with `op read` or `op run` when you run Nix.                                          |
| `openrouter_api_key` | OpenRouter broker and `OPENROUTER_API_KEY`    | Do not create this item for caya. If an `openrouter_api_key` item already exists in `Employee`, remove it or move it to a vault that caya cannot open. OpenRouter is NixOS-only.                      |
| `inception_api_key`  | `INCEPTION_API_KEY`                           | Create an `Employee` item only if caya needs the key. Read it with `op read` or `op run` when needed.                                                                                                 |
| `hf_token`           | `HF_TOKEN` and `HUGGING_FACE_HUB_TOKEN`       | Create an `Employee` item only if caya needs Hugging Face access. Read it with `op read` or `op run`.                                                                                                 |
| `kagi/api_key`       | `KAGI_API_KEY` and `~/.kagi.toml`             | Create an `Employee` item only if caya needs Kagi. Use `op read`, `op run`, or `op inject` for the Kagi configuration. Caya no longer gets a SOPS-generated `~/.kagi.toml`.                           |
| `kagi/session_token` | `KAGI_SESSION_TOKEN` and `~/.kagi.toml`       | Create an `Employee` item only if caya needs Kagi. Use `op read`, `op run`, or `op inject`.                                                                                                           |

Never print a secret value in a terminal. Redirect commands that read secrets to `/dev/null` when you only need to test access.

## Steps on caya

### 1. Prepare 1Password before the switch

1. Sign in to the 1Password CLI on caya. Run `op signin`, or unlock the 1Password desktop app and enable its CLI integration.
2. Run `op whoami` and make sure that it succeeds.
3. List the item titles in the `Employee` vault. Run `op item list --vault Employee`. Make sure that `context7_api_key` and `github_token` exist.
4. Test read access without printing the values. Run these commands and make sure that they exit with status 0:

```sh
op read 'op://Employee/context7_api_key/credential' >/dev/null
op read 'op://Employee/github_token/credential' >/dev/null
```

5. Make sure that `openrouter_api_key` is not available in the `Employee` vault. Remove it or move it to a vault that caya cannot open if it exists.
6. Create the optional 1Password items for any other keys that caya needs. Use the item titles and environment names from the mapping table.

### 2. Pull and switch caya

1. Commit and push the flake changes from the editing machine.
2. On caya, pull the commit in the flake checkout.
3. On caya, run `just switch`.
4. The switch applies these changes:
   - It stops loading `sops-nix` on caya.
   - It writes nono profiles in `~/.config/nono/profiles/` with only `context7` and `github` credential references.
   - It removes the SOPS session-env launch agent.
   - It stops creating the OpenRouter `host-status` agent and fastfetch row.

### 3. Clear old SOPS state

Existing shells and GUI apps keep the old environment variables until you restart them.

1. Log out of caya and log in again, or reboot caya.
2. Make sure that the old SOPS launch agent is gone. Run `launchctl list | grep org.nix-community.home.sops-session-env`. If the command prints a line, the old agent is still loaded. Run `launchctl bootout "gui/$(id -u)/org.nix-community.home.sops-session-env" 2>/dev/null || true` before you continue.
3. Make sure that the old environment variables are empty. This loop prints only variable names and does not print values:

```sh
for v in OPENROUTER_API_KEY CONTEXT7_API_KEY AGENT_PAT HF_TOKEN HUGGING_FACE_HUB_TOKEN KAGI_API_KEY KAGI_SESSION_TOKEN INCEPTION_API_KEY NIX_CONFIG; do
  if [ -n "$(launchctl getenv "$v")" ]; then echo "$v is still set"; fi
done
```

4. After the 1Password checks pass, remove the old SOPS files and key. These paths are from the old Home Manager SOPS setup:

```sh
rm -rf "$HOME/.config/sops-nix/secrets" "$HOME/.config/sops-secrets"
rm -f "$HOME/.config/context7/api-key" "$HOME/.kagi_api_key" "$HOME/.kagi_session_token" "$HOME/.kagi.toml"
rm -f "$HOME/Library/LaunchAgents/org.nix-community.home.sops-session-env.plist"
```

Make sure that you do not delete a file that you now manage through another path. For example, keep a `~/.kagi.toml` that you create with `op inject`.

5. Handle the old age key at `$HOME/.config/sops/age/keys.txt`. Run `age-keygen -y "$HOME/.config/sops/age/keys.txt"` to print only its public key.
   - If the public key matches the old `&caya` recipient (`age1yrt6l02984f5gemerpzlf5v4ymakdmf45qhu3ecy2qtjwuzn43tqh755nz`), remove the key. Caya is no longer a SOPS recipient.
   - If the file is the shared editor key, move it to 1Password or to another editing machine before you remove it from caya. Caya no longer needs a SOPS key for runtime secrets.

Keep a secure backup of the old key until the verification steps pass.

### 4. Make sure that the migration works

1. Run `op whoami` and make sure that it succeeds.
2. Run `agent doctor` and make sure that the 1Password sign-in check and the `context7` and `github` credential checks pass.
3. Make sure that the nono profiles have only `context7` and `github` credentials. Run:

```sh
for p in claude-flake omp-flake; do
  jq '.network.custom_credentials | keys' "$HOME/.config/nono/profiles/$p.json"
  jq '.network.credentials' "$HOME/.config/nono/profiles/$p.json"
done
```

For each profile, the first command must print `context7` and `github` only. Neither command must print `openrouter`.

4. Make sure that caya has no SOPS launch agent and no OpenRouter launch agent. Run:

```sh
launchctl list | grep -E 'org.nix-community.home.sops-session-env|host-status-openrouter'
```

The command must find no match.

5. Make sure that the OpenRouter environment variable is empty. Run `test -z "$(launchctl getenv OPENROUTER_API_KEY)"` and make sure that it exits with status 0.
6. Run `just switch` on caya again and make sure that it succeeds. Test the nono agent profiles with `agent status` or a short agent command.

## Rollback and notes

- If a required 1Password item is missing or `op` is locked, fix 1Password before you delete the old SOPS files. The nono broker cannot read an `op://` reference until `op` can read the item.
- The old git commit still contains the old SOPS setup and the old encrypted secrets file. Keep the old caya runtime key backup until the verification passes. After verification, caya does not need a SOPS key.
- NixOS hosts continue to use SOPS and `modules/profiles/minimal/linux/sops-session-env.nix`. `openrouter_api_key` stays in `secrets/secrets.yaml` for NixOS hosts only.
- Do not add a caya SOPS recipient back to `.sops.yaml`. Do not add caya credentials to `secrets/secrets.yaml`. Do not add OpenRouter to caya.
- Related files: `hosts/caya/host.nix`, `hosts/lib.nix`, `lib/nono-profiles.nix`, `lib/host-status.nix`, `parts/hosts.nix`, `modules/profiles/minimal/linux/security.nix`, `modules/profiles/minimal/linux/sops-session-env.nix`, `.sops.yaml`, `secrets/secrets.yaml`, `secrets/SCHEMA.md`, `docs/hosts/caya.md`, and `docs/secrets/sops-age-keys.md`.
