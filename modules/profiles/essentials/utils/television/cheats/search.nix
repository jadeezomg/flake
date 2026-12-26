[
  {
    tags = [
      "search"
      "rg"
      "ripgrep"
    ];
    notes = [
      "Shell aliases cover common cases:"
      "grep    -> rg                (coreutil replacement)"
      "search  -> rg --smart-case   (so `search foo` == this first snippet)"
      "See the `aliases` cheatsheet for the full list."
    ];
    snippets = [
      {
        description = "Ripgrep: search for a pattern in cwd (smart case)";
        command = "rg --smart-case <pattern>";
        vars = [
          { name = "pattern"; }
        ];
      }
      {
        description = "Ripgrep: search a specific file type (py, rs, ts, nix, md, ...)";
        command = "rg --smart-case -t <type> <pattern>";
        vars = [
          {
            name = "type";
            generator = "rg --type-list | cut -d':' -f1";
          }
          { name = "pattern"; }
        ];
      }
      {
        description = "Ripgrep: only list matching file names";
        command = "rg -l <pattern>";
        vars = [
          { name = "pattern"; }
        ];
      }
      {
        description = "Ripgrep: match whole words, count per file";
        command = "rg -w -c <pattern>";
        vars = [
          { name = "pattern"; }
        ];
      }
      {
        description = "Ripgrep: search with N lines of context";
        command = "rg -C <n> <pattern>";
        vars = [
          {
            name = "n";
            generator = "echo \"3\"";
          }
          { name = "pattern"; }
        ];
      }
      {
        description = "Ripgrep: hidden and .gitignored files included";
        command = "rg -uu <pattern>";
        vars = [
          { name = "pattern"; }
        ];
      }
      {
        description = "Ripgrep: search multiline (regex spans lines)";
        command = "rg -U --multiline-dotall '<pattern>'";
        vars = [
          { name = "pattern"; }
        ];
      }
    ];
  }
  {
    tags = [
      "find"
      "fd"
    ];
    notes = [
      "Shell aliases:"
      "find     -> fd"
      "searchf  -> fd --type f"
      "searchd  -> fd --type d"
    ];
    snippets = [
      {
        description = "Find files by name substring";
        command = "fd <name>";
        vars = [
          { name = "name"; }
        ];
      }
      {
        description = "Find files by extension";
        command = "fd -e <ext> <name>";
        vars = [
          {
            name = "ext";
            generator = "echo \"nix rs py ts md sh\" | tr ' ' '\\n'";
          }
          { name = "name"; }
        ];
      }
      {
        description = "Find directories only";
        command = "fd --type d <name>";
        vars = [
          { name = "name"; }
        ];
      }
      {
        description = "Find and execute a command on each result";
        command = "fd <name> -x <cmd>";
        vars = [
          { name = "name"; }
          {
            name = "cmd";
            generator = "echo \"echo;bat;rm;stat\" | tr ';' '\\n'";
          }
        ];
      }
      {
        description = "Find files changed in the last N minutes";
        command = "fd --changed-within <dur>";
        vars = [
          {
            name = "dur";
            generator = "echo \"5min;1h;1d;1week\" | tr ';' '\\n'";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "view"
      "bat"
    ];
    notes = [
      "Shell alias: cat -> bat (so `cat file.rs` highlights and pages)."
    ];
    snippets = [
      {
        description = "View a file with syntax highlighting (pager)";
        command = "bat <file>";
        vars = [
          {
            name = "file";
            generator = "fd --type f --max-depth 4";
          }
        ];
      }
      {
        description = "View with line numbers and no decorations";
        command = "bat -n <file>";
        vars = [
          {
            name = "file";
            generator = "fd --type f --max-depth 4";
          }
        ];
      }
      {
        description = "Diff two files (bat --diff)";
        command = "bat --diff <a> <b>";
        vars = [
          {
            name = "a";
            generator = "fd --type f --max-depth 4";
          }
          {
            name = "b";
            generator = "fd --type f --max-depth 4";
          }
        ];
      }
      {
        description = "Show the last N lines, syntax-highlighted";
        command = "bat --line-range <start>:<end> <file>";
        vars = [
          {
            name = "start";
            generator = "echo \"1\"";
          }
          {
            name = "end";
            generator = "echo \"50\"";
          }
          {
            name = "file";
            generator = "fd --type f --max-depth 4";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "list"
      "eza"
      "ls"
    ];
    notes = [
      "Shell aliases (all resolve to eza):"
      "ls    = eza --icons -l --git        (so `ls` already does this snippet)"
      "tree  = eza --icons -Ta             (full recursive tree)"
      "l2/l3 = eza --icons -l -T -L=2/3    (long tree, capped depth)"
      "lat / lat1..lat5 = eza --icons -Ta -L=N   (all files incl. dotfiles)"
    ];
    snippets = [
      {
        description = "eza: pretty ls with icons and git status";
        command = "eza -l --icons --git";
      }
      {
        description = "eza: tree view (all files)";
        command = "eza -Ta --level=<depth>";
        vars = [
          {
            name = "depth";
            generator = "echo \"2;3;4;5\" | tr ';' '\\n'";
          }
        ];
      }
      {
        description = "eza: sort by modified, newest first";
        command = "eza -l --icons --sort=modified --reverse";
      }
      {
        description = "eza: show file sizes in human units";
        command = "eza -l --icons --total-size";
      }
    ];
  }
  {
    tags = [
      "jump"
      "zoxide"
      "z"
    ];
    notes = [
      "Shell aliases/functions: .. / ... / .... / ..... jump up N levels via z."
      "Named jumps: zz = $HOME, zc = ~/.config, zd = ~/Downloads, zf = flake root."
    ];
    snippets = [
      {
        description = "Jump to a zoxide-tracked directory";
        command = "z <query>";
        vars = [
          {
            name = "query";
            generator = "zoxide query --list | awk '{print $NF}'";
          }
        ];
      }
      {
        description = "Interactive zoxide picker";
        command = "zi";
      }
      {
        description = "Show top-ranked zoxide directories";
        command = "zoxide query --list --score | head -20";
      }
      {
        description = "Jump to the flake root";
        command = "zf";
      }
    ];
  }
  {
    tags = [
      "fuzzy"
      "fzf"
    ];
    snippets = [
      {
        description = "Pick a file from everything fd finds and echo it";
        command = "fd --type f --hidden | fzf";
      }
      {
        description = "Cd into a fuzzy-chosen directory under cwd";
        command = "fd --type d | fzf | xargs -r -I{} echo 'cd {}'";
      }
      {
        description = "Open a fuzzy-chosen file in $EDITOR";
        command = "fd --type f --hidden --exclude .git | fzf | xargs -r \"$EDITOR\"";
      }
      {
        description = "Fuzzy history (use Ctrl-R or h for Atuin in shell)";
        command = "history | fzf";
      }
    ];
  }
  {
    tags = [
      "docs"
      "tv"
    ];
    notes = [
      "Local cheat picker."
    ];
    snippets = [
      {
        description = "Open cheats picker (or use Ctrl-G widget)";
        command = "tv cheats";
      }
    ];
  }
]
