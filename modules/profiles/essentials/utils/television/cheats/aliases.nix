[
  {
    tags = [
      "aliases"
      "flake"
    ];
    notes = [
      "Source: home/shared/shells/core/data/aliases.nix + per-shell init in shells/core/."
      "Everything listed here is available in bash, zsh, and nushell unless noted."
    ];
    snippets = [
      {
        description = "Reveal every shell alias (pick a shell first)";
        command = "alias";
      }
      {
        description = "List all aliases, filter by keyword";
        command = "alias | rg <keyword>";
        vars = [
          { name = "keyword"; }
        ];
      }
    ];
  }
  {
    tags = [
      "aliases"
      "coreutil-replacements"
    ];
    notes = [
      "These aliases transparently replace legacy tools with modern ones."
    ];
    snippets = [
      {
        description = "cat -> bat (syntax highlighting, pager)";
        command = "cat <file>";
        vars = [
          {
            name = "file";
            generator = "fd --type f --max-depth 4";
          }
        ];
      }
      {
        description = "find -> fd (name substring match)";
        command = "find <name>";
        vars = [
          { name = "name"; }
        ];
      }
      {
        description = "grep -> rg (ripgrep, smart-case)";
        command = "grep <pattern>";
        vars = [
          { name = "pattern"; }
        ];
      }
      {
        description = "ls -> eza --icons -l --git (pretty ls with git column)";
        command = "ls";
      }
      {
        description = "tree -> eza --icons -Ta (full tree, all files)";
        command = "tree";
      }
    ];
  }
  {
    tags = [
      "aliases"
      "eza-shortcuts"
    ];
    notes = [
      "`l2/l3` cap the depth; `lat*` show dotfiles too."
    ];
    snippets = [
      {
        description = "eza tree, depth 2";
        command = "l2";
      }
      {
        description = "eza tree, depth 3";
        command = "l3";
      }
      {
        description = "eza long tree (all depth)";
        command = "llt";
      }
      {
        description = "eza, all files as tree";
        command = "lat";
      }
      {
        description = "eza all files, depth 1/2/3/4/5";
        command = "lat<n>";
        vars = [
          {
            name = "n";
            generator = "echo \"1 2 3 4 5\" | tr ' ' '\\n'";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "aliases"
      "search-shortcuts"
    ];
    notes = [
      "Shorter wrappers around rg/fd."
    ];
    snippets = [
      {
        description = "search -> rg --smart-case";
        command = "search <pattern>";
        vars = [
          { name = "pattern"; }
        ];
      }
      {
        description = "searchf -> fd --type f (files only)";
        command = "searchf <name>";
        vars = [
          { name = "name"; }
        ];
      }
      {
        description = "searchd -> fd --type d (dirs only)";
        command = "searchd <name>";
        vars = [
          { name = "name"; }
        ];
      }
    ];
  }
  {
    tags = [
      "aliases"
      "navigation"
    ];
    notes = [
      "Parent-dir dot shortcuts + named dir jumps."
    ];
    snippets = [
      {
        description = "cd up N levels (.. ... .... .....)";
        command = "<dots>";
        vars = [
          {
            name = "dots";
            generator = "echo \".. ... .... .....\" | tr ' ' '\\n'";
          }
        ];
      }
      {
        description = "zz -> $HOME";
        command = "zz";
      }
      {
        description = "zc -> ~/.config";
        command = "zc";
      }
      {
        description = "zd -> ~/Downloads";
        command = "zd";
      }
    ];
  }
  {
    tags = [
      "aliases"
      "editor"
    ];
    snippets = [
      {
        description = "zed -> zeditor (Zed editor binary rename)";
        command = "zed <file>";
        vars = [
          {
            name = "file";
            generator = "fd --type f --max-depth 4";
          }
        ];
      }
      {
        description = "code -> VS Code (devgui hosts, VS Code CLI)";
        command = "code <path>";
        vars = [
          {
            name = "path";
            generator = "fd --max-depth 3";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "aliases"
      "git-shortcuts"
    ];
    notes = [
      "Shell aliases defined in aliases.nix (all shells)."
    ];
    snippets = [
      {
        description = "gst -> git status";
        command = "gst";
      }
      {
        description = "gad -> git add .";
        command = "gad";
      }
      {
        description = "gcm -> git commit -m <msg>";
        command = "gcm '<msg>'";
        vars = [
          { name = "msg"; }
        ];
      }
      {
        description = "gpu -> git push -u origin main";
        command = "gpu";
      }
    ];
  }
  {
    tags = [
      "aliases"
      "git-shortcuts"
    ];
    notes = [
      "Nushell-only: local wrappers defined in home/shared/shells/core/nushell.nix."
      "Available commands: gs, gl, gb, gp, ga, gc, gd, gm, gr."
    ];
    snippets = [
      {
        description = "git status";
        command = "gs";
      }
      {
        description = "git log --oneline --decorate --graph";
        command = "gl";
      }
      {
        description = "git branch";
        command = "gb";
      }
      {
        description = "git push";
        command = "gp";
      }
      {
        description = "git add";
        command = "ga";
      }
      {
        description = "git commit -v";
        command = "gc";
      }
      {
        description = "git diff";
        command = "gd";
      }
      {
        description = "git merge";
        command = "gm";
      }
      {
        description = "git remote -v";
        command = "gr";
      }
    ];
  }
  {
    tags = [
      "aliases"
      "misc"
    ];
    snippets = [
      {
        description = "cl -> clear";
        command = "cl";
      }
      {
        description = "h -> atuin interactive history search (atuin search -i)";
        command = "h";
      }
    ];
  }
]
