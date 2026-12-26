# Caya — operations

Single reference for the `caya` host (MacBook, aarch64-darwin, work laptop).

**Scope:** only what is not readable from the flake. `hosts/caya/**` and the module tree answer every "what is configured" question. When the two disagree, the flake wins. Fix this file.

Nothing connects into caya (`sshAddress = null` in `hosts/caya/host.nix`). Do every step on caya itself, in a normal terminal. The login shell is nushell.

---

## 1. Darwin workflows

caya is an `aarch64-darwin` host with the user `jonashippauf` (`caya-jonas` in `data/users/users.nix`). `hosts/caya/profiles.nix` turns on the `work`, `devenv`, `devgui`, and `apps` profiles. Homebrew policy and taps live in `modules/darwin/homebrew.nix`; profile Darwin leaves such as `modules/profiles/work/darwin/default.nix`, `modules/profiles/apps/darwin.nix`, and `modules/profiles/fonts/darwin.nix` add their own casks and brews. `hosts/caya/host.nix` sets host policy facts (`use1Password`, `openRouter`, `agentsviewLocal`, `zenProfile`) so shared modules do not infer caya behaviour from `isDarwin`.

### Add a Homebrew cask or tap

1. Add the cask to `homebrew.casks` in the owning profile's Darwin leaf, for example `modules/profiles/work/darwin/default.nix` for work tools or `modules/profiles/apps/darwin.nix` for general apps. A cask from a third-party tap takes the full name, for example `ardia-browser/tap/ardia`.
2. For a new tap, add a `type = "fetch"` pin in `.tack/pins.toml`, as `homebrew-ardia-tap` does. Then add the input to `nix-homebrew.taps` in `modules/darwin/homebrew.nix`. `homebrew.taps` takes its names from that list.
3. Also add a third-party tap to `nix-homebrew.trust.taps` in the same file, for example `ardia-browser/tap`. Homebrew 6.0 and later does not load casks from a tap that it does not trust.
4. To set the macOS defaults of the app, add a file to the owning profile's Darwin leaf (for example `modules/profiles/apps/darwin/brew-casks/`) and import it in its `default.nix`.

The activation uses `cleanup = "uninstall"`. If you remove a cask from the list, the next switch uninstalls it.

### Homebrew version pin

`nix-homebrew` pins its own Homebrew release. If a cask needs a newer brew than that pin, override `nix-homebrew.package` in `modules/darwin/homebrew.nix` with an expiry guard from `lib/expiry.nix`. Remove the override when `nix-homebrew` pins a new enough brew.

### Environment variables for GUI apps

An app that starts from Finder, the Dock or Spotlight does not see shell exports. To give a GUI app a variable, add it to `launchd.user.envVariables`. The `xdg-env` launch agent in `modules/darwin/default.nix` runs `launchctl setenv` for each entry at every login.

### Nix daemon configuration

Determinate Nix owns `/etc/nix/nix.conf`, so `nix.settings` has no effect on caya. Put the daemon configuration in `determinateNix.customSettings` in `modules/darwin/nix.nix`. Determinate writes it to `/etc/nix/nix.custom.conf`. The binary caches come from the entries in `lib/nix-caches.nix` that have `darwin = true`. Do not set `nix.enable = true`.

### Credentials

All caya credentials live in the 1Password `Employee` vault and are accessed with the `op` CLI. The work profile installs `1password` and `1password-cli`. `nono` profiles reference `op://Employee/<item>/credential` (for example `context7_api_key` and `github_token`); sign in with `op signin` or unlock the desktop app integration when needed. Caya is not a SOPS recipient and has no SOPS age key or session-env module. OpenRouter is NixOS-only and must not be added to caya. See [the caya secret migration handoff](./caya-secret-migration-handoff.md) for the migration checklist and cleanup steps.

### Quit apps before a switch

On caya, `just switch` runs `scripts/shell/quit-apps.bash` after the build and before the activation. The script asks each open app to quit, as Cmd+Q does. It never forces an app to quit. Terminals, Finder and menu bar apps stay open. `just switch-fast` does not run this step. To see the list of apps first, run `just quit-apps --dry-run`.

## 2. What caya does not get

- **No agent session push.** `modules/profiles/devenv/agents/session-push.nix` is Linux only, and work sessions stay off mini (D1). caya has no `agentPushKey`.
