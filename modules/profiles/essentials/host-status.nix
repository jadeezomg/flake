# Keep cache cadence with cache paths so readers and schedulers move together.
{
  dotfilesLib,
  host,
  lib,
  pkgs,
  ...
}:
let
  openRouterEnabled = host.openRouter or false;
  helpers = dotfilesLib.hostStatus { inherit pkgs host; };
  inherit (helpers)
    hostStatus
    credentialCacheSources
    openrouterRefresh
    claudeRefresh
    ;
  refreshers = {
    openrouter = openrouterRefresh;
    claude = claudeRefresh;
  };
  cacheSources = lib.mapAttrs (
    name: source:
    source
    // {
      refresher = refreshers.${name};
    }
  ) credentialCacheSources;

  mkLinuxTimer = name: source: {
    "host-status-${name}" = {
      Unit.Description = "Refresh ${name} cache for host-status";
      Service = {
        Type = "oneshot";
        ExecStart = "${source.refresher}/bin/${source.refresherName}";
      };
    };
  };

  mkLinuxTimerUnit = name: source: {
    "host-status-${name}" = {
      Unit.Description = "Periodic ${name} cache refresh";
      Timer = {
        OnBootSec = "30s";
        OnUnitActiveSec = "${toString source.intervalSec}s";
        Unit = "host-status-${name}.service";
      };
      Install.WantedBy = [ "timers.target" ];
    };
  };

  mkDarwinAgent = source: {
    enable = true;
    config = {
      ProgramArguments = [ "${source.refresher}/bin/${source.refresherName}" ];
      StartInterval = source.intervalSec;
      RunAtLoad = true;
      KeepAlive = false;
    };
  };
in
{
  home.packages = [ hostStatus ];

  systemd.user.services = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
    lib.mapAttrs' (
      name: source:
      lib.nameValuePair "host-status-${name}" (mkLinuxTimer name source)."host-status-${name}"
    ) cacheSources
  );

  systemd.user.timers = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
    lib.mapAttrs' (
      name: source:
      lib.nameValuePair "host-status-${name}" (mkLinuxTimerUnit name source)."host-status-${name}"
    ) cacheSources
  );

  # OpenRouter is NixOS-only; hosts without host.openRouter skip its refresher.
  launchd.agents = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
    lib.mapAttrs' (name: source: lib.nameValuePair "host-status-${name}" (mkDarwinAgent source)) (
      lib.filterAttrs (name: _: name != "openrouter" || openRouterEnabled) cacheSources
    )
  );
}
