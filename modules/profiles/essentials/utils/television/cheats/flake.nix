[
  {
    tags = [
      "flake"
      "nix"
      "just"
    ];
    notes = [
      "jadee's flake lifecycle — always use `just` recipes over bare nh/nixos-rebuild."
      "Shell shortcuts (bash/zsh/nushell):"
      "flake <recipe>   == just --justfile $FLAKE/Justfile <recipe>"
      "flake            == interactive just picker"
      "zf               == cd to the flake root"
    ];
    snippets = [
      {
        description = "Full switch (flake check + nh switch)";
        command = "just switch";
      }
      {
        description = "Fast switch (skip flake check)";
        command = "just switch-fast";
      }
      {
        description = "Build only, no switch";
        command = "just build";
      }
      {
        description = "Stage generation for next boot";
        command = "just build-boot";
      }
      {
        description = "Dry-run build (nh os test / darwin --dry)";
        command = "just build-dry";
      }
      {
        description = "Build with --show-trace for debugging";
        command = "just build-dev";
      }
      {
        description = "Rollback to previous generation";
        command = "just rollback";
      }
      {
        description = "Validate flake (nix flake check --all-systems)";
        command = "just switch-check";
      }
      {
        description = "Format all .nix / scripts / js / ts / json";
        command = "just fmt";
      }
      {
        description = "Lint nix (deadnix + statix)";
        command = "just lint";
      }
      {
        description = "Update flake.lock + check custom flake packages";
        command = "just update";
      }
      {
        description = "GC: keep N generations (prompts for N, default 5)";
        command = "just gc-keep";
      }
      {
        description = "GC: keep store paths newer than N days (default 7)";
        command = "just gc-days";
      }
      {
        description = "Aggressive GC + empty user Trash";
        command = "just gc-all";
      }
      {
        description = "List system generations";
        command = "just generation-list";
      }
      {
        description = "Switch to a numbered generation (prompts)";
        command = "just generation-switch";
      }
      {
        description = "Delete a numbered generation (prompts)";
        command = "just generation-delete";
      }
      {
        description = "Show EFI/bootloader entries (NixOS)";
        command = "just generation-bootloader";
      }
      {
        description = "Quick health snapshot (git + disk + nh info)";
        command = "just health";
      }
      {
        description = "Interactive recipe picker (tv just-recipes)";
        command = "just";
      }
      {
        description = "List every recipe with docs";
        command = "just list";
      }
      {
        description = "Show flake metadata";
        command = "just info";
      }
      {
        description = "Format + status + prompt-commit + push";
        command = "just git";
      }
      {
        description = "Write .flake-host for this machine (prompts)";
        command = "just init";
      }
      {
        description = "DMS/Noctalia/niri symlink report";
        command = "just symlink-check";
      }
      {
        description = "Search nixpkgs for a package";
        command = "nix search nixpkgs <pkg>";
        vars = [
          { name = "pkg"; }
        ];
      }
      {
        description = "Search nixpkgs (via nix-search, prettier output)";
        command = "nix-search <pkg>";
        vars = [
          { name = "pkg"; }
        ];
      }
      {
        description = "Show flake metadata";
        command = "nix flake metadata <flake>";
        vars = [
          {
            name = "flake";
            generator = "echo \".\"";
          }
        ];
      }
      {
        description = "Update a single flake input";
        command = "nix flake update <input> --flake <flake>";
        vars = [
          {
            name = "input";
            generator = "nix flake metadata --json | jq -r '.locks.nodes.root.inputs | keys[]'";
          }
          {
            name = "flake";
            generator = "echo \".\"";
          }
        ];
      }
      {
        description = "Explore nix store as a tree (nix-tree TUI)";
        command = "nix-tree";
      }
      {
        description = "Disk usage of the nix store";
        command = "nix-du";
      }
      {
        description = "Enter a nix devshell in this flake";
        command = "nix develop <flake>";
        vars = [
          {
            name = "flake";
            generator = "echo \".\"";
          }
        ];
      }
      {
        description = "Run a package from nixpkgs without installing";
        command = "nix run nixpkgs#<pkg>";
        vars = [
          { name = "pkg"; }
        ];
      }
      {
        description = "Shell with package(s) available";
        command = "nix shell nixpkgs#<pkg>";
        vars = [
          { name = "pkg"; }
        ];
      }
    ];
  }
]
