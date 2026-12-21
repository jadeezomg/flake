# Keep Noctalia's idle lock, screen-off, and lock-and-suspend behaviors off while
# a World of Warcraft client runs.
#
# `systemd-inhibit --what=idle:sleep --mode=block` sets logind's BlockInhibited
# to include `idle`. Noctalia's screensaver service treats a logind `idle`
# block as an external idle inhibitor and stops its idle behaviors; logind
# itself blocks idle actions and sleep (suspend/hibernate) meanwhile. One
# inhibitor process is held for as long as any Wow.exe process exists.
{
  lib,
  pkgs,
  ...
}:
let
  wowIdleInhibit = pkgs.writeShellApplication {
    name = "wow-idle-inhibit";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.procps
      pkgs.systemd
    ];
    text = ''
      # Hold the inhibitor while any Wow.exe process runs.
      if [[ ''${1:-} == hold ]]; then
        while pgrep -u "$(id -u)" -x 'Wow.exe' >/dev/null; do
          sleep 5
        done
        exit 0
      fi

      while true; do
        until pgrep -u "$(id -u)" -x 'Wow.exe' >/dev/null; do
          sleep 5
        done
        systemd-inhibit \
          --what=idle:sleep \
          --mode=block \
          --who="World of Warcraft" \
          --why="World of Warcraft is running" \
          "$0" hold
      done
    '';
  };
in
{
  systemd.user.services.wow-idle-inhibit = {
    Unit = {
      Description = "Keep idle timers off while World of Warcraft runs";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = lib.getExe wowIdleInhibit;
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };
}
