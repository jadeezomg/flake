[
  {
    tags = [
      "nixos"
      "hardware"
      "inxi"
    ];
    notes = [
      "Installed in hosts/desktop and hosts/framework via modules/nixos."
    ];
    snippets = [
      {
        description = "Full hardware report (inxi, colorized)";
        command = "inxi -F";
      }
      {
        description = "Just CPU info";
        command = "inxi -C";
      }
      {
        description = "Just disk info";
        command = "inxi -D";
      }
      {
        description = "Graphics info";
        command = "inxi -G";
      }
      {
        description = "Network interfaces (show MACs)";
        command = "inxi -Nn";
      }
      {
        description = "PCI devices (GPU, chipset)";
        command = "lspci";
      }
      {
        description = "PCI devices, verbose (kernel driver too)";
        command = "lspci -nnk";
      }
      {
        description = "USB devices";
        command = "lsusb";
      }
      {
        description = "USB devices, tree view";
        command = "lsusb -t";
      }
      {
        description = "Block devices with size + mount";
        command = "lsblk -o NAME,SIZE,TYPE,MOUNTPOINTS,FSTYPE";
      }
    ];
  }
  {
    tags = [
      "nixos"
      "sensors"
    ];
    snippets = [
      {
        description = "Current temperatures + voltages + fans";
        command = "sensors";
      }
      {
        description = "JSON output (pipe to jq)";
        command = "sensors -j | jq";
      }
    ];
  }
  {
    tags = [
      "nixos"
      "smartmontools"
    ];
    snippets = [
      {
        description = "Disk SMART data (needs sudo)";
        command = "sudo smartctl -a <dev>";
        vars = [
          {
            name = "dev";
            generator = "lsblk -dno NAME 2>/dev/null | sed 's|^|/dev/|'";
          }
        ];
      }
      {
        description = "Short SMART self-test (runs in background)";
        command = "sudo smartctl -t short <dev>";
        vars = [
          {
            name = "dev";
            generator = "lsblk -dno NAME 2>/dev/null | sed 's|^|/dev/|'";
          }
        ];
      }
      {
        description = "Health summary only";
        command = "sudo smartctl -H <dev>";
        vars = [
          {
            name = "dev";
            generator = "lsblk -dno NAME 2>/dev/null | sed 's|^|/dev/|'";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "nixos"
      "systemd"
      "services"
    ];
    snippets = [
      {
        description = "List failed services";
        command = "systemctl --failed";
      }
      {
        description = "Status of a unit";
        command = "systemctl status <unit>";
        vars = [
          {
            name = "unit";
            generator = "systemctl list-units --type=service --no-legend 2>/dev/null | awk '{print $1}'";
          }
        ];
      }
      {
        description = "Tail a unit's logs (follow)";
        command = "journalctl -u <unit> -f";
        vars = [
          {
            name = "unit";
            generator = "systemctl list-units --type=service --no-legend 2>/dev/null | awk '{print $1}'";
          }
        ];
      }
      {
        description = "Last boot's logs";
        command = "journalctl -b";
      }
      {
        description = "Errors since last boot";
        command = "journalctl -b -p err";
      }
      {
        description = "User units";
        command = "systemctl --user status";
      }
      {
        description = "Restart a user unit";
        command = "systemctl --user restart <unit>";
        vars = [
          {
            name = "unit";
            generator = "systemctl --user list-units --type=service --no-legend 2>/dev/null | awk '{print $1}'";
          }
        ];
      }
      {
        description = "List enabled timers (cron-like)";
        command = "systemctl list-timers --all";
      }
    ];
  }
  {
    tags = [
      "nixos"
      "niri"
      "wayland"
    ];
    notes = [
      "Niri is the active wayland compositor (desktop + framework)."
    ];
    snippets = [
      {
        description = "Niri IPC: show version";
        command = "niri msg version";
      }
      {
        description = "Niri: list connected outputs (monitors)";
        command = "niri msg outputs";
      }
      {
        description = "Niri: list workspaces";
        command = "niri msg workspaces";
      }
      {
        description = "Niri: list focused window info";
        command = "niri msg focused-window";
      }
      {
        description = "Niri: trigger screen transition";
        command = "niri msg action do-screen-transition --delay-ms <ms>";
        vars = [
          {
            name = "ms";
            generator = "echo \"400;800;1500\" | tr ';' '\\n'";
          }
        ];
      }
      {
        description = "Niri: reload config (picked up automatically on save, but force it)";
        command = "niri msg action load-config-file";
      }
      {
        description = "Display / output profiles (plugged/unplugged detection)";
        command = "autorandr --change";
      }
      {
        description = "Save current display config as a profile";
        command = "autorandr --save <name>";
        vars = [
          { name = "name"; }
        ];
      }
    ];
  }
  {
    tags = [
      "nixos"
      "umbriel"
      "wayland"
    ];
    notes = [
      "Umbriel compositor IPC and config helpers."
    ];
    snippets = [
      {
        description = "Show Umbriel version";
        command = "umbriel --version";
      }
      {
        description = "List connected outputs (monitors)";
        command = "umbriel outputs";
      }
      {
        description = "List workspaces and layouts";
        command = "umbriel workspaces";
      }
      {
        description = "List windows (app id and title)";
        command = "umbriel windows";
      }
      {
        description = "Show focused window";
        command = "umbriel focused-window";
      }
      {
        description = "Show color-management / HDR state";
        command = "umbriel color";
      }
      {
        description = "Validate Umbriel config";
        command = "umbriel config validate";
      }
      {
        description = "Reload Umbriel config";
        command = "umbriel msg config-reload";
      }
      {
        description = "Replace config file (e.g. multibox)";
        command = "umbriel config-replace <path>";
        vars = [
          {
            name = "path";
            generator = "fd -e toml --type f";
          }
        ];
      }
      {
        description = "Toggle workspace overview";
        command = "umbriel msg overview-toggle";
      }
      {
        description = "Toggle keybind cheatsheet";
        command = "umbriel msg cheatsheet-toggle";
      }
      {
        description = "List IPC actions";
        command = "umbriel msg --help";
      }
    ];
  }
  {
    tags = [
      "nixos"
      "podman"
    ];
    notes = [
      "Podman is the container backend (the docker CLI is a Podman dockerCompat shim)."
    ];
    snippets = [
      {
        description = "Running containers";
        command = "podman ps";
      }
      {
        description = "All containers (including stopped)";
        command = "podman ps -a";
      }
      {
        description = "Images";
        command = "podman images";
      }
      {
        description = "Logs of a container (follow)";
        command = "podman logs -f <container>";
        vars = [
          {
            name = "container";
            generator = "podman ps --format '{{.Names}}'";
          }
        ];
      }
      {
        description = "Exec shell in a running container";
        command = "podman exec -it <container> <shell>";
        vars = [
          {
            name = "container";
            generator = "podman ps --format '{{.Names}}'";
          }
          {
            name = "shell";
            generator = "echo \"bash;sh;ash;zsh\" | tr ';' '\\n'";
          }
        ];
      }
      {
        description = "Stop + remove a container";
        command = "podman rm -f <container>";
        vars = [
          {
            name = "container";
            generator = "podman ps --format '{{.Names}}'";
          }
        ];
      }
      {
        description = "Prune unused images/containers/volumes";
        command = "podman system prune -af --volumes";
      }
      {
        description = "Compose: start in background from cwd";
        command = "podman-compose up -d";
      }
      {
        description = "Compose: tail logs";
        command = "podman-compose logs -f";
      }
      {
        description = "Compose: tear down";
        command = "podman-compose down";
      }
    ];
  }
  {
    tags = [
      "nixos"
      "framework"
      "firmware"
    ];
    notes = [
      "Only meaningful on hosts/framework."
    ];
    snippets = [
      {
        description = "Refresh firmware metadata";
        command = "fwupdmgr refresh --force";
      }
      {
        description = "Show available updates";
        command = "fwupdmgr get-updates";
      }
      {
        description = "Apply all available updates";
        command = "fwupdmgr update";
      }
      {
        description = "Show devices fwupd manages";
        command = "fwupdmgr get-devices";
      }
    ];
  }
  {
    tags = [
      "nixos"
      "process"
      "psmisc"
    ];
    notes = [
      "util-linux + psmisc commands."
    ];
    snippets = [
      {
        description = "Find which process owns a file/socket";
        command = "fuser <path>";
        vars = [
          {
            name = "path";
            generator = "fd --type f --max-depth 3";
          }
        ];
      }
      {
        description = "Find what's listening on a TCP port";
        command = "ss -tlpn | rg :<port>";
        vars = [
          { name = "port"; }
        ];
      }
      {
        description = "All listening sockets (tcp + udp)";
        command = "ss -tulpn";
      }
    ];
  }
  {
    tags = [
      "nixos"
      "nix"
      "daemon"
      "troubleshoot"
    ];
    snippets = [
      {
        description = "Nix daemon status";
        command = "systemctl status nix-daemon";
      }
      {
        description = "Restart the Nix daemon (fixes hung builds / stale socket)";
        command = "sudo systemctl restart nix-daemon";
      }
      {
        description = "Follow daemon logs";
        command = "journalctl -u nix-daemon -e -f";
      }
      {
        description = "Daemon logs from the current boot";
        command = "journalctl -u nix-daemon -b --no-pager | tail -n 50";
      }
    ];
  }
]
