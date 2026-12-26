[
  {
    tags = [
      "shell"
      "shellcheck"
    ];
    snippets = [
      {
        description = "Lint a shell script";
        command = "shellcheck <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e sh -e bash --type f";
          }
        ];
      }
      {
        description = "Lint with a specific shell dialect";
        command = "shellcheck -s <shell> <file>";
        vars = [
          {
            name = "shell";
            generator = "echo \"bash sh dash ksh\" | tr ' ' '\\n'";
          }
          {
            name = "file";
            generator = "fd -e sh -e bash --type f";
          }
        ];
      }
      {
        description = "Exclude a specific warning code";
        command = "shellcheck -e <code> <file>";
        vars = [
          {
            name = "code";
            generator = "echo \"SC2086 SC2155 SC2181 SC2164\" | tr ' ' '\\n'";
          }
          {
            name = "file";
            generator = "fd -e sh -e bash --type f";
          }
        ];
      }
      {
        description = "Lint every shell script under cwd (batch)";
        command = "fd -e sh -e bash --type f -x shellcheck '{}'";
      }
      {
        description = "Gcc-style output (editor-friendly)";
        command = "shellcheck -f gcc <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e sh -e bash --type f";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "shell"
      "shfmt"
    ];
    snippets = [
      {
        description = "Format in place (bash, 2-space indent)";
        command = "shfmt -w -i 2 <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e sh -e bash --type f";
          }
        ];
      }
      {
        description = "Check formatting without writing (CI mode)";
        command = "shfmt -d <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e sh -e bash --type f";
          }
        ];
      }
      {
        description = "Format all shell scripts under cwd";
        command = "shfmt -w -i 2 -l <dir>";
        vars = [
          {
            name = "dir";
            generator = "fd --type d --max-depth 3";
          }
        ];
      }
      {
        description = "Simplify (simplify redirections, removes redundant quotes)";
        command = "shfmt -w -s <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e sh -e bash --type f";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "shell"
      "nushell"
    ];
    notes = [
      "We prefer writing new scripts in nushell."
    ];
    snippets = [
      {
        description = "Run a .nu script";
        command = "nu <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e nu --type f";
          }
        ];
      }
      {
        description = "Evaluate a one-liner";
        command = "nu -c '<expr>'";
        vars = [
          { name = "expr"; }
        ];
      }
      {
        description = "Show all commands matching a pattern";
        command = "nu -c 'help commands | where name =~ \"<pat>\" | select name description'";
        vars = [
          { name = "pat"; }
        ];
      }
    ];
  }
  {
    tags = [
      "shell"
      "bash"
    ];
    snippets = [
      {
        description = "Syntax-check without running";
        command = "bash -n <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e sh -e bash --type f";
          }
        ];
      }
      {
        description = "Trace every command (debugging)";
        command = "bash -x <file>";
        vars = [
          {
            name = "file";
            generator = "fd -e sh -e bash --type f";
          }
        ];
      }
      {
        description = "Strict mode flags for new scripts";
        command = "set -euo pipefail";
      }
    ];
  }
]
