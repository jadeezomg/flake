---

name: module-structure
description: Apply this flake's module/profile organization rules. Use when adding or reorganizing files under modules/profiles, splitting mixed app config, deciding between default.nix, app.nix, and app/default.nix, or moving Home Manager settings.
---

# Module Structure

## Scope

Use this skill for `modules/**`, mainly `modules/profiles/**`. For hosts, packages, lib, scripts, and docs, use `flake-structure`.

## Module tree

- `modules/shared/`: options that exist on both NixOS and darwin (environment, security, shells).
- `modules/nixos/`: Linux platform baseline (boot, gc, networking, sops, users, virtualization).
- `modules/darwin/`: darwin platform baseline. `nix.settings` is inert on darwin. Put daemon settings in `modules/darwin/nix.nix` through `determinateNix.customSettings`. Do not re-enable `nix.enable`. `homebrew.nix` owns the nix-homebrew bootstrap and global `homebrew` enable, activation, and taps; profile Darwin leaves only add their own brews and casks.
- `modules/profiles/`: the `dotfiles.profiles.*` and `dotfiles.hardware.*` feature layer. Hosts import all three trees from `hosts/<name>/default.nix`.

## Special args

`parts/hosts.nix` passes these. Do not add climbing imports to get them.

- System modules (NixOS and darwin): `inputs`, `hostData`, `dotfilesLib`, `host`, `hostKey`, `user`, `isDarwin`, `pkgs-stable`, `pkgs-small`. NixOS also gets `system`. Darwin does not.
- HM modules: `inputs`, `hostData`, `dotfilesLib`, `host`, `hostKey`, `isDarwin`, `pkgs`, `pkgs-stable`, `pkgs-small`. HM does not get `user` or `system`. HM reads system profile flags through `osConfig`.
- `pkgs-small` is for a package that is newer on `nixos-unstable-small`. No module uses it today.
- Platform gates: use `isDarwin` where a module receives it; never re-derive it from `host.system`. Use `pkgs.stdenv.hostPlatform.isDarwin` in HM or lib helpers that only receive `pkgs`. Package-only differences use `linuxPackages` / `darwinPackages` in `mkProfile`. Import or push Darwin-only leaves only when `isDarwin` (for example `lib.optionals isDarwin [ ./agentsview.nix ]`).
- Host policy facts that are not implied by the OS live in `hosts/<name>/host.nix` and are read with a default (for example `use1Password`, `openRouter`, `agentsviewLocal`, `zenProfile`). Do not use `isDarwin` as a proxy for a host role such as caya or work.
- Put Linux-only HM leaves in `modules/profiles/<name>/linux/` when the profile has a shared HM baseline (see `minimal/linux/` for `nix-client.nix`, `sops-keyring.nix`, and the Linux shell aliases).
- `hostKey` is `desktop`, `framework`, `caya`, or `mini`. `host` is the record from `hosts/hosts.nix`. `hostData` is the full registry.
- `dotfilesLib` is `lib/default.nix`. It exports `palette`, `paletteVariants`, `mkThemeBase16`, `themeFonts`, `themeWallpapersDir`, `noctaliaSettingsToml`, `shellEnvData`, `shellPaths`, `minimalPackages`, `nixCaches`, `sshDestinations`, `lanHosts`, `hostFacts`, `users`, `hostStatus`, `nonoProfiles`, `nixExperimentalFeatures`, `expiry`, `mkProfile`, `agentsDataDir`, `agentSessionSources`, `agentDataFiles`, and `sopsFile`. Functions are unapplied. MCP registration lives in `~/git/flake-agents/profiles/<profile>/mcp.yaml` and syncs through `modules/profiles/devenv/agents/skillshare.nix`, not in `dotfilesLib`.

## Options

- Declare every `dotfiles.profiles.*` and `dotfiles.hardware.*` option in `modules/profiles/default.nix`. Set them per host in `hosts/<name>/profiles.nix`.
- Use `enableOn` for default-on profiles (minimal, essentials, fonts, theme, desktop, integrations). Use `mkEnableOption` for opt-in profiles (apps, devenv, devgui, llm, gaming, work, server).
- One `enable` flag per profile. The category files under `apps/`, `devenv/`, and `devgui/` read the parent flag. Do not add a sub-flag unless a host needs to vary it. The sub-options that exist today: `devenv.languages.<name>`, `apps.notes`, `fonts.full`, `theme.gui`, `theme.variant`, `desktop.shell`, `desktop.loginManager`, and the `llm.*` tree.
- `modules/profiles/server.nix` sets `desktop`, `integrations`, `fonts.full`, and `theme.gui` to `mkDefault false` when `host.hostClass == "server"`. A server host does not repeat those lines in its `profiles.nix`.
- Declare options unconditionally. Gate Linux-only leaves at import level with `lib.optionals (!isDarwin) [ ... ]`, as in `modules/profiles/default.nix` and `apps/default.nix`. Do not use `mkIf` for this. The option namespaces do not exist on darwin.
- Profiles say what a machine is for. `dotfiles.hardware` traits say what a machine is: `wireless.enable`, `gpu` (`nvidia`, `amd`, `intel`, `none`), `cpu.zen4.enable`, `cpu.x3d.enable`. The leaves live in `modules/profiles/hardware/`.
- `modules/profiles/default.nix` asserts that a `hostClass = "server"` host does not enable a GUI profile. When you add a GUI profile, add its option path to the `guiProfiles` list there.
- `devenv.languages` is `attrsOf submodule`. Each language is `modules/profiles/devenv/languages/<name>.nix`. `languages/names.nix` reads the folder, so a new file is a new language. No list to update.

## Profile shape

- A leaf that only installs packages and pushes HM modules uses `dotfilesLib.mkProfile` (`lib/profile.nix`): `{ dotfilesLib, ... }@args: dotfilesLib.mkProfile { path = [ "devenv" ]; packages = pkgs: [ ... ]; hm = [ ... ]; } args`. `linuxPackages` and `darwinPackages` replace `lib.optionals (!isDarwin)` on package lists. `extra` takes other config under the same gate. `imports` passes through. Apply it to `args`; do not put the result in `imports`, that changes the definition order of `environment.systemPackages`.
- A leaf with real logic (conditions on other options, assertions, services) keeps the plain `config = lib.mkIf cfg.enable { ... }` shape.
- A profile folder's `default.nix` is the index and the shared baseline.
- Keep package-only groups in the profile `default.nix`.
- When an app has config, give it its own named module. That module owns install and config.
- Do not split system and HM config to preserve a `home.nix`. Inject HM config with `home-manager.sharedModules` from the system module.
- Put pure data in a `data/` folder beside the module, for example `minimal/shells/core/data/aliases.nix`.

## File vs folder

Three patterns exist. Pick the smallest that fits.

- `app.nix`: one file holds install and config.
- `app/default.nix`: the app needs helpers or generated files beside it, for example `notes/typora/theme.nix` or `browsers/zen/settings.nix`.
- `app.nix` plus a sibling `app/` folder: the leaf is the entry point and pulls the folder in. Examples: `editors/helix.nix` imports `helix/`; `apps/media.nix` pushes `media/home.nix` through `sharedModules`; `desktop/niri-hm.nix` symlinks `niri/*.kdl`; `devgui/ides/zed/settings.nix` folds `settings/*.nix`.

`app/home.nix` is the HM half of a system leaf `app.nix`. That is the one sanctioned `home.nix`. Do not leave a generic `home.nix` without a system owner.

Keep helpers that belong to one app inside that app's folder. A greeter belongs to its shell: `desktop/dms/greeter-acl.nix`, `desktop/noctalia/greeter.nix`. These are system modules; `desktop/default.nix` imports them directly, because the shell folder's `default.nix` is HM. DMS helpers such as `desktop/dms/dankcalendar.nix` also live in `dms/`. `desktop/gnome/home.nix` is the HM half of `gnome/` (GDM plus `dconf.nix`): it holds the shell session units, and `desktop/default.nix` pushes it for every login manager except dms-greeter.

## Imports and policy

- Never climb out of a feature folder with `../` imports. `just lint` rejects only `import ../../..` (three levels) under `modules/`. The policy covers every climb, not only the ones the lint finds.
- Pure shared data comes from `dotfilesLib`. HM helpers come from `config.lib.dotfiles`.
- A file that no `default.nix` imports is ignored.
- Cross-cutting policy lives with the policy domain, not with the app it names.
  - MIME defaults: `modules/profiles/desktop/mime.nix` (see `xdg-default-apps`).
  - Yazi openers: `modules/profiles/essentials/utils/yazi/default.nix`.
  - Palette: `lib/theme-palette.nix` and its variants. Home Manager modules read `config.dotfiles.theme.palette`.

## Live symlinks

For app config that stays writable by the app, expose an out-of-store HM symlink.

- Use `config.dotfiles.flakeRoot` for repo paths. Never hardcode `/home/...`.
- Helpers on `config.lib.dotfiles` (from `lib/home/live-xdg-symlinks.nix`): `mkLiveSymlink target`, `xdgConfigDirSymlinks { readDirPath, liveDirAbs, relPrefix, exclude }`, `xdgConfigDirSymlinksPred { readDirPath, liveDirAbs, relPrefix, predicate }`, and `liveFlakeRoot homeDirectory`.
- Use the bulk helpers for whole config folders. See `desktop/dms/default.nix` and `desktop/niri-hm.nix`.
- Do not use live symlinks for secrets, databases, logs, caches, or generated state.
- Test DMS and niri links with `just symlink-check`. Use `just symlink-check-dms` for the strict DMS settings check.

## Refactor rule

- Improve structure only in folders that you already touch.
- Do not start broad reorganizations unless the user asks.
- Move imports in one cutover. Leave no orphan helper or generic `home.nix`.

## Checks

1. Run `just fmt`.
2. Run `git add` on changed Nix files before Nix eval or build.
3. Eval the option or package that the move affects.
4. Ask the user to run the build for HM or system changes. Do not run it yourself.
