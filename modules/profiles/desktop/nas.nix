# Unraid's `data`, `Stuff`, and `Music` shares over NFS, for Nautilus on the
# desktop hosts. The mounts use the tailnet name, so the laptop also reaches
# them away from home. Unraid exports the shares to these hosts' tailnet
# addresses with all_squash, so every write lands as nobody:users (99:100),
# like mini's. A share mounts on first access and unmounts after 10 idle
# minutes. `soft` lets a file manager get an error instead of hanging when
# Unraid is offline. Nautilus lists an idle automount nowhere, so each share is
# a GTK bookmark; opening one triggers the mount.
{
  config,
  dotfilesLib,
  lib,
  ...
}:
let
  cfg = config.dotfiles.profiles.desktop;
  inherit (dotfilesLib.lanHosts) unraid;
  mkShare = device: {
    inherit device;
    fsType = "nfs";
    options = [
      "nfsvers=4.2"
      "noauto"
      "x-systemd.automount"
      "x-systemd.idle-timeout=10min"
      "x-systemd.mount-timeout=15s"
      "_netdev"
      "soft"
      "timeo=100"
      "retrans=3"
    ];
  };
  share = name: mkShare "${unraid.tailnet}:${unraid.shareRoot}/${name}";
in
{
  config = lib.mkIf cfg.enable {
    fileSystems = {
      "/mnt/unraid/data" = share "data";
      "/mnt/unraid/Stuff" = share "Stuff";
      # Music is an exclusive share on the cache pool, not under /mnt/user.
      # Unraid exports it to mini only by default; add this host's tailnet
      # address to the Music NFS export before the bookmark can mount.
      "/mnt/unraid/Music" = mkShare "${unraid.tailnet}:/mnt/cache/Music";
    };

    # Nautilus writes this file itself, so append instead of managing it.
    home-manager.sharedModules = [
      (
        { lib, ... }:
        {
          home.activation.unraidBookmarks = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            f="$HOME/.config/gtk-3.0/bookmarks"
            mkdir -p "$(dirname "$f")"
            touch "$f"
            for b in "file:///mnt/unraid/data Unraid data" "file:///mnt/unraid/Stuff Unraid Stuff" "file:///mnt/unraid/Music Unraid Music"; do
              grep -qxF "$b" "$f" || printf '%s\n' "$b" >>"$f"
            done
          '';
        }
      )
    ];
  };
}
