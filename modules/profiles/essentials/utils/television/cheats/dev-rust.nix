[
  {
    tags = [
      "rust"
      "cargo"
    ];
    snippets = [
      {
        description = "Init a new binary crate";
        command = "cargo new <name>";
        vars = [
          { name = "name"; }
        ];
      }
      {
        description = "Init a library crate";
        command = "cargo new --lib <name>";
        vars = [
          { name = "name"; }
        ];
      }
      {
        description = "Add a dependency (latest from crates.io)";
        command = "cargo add <crate>";
        vars = [
          { name = "crate"; }
        ];
      }
      {
        description = "Add with explicit features";
        command = "cargo add <crate> --features <features>";
        vars = [
          { name = "crate"; }
          { name = "features"; }
        ];
      }
      {
        description = "Add from git";
        command = "cargo add <crate> --git <url>";
        vars = [
          { name = "crate"; }
          { name = "url"; }
        ];
      }
      {
        description = "Remove a dependency";
        command = "cargo remove <crate>";
        vars = [
          {
            name = "crate";
            generator = "cargo metadata --no-deps --format-version 1 2>/dev/null | jq -r '.packages[].dependencies[].name' | sort -u";
          }
        ];
      }
      {
        description = "Build debug";
        command = "cargo build";
      }
      {
        description = "Build release";
        command = "cargo build --release";
      }
      {
        description = "Run the default binary";
        command = "cargo run";
      }
      {
        description = "Run with arguments";
        command = "cargo run -- <args>";
        vars = [
          { name = "args"; }
        ];
      }
      {
        description = "Run a specific binary";
        command = "cargo run --bin <bin>";
        vars = [
          {
            name = "bin";
            generator = "rg '^\\[\\[bin\\]\\]' -A2 Cargo.toml 2>/dev/null | rg '^name' | cut -d'\"' -f2";
          }
        ];
      }
      {
        description = "Test everything";
        command = "cargo test";
      }
      {
        description = "Test matching a name";
        command = "cargo test <pattern>";
        vars = [
          { name = "pattern"; }
        ];
      }
      {
        description = "Check (faster than build — no codegen)";
        command = "cargo check";
      }
      {
        description = "Clippy lints, fail on warnings";
        command = "cargo clippy --all-targets -- -D warnings";
      }
      {
        description = "Clippy with auto-fix";
        command = "cargo clippy --fix --allow-dirty --allow-staged";
      }
      {
        description = "Format in place";
        command = "cargo fmt";
      }
      {
        description = "Format check (CI mode)";
        command = "cargo fmt --check";
      }
      {
        description = "Update lockfile";
        command = "cargo update";
      }
      {
        description = "Update a specific crate";
        command = "cargo update -p <crate>";
        vars = [
          {
            name = "crate";
            generator = "cargo metadata --no-deps --format-version 1 2>/dev/null | jq -r '.packages[].dependencies[].name' | sort -u";
          }
        ];
      }
      {
        description = "Docs for this crate (opens browser)";
        command = "cargo doc --open";
      }
      {
        description = "Tree of dependencies";
        command = "cargo tree";
      }
      {
        description = "Reverse: who depends on <crate>";
        command = "cargo tree -i <crate>";
        vars = [
          {
            name = "crate";
            generator = "cargo tree -e normal -q --prefix none 2>/dev/null | awk '{print $1}' | sort -u";
          }
        ];
      }
      {
        description = "Audit for vulnerabilities";
        command = "cargo audit";
      }
      {
        description = "Dedupe duplicate versions";
        command = "cargo update --aggressive";
      }
    ];
  }
  {
    tags = [
      "rust"
      "cargo-info"
    ];
    notes = [
      "From cargo-info (rust profile) — metadata from crates.io."
    ];
    snippets = [
      {
        description = "Show info for a crate";
        command = "cargo info <crate>";
        vars = [
          { name = "crate"; }
        ];
      }
      {
        description = "Show versions available";
        command = "cargo info <crate> --versions";
        vars = [
          { name = "crate"; }
        ];
      }
    ];
  }
  {
    tags = [
      "rust"
      "rustup"
    ];
    snippets = [
      {
        description = "Install a toolchain";
        command = "rustup toolchain install <ch>";
        vars = [
          {
            name = "ch";
            generator = "echo \"stable;beta;nightly\" | tr ';' '\\n'";
          }
        ];
      }
      {
        description = "Set default toolchain";
        command = "rustup default <ch>";
        vars = [
          {
            name = "ch";
            generator = "rustup toolchain list | cut -d' ' -f1";
          }
        ];
      }
      {
        description = "Update all toolchains";
        command = "rustup update";
      }
      {
        description = "Override toolchain for this directory";
        command = "rustup override set <ch>";
        vars = [
          {
            name = "ch";
            generator = "rustup toolchain list | cut -d' ' -f1";
          }
        ];
      }
      {
        description = "Add a component to the active toolchain";
        command = "rustup component add <comp>";
        vars = [
          {
            name = "comp";
            generator = "echo \"rust-src rust-analyzer clippy rustfmt miri\" | tr ' ' '\\n'";
          }
        ];
      }
      {
        description = "Show installed toolchains + active";
        command = "rustup show";
      }
    ];
  }
  {
    tags = [
      "rust"
      "bacon"
    ];
    notes = [
      "Background compiler watcher. Run once, leaves a TUI."
    ];
    snippets = [
      {
        description = "Launch bacon (uses bacon.toml or defaults)";
        command = "bacon";
      }
      {
        description = "Run clippy continuously";
        command = "bacon clippy";
      }
      {
        description = "Run tests continuously";
        command = "bacon test";
      }
      {
        description = "Run a custom job";
        command = "bacon <job>";
        vars = [
          {
            name = "job";
            generator = "rg '^\\[jobs\\.' bacon.toml 2>/dev/null | sed 's/\\[jobs\\.\\(.*\\)\\]/\\1/'";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "rust"
      "rusty-man"
    ];
    notes = [
      "Offline rustdoc browser (TUI)."
    ];
    snippets = [
      {
        description = "Look up an item (e.g. Vec, std::fs::File)";
        command = "rusty-man <item>";
        vars = [
          { name = "item"; }
        ];
      }
    ];
  }
]
