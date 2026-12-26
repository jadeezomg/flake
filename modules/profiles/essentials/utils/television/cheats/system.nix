[
  {
    tags = [
      "monitor"
      "btop"
    ];
    snippets = [
      {
        description = "Full system monitor TUI";
        command = "btop";
      }
    ];
  }
  {
    tags = [
      "disk"
      "dust"
      "dua"
    ];
    snippets = [
      {
        description = "Visual disk usage of cwd (dust)";
        command = "dust";
      }
      {
        description = "Disk usage of a specific dir, depth-limited";
        command = "dust -d <depth> <dir>";
        vars = [
          {
            name = "depth";
            generator = "echo \"1;2;3;4\" | tr ';' '\\n'";
          }
          {
            name = "dir";
            generator = "fd --type d --max-depth 2";
          }
        ];
      }
      {
        description = "Disk usage, only files over N";
        command = "dust -s -t <n>";
        vars = [
          {
            name = "n";
            generator = "echo \"10\"";
          }
        ];
      }
      {
        description = "dua interactive (navigable)";
        command = "dua i <dir>";
        vars = [
          {
            name = "dir";
            generator = "fd --type d --max-depth 2";
          }
        ];
      }
      {
        description = "dua summary at cwd";
        command = "dua";
      }
    ];
  }
  {
    tags = [
      "archive"
      "7z"
    ];
    snippets = [
      {
        description = "Create a .7z archive";
        command = "7z a <out> <src>";
        vars = [
          {
            name = "out";
            generator = "echo \"out.7z\"";
          }
          {
            name = "src";
            generator = "fd --max-depth 2";
          }
        ];
      }
      {
        description = "Extract preserving paths";
        command = "7z x <archive>";
        vars = [
          {
            name = "archive";
            generator = "fd -e 7z -e zip -e rar --type f";
          }
        ];
      }
      {
        description = "List archive contents";
        command = "7z l <archive>";
        vars = [
          {
            name = "archive";
            generator = "fd -e 7z -e zip -e rar --type f";
          }
        ];
      }
      {
        description = "Encrypted archive with password";
        command = "7z a -p -mhe=on <out> <src>";
        vars = [
          {
            name = "out";
            generator = "echo \"secret.7z\"";
          }
          {
            name = "src";
            generator = "fd --max-depth 2";
          }
        ];
      }
    ];
  }
  {
    tags = [ "process" ];
    snippets = [
      {
        description = "Find PIDs listening on a port (Linux)";
        command = "ss -tulpn | rg :<port>";
        vars = [
          { name = "port"; }
        ];
      }
      {
        description = "Kill processes matching a name (psmisc)";
        command = "killall <name>";
        vars = [
          { name = "name"; }
        ];
      }
      {
        description = "Tree of processes";
        command = "pstree -pa";
      }
    ];
  }
  {
    tags = [ "fs" ];
    snippets = [
      {
        description = "Count files under cwd (rg --files)";
        command = "rg --files | wc -l";
      }
      {
        description = "Human-readable `df` of the root filesystem";
        command = "df -h /";
      }
      {
        description = "Mountpoints, sizes, fs type";
        command = "lsblk -f";
      }
      {
        description = "Trash the file (user Trash dir)";
        command = "mv <file> \"\${XDG_DATA_HOME:-$HOME/.local/share}/Trash/files/\"";
        vars = [
          {
            name = "file";
            generator = "fd --type f --max-depth 2";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "status"
      "host-status"
    ];
    notes = [
      "Banner-friendly per-host status modules backing fastfetch and ad-hoc checks."
      "Each module emits one line, exits 0 on probe failure. Cross-platform"
      "(Linux + Darwin). Implementation: lib/host-status.nix."
    ];
    snippets = [
      {
        description = "Print every module as a labelled list (default)";
        command = "host-status";
      }
      {
        description = "Print one module";
        command = "host-status <module>";
        vars = [
          {
            name = "module";
            generator = "host-status ls";
          }
        ];
      }
      {
        description = "Structured JSON snapshot of credential caches";
        command = "host-status snapshot";
      }
      {
        description = "Render one display field from the snapshot JSON";
        command = "host-status render <key>";
        vars = [
          {
            name = "key";
            generator = "printf '%s\\n' openrouter claude";
          }
        ];
      }
      {
        description = "List module names";
        command = "host-status ls";
      }
      {
        description = "Show usage / module reference";
        command = "host-status --help";
      }
    ];
  }
]
