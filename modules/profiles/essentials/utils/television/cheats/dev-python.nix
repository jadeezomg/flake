[
  {
    tags = [
      "python"
      "uv"
    ];
    notes = [
      "Always prefer `uv` over pip/pip3/poetry. Uses pyproject.toml by default."
    ];
    snippets = [
      {
        description = "Init a new uv project in cwd";
        command = "uv init <name>";
        vars = [
          { name = "name"; }
        ];
      }
      {
        description = "Init a package (library layout)";
        command = "uv init --package <name>";
        vars = [
          { name = "name"; }
        ];
      }
      {
        description = "Add a runtime dependency";
        command = "uv add <pkg>";
        vars = [
          { name = "pkg"; }
        ];
      }
      {
        description = "Add a dev dependency";
        command = "uv add --dev <pkg>";
        vars = [
          { name = "pkg"; }
        ];
      }
      {
        description = "Add from git (branch/tag/commit)";
        command = "uv add 'git+<url>@<rev>'";
        vars = [
          { name = "url"; }
          {
            name = "rev";
            generator = "echo \"main\"";
          }
        ];
      }
      {
        description = "Remove a dependency";
        command = "uv remove <pkg>";
        vars = [
          {
            name = "pkg";
            generator = "uv pip list 2>/dev/null | awk 'NR>2 {print $1}'";
          }
        ];
      }
      {
        description = "Sync the environment from lockfile";
        command = "uv sync";
      }
      {
        description = "Sync including dev deps";
        command = "uv sync --all-extras --dev";
      }
      {
        description = "Run a command inside the project venv";
        command = "uv run <cmd>";
        vars = [
          {
            name = "cmd";
            generator = "echo \"python;pytest;ruff check .;ruff format .;ty check\" | tr ';' '\\n'";
          }
        ];
      }
      {
        description = "Run a one-off script with inline deps (PEP 723)";
        command = "uv run --script <script>";
        vars = [
          {
            name = "script";
            generator = "fd -e py --type f";
          }
        ];
      }
      {
        description = "Install a tool globally (pipx-style)";
        command = "uv tool install <pkg>";
        vars = [
          { name = "pkg"; }
        ];
      }
      {
        description = "Run a tool without installing";
        command = "uv tool run <pkg>";
        vars = [
          { name = "pkg"; }
        ];
      }
      {
        description = "Upgrade a dependency";
        command = "uv lock --upgrade-package <pkg>";
        vars = [
          {
            name = "pkg";
            generator = "uv pip list 2>/dev/null | awk 'NR>2 {print $1}'";
          }
        ];
      }
      {
        description = "Upgrade everything";
        command = "uv lock --upgrade";
      }
      {
        description = "Show dependency tree";
        command = "uv tree";
      }
      {
        description = "Python interpreter: install + pin a version";
        command = "uv python install <ver>";
        vars = [
          {
            name = "ver";
            generator = "echo \"3.12;3.13;3.14\" | tr ';' '\\n'";
          }
        ];
      }
      {
        description = "Pin the python version for this project";
        command = "uv python pin <ver>";
        vars = [
          {
            name = "ver";
            generator = "echo \"3.12;3.13;3.14\" | tr ';' '\\n'";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "python"
      "ruff"
    ];
    notes = [
      "Replaces black + flake8 + isort in one tool."
    ];
    snippets = [
      {
        description = "Lint all py files in cwd";
        command = "ruff check .";
      }
      {
        description = "Lint and auto-fix";
        command = "ruff check . --fix";
      }
      {
        description = "Format all py files";
        command = "ruff format .";
      }
      {
        description = "Check formatting without modifying (CI mode)";
        command = "ruff format --check .";
      }
      {
        description = "Show rule docs";
        command = "ruff rule <code>";
        vars = [
          {
            name = "code";
            generator = "echo \"E501 F401 I001 UP006 TRY003\" | tr ' ' '\\n'";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "python"
      "ty"
    ];
    notes = [
      "ty = fast type checker (Rust-based, replaces mypy/pyright for simple cases)."
    ];
    snippets = [
      {
        description = "Type-check all py files in cwd";
        command = "ty check";
      }
      {
        description = "Type-check a specific path";
        command = "ty check <path>";
        vars = [
          {
            name = "path";
            generator = "fd -e py --type f";
          }
        ];
      }
      {
        description = "Run via uv against the project env";
        command = "uv run ty check <path>";
        vars = [
          {
            name = "path";
            generator = "fd -e py --type f";
          }
        ];
      }
    ];
  }
]
