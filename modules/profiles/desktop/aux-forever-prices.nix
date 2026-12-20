# auxForever hourly price table. The upstream companion is a Windows tray app;
# this native service fetches the same data-branch JSON and writes
# Interface/AddOns/auxForever_AppData while Lightforge or WoW is running.
# WOW_DIR comes from host.wowForeverDir, set by the desktop host.
{
  config,
  host,
  lib,
  pkgs,
  ...
}:
let
  wowDir = host.wowForeverDir or null;
in
lib.mkIf (wowDir != null && config.home.username == host.username) (
  let
    auxForeverPrices = pkgs.writeShellScriptBin "aux-forever-prices" ''
      export WOW_DIR=${lib.escapeShellArg (toString wowDir)}
      exec ${pkgs.python3}/bin/python3 ${./aux-forever-prices.py} "$@"
    '';
  in
  {
    home.packages = [ auxForeverPrices ];

    systemd.user.services.aux-forever-prices = {
      Unit.Description = "Update auxForever companion prices";
      Service = {
        Type = "oneshot";
        ExecCondition = "${pkgs.procps}/bin/pgrep -u %U -x 'lightforge-gui|Wow.exe'";
        ExecStart = "${auxForeverPrices}/bin/aux-forever-prices";
      };
    };

    systemd.user.timers.aux-forever-prices = {
      Unit.Description = "Update auxForever companion prices hourly";
      Timer = {
        OnCalendar = "hourly";
        RandomizedDelaySec = "5m";
      };
      Install.WantedBy = [ "timers.target" ];
    };
  }
)
