{ lib, pkgs, ... }:
let
  # home-manager's programs.navi module only supports bash/zsh.
  # For nushell we source the widget output directly so Ctrl-G opens navi.
  naviNushellWidget = pkgs.runCommand "navi-widget.nu" { } ''
    ${pkgs.navi}/bin/navi widget nushell > $out
  '';

  # broot 1.61's generated nushell function declares a `--help` flag. nu 0.117
  # reserves `--help` for every command, so the file is a parse error and nu
  # starts with no config at all. broot 1.62 removes the flag from the
  # generator, which makes these filters no-ops. home-manager's own integration
  # is disabled below because it sources the unpatched output.
  brNushell = pkgs.runCommand "br.nushell" { } ''
    ${lib.getExe pkgs.broot} --print-shell-function nushell \
      | sed -e 's/export def --env main/export def --env br/' \
            -e '/^    --help /d' \
            -e '/^    if $help /d' > $out
  '';
in
{
  programs = {
    btop = {
      enable = true;
      settings = {
        theme_background = false;
      };
    };

    broot = {
      enable = true;
      enableNushellIntegration = false;
    };

    zoxide = {
      enable = true;
      enableNushellIntegration = true;
    };

    navi = {
      enable = true;
      enableBashIntegration = true;
    };

    nushell.extraConfig = ''
      source ${naviNushellWidget}
      source ${brNushell}
    '';

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
  };
}
