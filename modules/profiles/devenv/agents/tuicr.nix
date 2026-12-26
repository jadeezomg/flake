# tuicr git integration (`pkgs.llm-agents.tuicr`, installed by ./default.nix)
# and its local Birds-of-Paradise theme (./tuicr/theme.nix).
#
# tuicr is a standalone review TUI, but since 0.31 it has `--stdin`, which
# reads a unified diff from stdin. So `git diff` opens tuicr through
# `pager.diff`; it still is not a `$LOCAL $REMOTE` difftool. The gh half is the
# `prdiff` alias in ../gh/config.yml.
#
# The `cd ${GIT_PREFIX:-.}` dance undoes git's habit of running `!` aliases from
# the repo root: tuicr resolves `-p` and `-A` against the cwd, so `git review -p
# .` from a subdirectory has to mean that subdirectory.
#
# `--no-update-check` because the flake pins the version; the startup probe is
# a network round trip that can never lead to an upgrade here.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  tuicrTheme = import ./tuicr/theme.nix {
    inherit lib;
    inherit (config.dotfiles.theme) palette;
  };
  toml = pkgs.formats.toml { };
in
{
  xdg.configFile = {
    "tuicr/config.toml".source = toml.generate "tuicr-config.toml" {
      theme = tuicrTheme.name;
    };
    # syntax_theme in the theme TOML resolves relative to the theme file, so
    # the .tmTheme sits beside it in the same directory.
    "tuicr/themes/${tuicrTheme.name}.toml".source =
      toml.generate "tuicr-${tuicrTheme.name}.toml" tuicrTheme.theme;
    "tuicr/themes/${tuicrTheme.name}.tmTheme".text = tuicrTheme.syntaxTheme;
  };

  programs.git.settings = {
    alias = {
      review = ''!f() { cd "''${GIT_PREFIX:-.}" && exec tuicr --no-update-check "$@"; }; f'';
      rv = "!git review";
    };
    pager.diff = "tuicr --no-update-check --stdin";
  };
}
