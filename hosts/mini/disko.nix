{ ... }:
{
  disko.devices.disk = {
    system = {
      type = "disk";
      # 238.5 GB LENSE20256GMSP34MEAT2TA (serial 1153532505619), the / root disk.
      device = "/dev/disk/by-id/nvme-LENSE20256GMSP34MEAT2TA_1153532505619";
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            priority = 1;
            size = "1G";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [ "umask=0077" ];
            };
          };
          root = {
            size = "100%";
            content = {
              type = "btrfs";
              extraArgs = [
                "-L"
                "nixos-system"
                "-f"
              ];
              subvolumes = {
                "@root" = {
                  mountpoint = "/";
                  mountOptions = [
                    "compress=zstd:3"
                    "noatime"
                    "discard=async"
                  ];
                };
                "@nix" = {
                  mountpoint = "/nix";
                  mountOptions = [
                    "compress=zstd:3"
                    "noatime"
                    "discard=async"
                  ];
                };
                "@home" = {
                  mountpoint = "/home";
                  mountOptions = [
                    "compress=zstd:3"
                    "noatime"
                    "discard=async"
                  ];
                };
                "@var-log" = {
                  mountpoint = "/var/log";
                  mountOptions = [
                    "compress=zstd:3"
                    "noatime"
                    "discard=async"
                  ];
                };
                "@snapshots" = {
                  mountpoint = "/.snapshots";
                  mountOptions = [
                    "compress=zstd:3"
                    "noatime"
                    "discard=async"
                  ];
                };
              };
            };
          };
        };
      };
    };

    applications = {
      type = "disk";
      # 1.8 TB WD Blue SN5000 2TB (serial 25301D803030), mounted at /srv.
      device = "/dev/disk/by-id/nvme-WD_Blue_SN5000_2TB_25301D803030";
      content = {
        type = "gpt";
        partitions.srv = {
          size = "100%";
          content = {
            type = "btrfs";
            extraArgs = [
              "-L"
              "application-storage"
              "-f"
            ];
            subvolumes."@srv" = {
              mountpoint = "/srv";
              mountOptions = [
                "compress=zstd:3"
                "noatime"
                "discard=async"
              ];
            };
          };
        };
      };
    };
  };
}
