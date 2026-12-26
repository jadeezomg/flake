# Profiles (`dotfiles.profiles`)

All profile content lives in one tree: [`modules/profiles/`](../modules/profiles/). The tree is its own index — `dotfiles.profiles.<name>` is implemented by `modules/profiles/<name>.nix` (or `<name>/`):

- **Options, defaults, and server-class assertions** are declared centrally in [`modules/profiles/default.nix`](../modules/profiles/default.nix).
- **Per-host toggles** live in `hosts/<name>/profiles.nix`.
- **Platform differences** are handled inside each profile: package lists use `linuxPackages` / `darwinPackages` in `mkProfile`; option namespaces that only exist on one platform live in platform leaves imported conditionally (`desktop/`, `gaming.nix`, `integrations.nix`, `hardware/`, `apps/media.nix` are Linux-only; `work/darwin/`, `devenv/mise-darwin.nix`, and `devgui/agents/darwin.nix` are Darwin-only; `minimal/linux/` is the Linux HM baseline). Shared modules branch with `isDarwin` where behavior differs. Darwin platform policy lives in `modules/darwin/`; `modules/darwin/homebrew.nix` owns nix-homebrew and global Homebrew settings.
- **Home Manager halves** live inside each feature folder as `home.nix`/HM modules, pushed via `home-manager.sharedModules` when the profile is enabled (no `osConfig` profile _gates_ — modules may still read system _values_ via `osConfig`, e.g. the login-manager choice; `home/` no longer exists). The unconditional base — sops + stylix HM modules and the `dotfiles.flakeRoot` option (`lib/home/dotfiles.nix`) — is wired in `parts/hosts.nix`.

**Hardware traits** ((`dotfiles.hardware.*`: wireless (wifi+BT combo), `gpu` enum incl. intel, `cpu.zen4`/`cpu.x3d`)) describe what a machine _is_ — declared next to the profile options, implemented in `modules/profiles/hardware/`, set per host in `hosts/<name>/profiles.nix`.

Each profile is one `enable` flag, except `llm`, which has `llm.tools.enable` and `llm.serve.enable`. The category files under `apps/`, `devenv/`, and `devgui/` read the parent flag; only `devenv.languages.<name>.enable` (per language) and `apps.notes.enable` have their own toggles. `fonts.full`, `theme.gui`, `theme.variant`, `desktop.shell`, and `desktop.loginManager` are the remaining per-host knobs.
