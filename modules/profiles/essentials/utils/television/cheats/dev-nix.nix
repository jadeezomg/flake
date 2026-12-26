[
  {
    tags = [
      "nix"
      "format"
    ];
    snippets = [
      {
        description = "Format .nix files with treefmt/nixfmt (flake's canonical formatter)";
        command = "treefmt <path>";
        vars = [
          {
            name = "path";
            generator = "fd -e nix --type f";
          }
        ];
      }
      {
        description = "Format quietly";
        command = "treefmt -q <path>";
        vars = [
          {
            name = "path";
            generator = "echo \". $FLAKE\" | tr ' ' '\\n'";
          }
        ];
      }
      {
        description = "Check formatting (CI mode)";
        command = "treefmt --fail-on-change -q <path>";
        vars = [
          {
            name = "path";
            generator = "echo \". $FLAKE\" | tr ' ' '\\n'";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "nix"
      "lint"
    ];
    snippets = [
      {
        description = "Remove unused bindings (deadnix, modify in place)";
        command = "deadnix --edit <path>";
        vars = [
          {
            name = "path";
            generator = "echo \". $FLAKE\" | tr ' ' '\\n'";
          }
        ];
      }
      {
        description = "Just report, don't modify";
        command = "deadnix <path>";
        vars = [
          {
            name = "path";
            generator = "echo \". $FLAKE\" | tr ' ' '\\n'";
          }
        ];
      }
      {
        description = "Lint antipatterns (statix)";
        command = "statix check <path>";
        vars = [
          {
            name = "path";
            generator = "echo \". $FLAKE\" | tr ' ' '\\n'";
          }
        ];
      }
      {
        description = "Auto-fix what statix can";
        command = "statix fix <path>";
        vars = [
          {
            name = "path";
            generator = "echo \". $FLAKE\" | tr ' ' '\\n'";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "nix"
      "search"
    ];
    notes = [
      "The flake rule: verify a package with `nix search` before adding it."
    ];
    snippets = [
      {
        description = "Search NixOS options online";
        command = "echo 'https://search.nixos.org/options?query=<query>'";
        vars = [
          { name = "query"; }
        ];
      }
      {
        description = "Search home-manager options online";
        command = "echo 'https://nix-community.github.io/home-manager/options.xhtml'";
      }
    ];
  }
  {
    tags = [
      "nix"
      "build"
    ];
    snippets = [
      {
        description = "Build a flake output";
        command = "nix build <flake>#<output>";
        vars = [
          {
            name = "flake";
            generator = "echo \".\"";
          }
          { name = "output"; }
        ];
      }
      {
        description = "Build without writing result symlink";
        command = "nix build <flake> --no-link --print-out-paths";
        vars = [
          {
            name = "flake";
            generator = "echo \".\"";
          }
        ];
      }
      {
        description = "Run an app from a flake";
        command = "nix run <flake>#<app>";
        vars = [
          {
            name = "flake";
            generator = "echo \".\"";
          }
          { name = "app"; }
        ];
      }
    ];
  }
  {
    tags = [
      "nix"
      "flake"
    ];
    snippets = [
      {
        description = "Show all outputs";
        command = "nix flake show <flake>";
        vars = [
          {
            name = "flake";
            generator = "echo \".\"";
          }
        ];
      }
      {
        description = "Check the flake (eval + builds all checks)";
        command = "nix flake check <flake>";
        vars = [
          {
            name = "flake";
            generator = "echo \".\"";
          }
        ];
      }
      {
        description = "Update every input";
        command = "nix flake update --flake <flake>";
        vars = [
          {
            name = "flake";
            generator = "echo \".\"";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "nix"
      "repl"
    ];
    snippets = [
      {
        description = "Open nix repl loaded with nixpkgs";
        command = "nix repl --expr 'import <nixpkgs> {}'";
      }
      {
        description = "Load a flake into the repl (`:lf .`)";
        command = "nix repl";
      }
    ];
  }
  {
    tags = [
      "nix"
      "store"
    ];
    snippets = [
      {
        description = "Explore the store as a tree (TUI)";
        command = "nix-tree <path>";
        vars = [
          {
            name = "path";
            generator = "echo \"/run/current-system;$(nix build --no-link --print-out-paths nixpkgs#hello 2>/dev/null)\" | tr ';' '\\n'";
          }
        ];
      }
      {
        description = "Disk usage of the store";
        command = "nix-du | less";
      }
      {
        description = "Compare two generations (size + package diff)";
        command = "nix store diff-closures <a> <b>";
        vars = [
          {
            name = "a";
            generator = "echo \"/run/current-system\"";
          }
          {
            name = "b";
            generator = "echo \"/nix/var/nix/profiles/system\"";
          }
        ];
      }
      {
        description = "Show why a path is in the closure";
        command = "nix why-depends <drv> <dep>";
        vars = [
          {
            name = "drv";
            generator = "echo \"/run/current-system\"";
          }
          { name = "dep"; }
        ];
      }
      {
        description = "Prefetch a GitHub source (compute hash)";
        command = "nix-prefetch-github <owner> <repo> --rev <rev>";
        vars = [
          { name = "owner"; }
          { name = "repo"; }
          {
            name = "rev";
            generator = "echo \"main\"";
          }
        ];
      }
      {
        description = "Prettier build output (for interactive use)";
        command = "nom build <flake>#<output>";
        vars = [
          {
            name = "flake";
            generator = "echo \".\"";
          }
          { name = "output"; }
        ];
      }
    ];
  }
  {
    tags = [
      "nix"
      "devshell"
    ];
    snippets = [
      {
        description = "Run a single command in the devShell";
        command = "nix develop <flake> --command <cmd>";
        vars = [
          {
            name = "flake";
            generator = "echo \".\"";
          }
          { name = "cmd"; }
        ];
      }
      {
        description = "devenv: enter dev environment (uses devenv.nix)";
        command = "devenv shell";
      }
      {
        description = "devenv: run a one-off command";
        command = "devenv shell -- <cmd>";
        vars = [
          { name = "cmd"; }
        ];
      }
      {
        description = "Allow direnv for this directory (uses nix-direnv)";
        command = "direnv allow";
      }
      {
        description = "Reload direnv";
        command = "direnv reload";
      }
    ];
  }
  {
    tags = [
      "nix"
      "agent"
      "sandbox"
      "nono"
    ];
    notes = [
      "nono profiles are the single sandboxing layer for coding agents — see"
      "lib/nono-profiles.nix and docs/adr/0001-nono-as-single-sandboxing-system.md."
      "Profile JSONs are installed by HM to ~/.config/nono/profiles/."
      "For day-to-day agent launches use the `agent` dispatcher (see `llm` cheats)."
      "The devShells below are the lower-level entry kept for ad-hoc use."
    ];
    snippets = [
      {
        description = "Enter Claude in its sandbox via the flake devShell";
        command = "nix develop <flake>#nono-claude";
        vars = [
          {
            name = "flake";
            generator = "echo \"$FLAKE\"";
          }
        ];
      }
      {
        description = "Enter pi in its sandbox via the flake devShell";
        command = "nix develop <flake>#nono-pi";
        vars = [
          {
            name = "flake";
            generator = "echo \"$FLAKE\"";
          }
        ];
      }
      {
        description = "Why was a path denied/granted by a profile?";
        command = "nono why --profile <profile> --path <path> --op readwrite";
        vars = [
          {
            name = "profile";
            generator = "ls ~/.config/nono/profiles/ | sed 's/.json$//'";
          }
          { name = "path"; }
        ];
      }
      {
        description = "Why was a host/port denied/granted by a profile?";
        command = "nono why --profile <profile> --host <host> --port <port>";
        vars = [
          {
            name = "profile";
            generator = "ls ~/.config/nono/profiles/ | sed 's/.json$//'";
          }
          { name = "host"; }
          { name = "port"; }
        ];
      }
      {
        description = "Show the resolved capability set for a profile";
        command = "nono profile show <profile>";
        vars = [
          {
            name = "profile";
            generator = "ls ~/.config/nono/profiles/ | sed 's/.json$//'";
          }
        ];
      }
      {
        description = "List detached sandbox sessions";
        command = "nono ps";
      }
      {
        description = "Attach to a detached session (Ctrl-] d to detach)";
        command = "nono attach <session>";
        vars = [
          {
            name = "session";
            generator = "nono ps --json 2>/dev/null | jq -r '.[].session_id'";
          }
        ];
      }
      {
        description = "Stop a detached session";
        command = "nono stop <session>";
        vars = [
          {
            name = "session";
            generator = "nono ps --json 2>/dev/null | jq -r '.[].session_id'";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "nix"
      "comma"
      "nix-index"
      "nurl"
      "nix-init"
      "direnv"
    ];
    notes = [
      "Installed as system packages (see `modules/shared/utils/nix.nix`)."
    ];
    snippets = [
      {
        description = "Run a program from nixpkgs without installing it (comma; shell alias `,` is common)";
        command = "comma <cmd>";
        vars = [
          { name = "cmd"; }
        ];
      }
      {
        description = "Open a subshell with the derivation that contains the executable";
        command = "comma -s <cmd>";
        vars = [
          { name = "cmd"; }
        ];
      }
      {
        description = "Show which nixpkgs attribute provides the executable";
        command = "comma -p <cmd>";
        vars = [
          { name = "cmd"; }
        ];
      }
      {
        description = "Print the store path of the resolved executable";
        command = "comma -x <cmd>";
        vars = [
          { name = "cmd"; }
        ];
      }
      {
        description = "Build the file index used by nix-locate (slow; re-run when channels change)";
        command = "nix-index";
      }
      {
        description = "Find packages containing a path fragment (after `nix-index`)";
        command = "nix-locate '<pattern>'";
        vars = [
          {
            name = "pattern";
            generator = "echo \"bin/rg\"";
          }
        ];
      }
      {
        description = "nix-locate: treat pattern as regex";
        command = "nix-locate -r '<regex>'";
        vars = [
          { name = "regex"; }
        ];
      }
      {
        description = "nix-locate: only executables";
        command = "nix-locate -t x '<pattern>'";
        vars = [
          { name = "pattern"; }
        ];
      }
      {
        description = "Emit a Nix fetcher snippet from a repo URL (for flakes / packages)";
        command = "nurl <url> <rev>";
        vars = [
          {
            name = "url";
            generator = "echo \"https://github.com/nix-community/nurl\"";
          }
          {
            name = "rev";
            generator = "echo \"main\"";
          }
        ];
      }
      {
        description = ".envrc line for this directory's flake devShell (nix-direnv); then `direnv allow`";
        command = "echo use flake";
      }
    ];
  }
  {
    tags = [
      "nix"
      "lsp"
    ];
    notes = [
      "LSPs already configured in editors; these are the binaries if you need to invoke them."
    ];
    snippets = [
      {
        description = "Start nixd LSP";
        command = "nixd";
      }
    ];
  }
  {
    tags = [
      "nix"
      "troubleshoot"
      "logs"
    ];
    snippets = [
      {
        description = "Show the build log of a failed/finished build";
        command = "nix log <installable>";
        vars = [
          {
            name = "installable";
            generator = "echo \".#\"";
          }
        ];
      }
      {
        description = "Build with full build logs streamed (-L) and a stack trace";
        command = "nix build <installable> -L --show-trace";
        vars = [
          {
            name = "installable";
            generator = "echo \".#\"";
          }
        ];
      }
      {
        description = "Keep the failed build dir for inspection (path printed in error)";
        command = "nix build <installable> --keep-failed";
        vars = [
          {
            name = "installable";
            generator = "echo \".#\"";
          }
        ];
      }
      {
        description = "Rebuild a path deterministically and diff against the store (impurity check)";
        command = "nix build <installable> --rebuild";
        vars = [
          {
            name = "installable";
            generator = "echo \".#\"";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "nix"
      "troubleshoot"
      "eval"
    ];
    snippets = [
      {
        description = "Evaluate a flake attribute (quick smoke test)";
        command = "nix eval <flake>#<attr>";
        vars = [
          {
            name = "flake";
            generator = "echo \".\"";
          }
          { name = "attr"; }
        ];
      }
      {
        description = "Evaluate with trace on error";
        command = "nix eval <flake>#<attr> --show-trace";
        vars = [
          {
            name = "flake";
            generator = "echo \".\"";
          }
          { name = "attr"; }
        ];
      }
      {
        description = "Drop into the debugger at the failure point (:env, :st to inspect)";
        command = "nix eval <flake>#<attr> --debugger";
        vars = [
          {
            name = "flake";
            generator = "echo \".\"";
          }
          { name = "attr"; }
        ];
      }
      {
        description = "Show the derivation behind an installable (env, inputs, builder)";
        command = "nix derivation show <installable> | jq . | less";
        vars = [
          {
            name = "installable";
            generator = "echo \".#\"";
          }
        ];
      }
      {
        description = "Effective nix.conf (spot bad substituters, sandbox, experimental features)";
        command = "nix config show";
      }
      {
        description = "Pinned flake registry entries (why is nixpkgs not what you expect?)";
        command = "nix registry list";
      }
      {
        description = "System diagnostics (nix version, channels, sandbox, store)";
        command = "nix run nixpkgs#nix-info -- -m";
      }
    ];
  }
  {
    tags = [
      "nix"
      "troubleshoot"
      "store"
    ];
    snippets = [
      {
        description = "Verify store path integrity (hash + signatures)";
        command = "nix store verify <path>";
        vars = [
          {
            name = "path";
            generator = "echo \"/run/current-system\"";
          }
        ];
      }
      {
        description = "Verify the whole store's contents (slow)";
        command = "nix-store --verify --check-contents";
      }
      {
        description = "Repair a corrupted store path from substituters";
        command = "sudo nix store repair <path>";
        vars = [
          { name = "path"; }
        ];
      }
      {
        description = "Closure size of a path (what's really being pulled in)";
        command = "nix path-info -rsSh <installable> | sort -hk2 | tail -n 25";
        vars = [
          {
            name = "installable";
            generator = "echo \"/run/current-system\"";
          }
        ];
      }
      {
        description = "Check whether a path is available in binary caches (avoid a local build)";
        command = "nix path-info --store https://cache.nixos.org <installable>";
        vars = [
          { name = "installable"; }
        ];
      }
    ];
  }
  {
    tags = [
      "nix"
      "troubleshoot"
      "gc-roots"
    ];
    snippets = [
      {
        description = "What keeps a store path alive? (GC roots pointing at it)";
        command = "nix-store --query --roots <path>";
        vars = [
          { name = "path"; }
        ];
      }
      {
        description = "List every GC root on the system";
        command = "nix-store --gc --print-roots | rg -v '/proc/' | less";
      }
      {
        description = "Dry-run GC: what would be deleted and how much";
        command = "nix store gc --dry-run 2>&1 | tail -n 5";
      }
    ];
  }
  {
    tags = [
      "nix"
      "troubleshoot"
      "hash"
    ];
    notes = [
      "Tip: set the hash to `lib.fakeHash`, build once, copy the \"got:\" value."
    ];
    snippets = [
      {
        description = "Fix a fetcher hash mismatch: convert the \"got:\" hash to SRI";
        command = "nix hash convert --hash-algo sha256 <hash>";
        vars = [
          { name = "hash"; }
        ];
      }
      {
        description = "Prefetch a URL and print its SRI hash";
        command = "nix store prefetch-file <url>";
        vars = [
          { name = "url"; }
        ];
      }
    ];
  }
]
