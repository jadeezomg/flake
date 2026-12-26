[
  {
    tags = [ "git" ];
    notes = [
      "Shell aliases (all shells):"
      "gst = git status        gad = git add ."
      "gcm = git commit -m     gpu = git push -u origin main"
      "Nushell-only (fj0r/git.nu):"
      "gs gl gb gp ga gc gd gm gr   (run `help <name>` in nushell for details)"
    ];
    snippets = [
      {
        description = "Status (short + branch)";
        command = "git status -sb";
      }
      {
        description = "Log: compact graph";
        command = "git log --oneline --graph --decorate --all -n <n>";
        vars = [
          {
            name = "n";
            generator = "echo \"20\"";
          }
        ];
      }
      {
        description = "Log: diff of a single file";
        command = "git log -p -- <file>";
        vars = [
          {
            name = "file";
            generator = "git ls-files";
          }
        ];
      }
      {
        description = "Show a commit";
        command = "git show <ref>";
        vars = [
          {
            name = "ref";
            generator = "git log --oneline -n 30 | awk '{print $1}'";
          }
        ];
      }
      {
        description = "Diff staged vs HEAD";
        command = "git diff --staged";
      }
      {
        description = "Restore a file from HEAD (drop local changes)";
        command = "git restore <file>";
        vars = [
          {
            name = "file";
            generator = "git diff --name-only";
          }
        ];
      }
      {
        description = "Stage interactively";
        command = "git add -p";
      }
      {
        description = "Amend last commit without editing the message";
        command = "git commit --amend --no-edit";
      }
      {
        description = "Switch to a branch";
        command = "git switch <branch>";
        vars = [
          {
            name = "branch";
            generator = "git branch --format='%(refname:short)'";
          }
        ];
      }
      {
        description = "Create and switch to a new branch";
        command = "git switch -c <name>";
        vars = [
          { name = "name"; }
        ];
      }
      {
        description = "Fetch + rebase current branch onto upstream";
        command = "git pull --rebase --autostash";
      }
      {
        description = "Force-push safely (fails if remote moved)";
        command = "git push --force-with-lease";
      }
      {
        description = "Stash with a message";
        command = "git stash push -m '<msg>'";
        vars = [
          { name = "msg"; }
        ];
      }
      {
        description = "Pop most recent stash";
        command = "git stash pop";
      }
      {
        description = "List stashes";
        command = "git stash list";
      }
      {
        description = "Blame a file (with bat pager)";
        command = "git blame <file>";
        vars = [
          {
            name = "file";
            generator = "git ls-files";
          }
        ];
      }
      {
        description = "Find commits that introduced a string (pickaxe)";
        command = "git log -S '<str>' --oneline";
        vars = [
          { name = "str"; }
        ];
      }
      {
        description = "Show files changed in a commit";
        command = "git show --name-status <ref>";
        vars = [
          {
            name = "ref";
            generator = "git log --oneline -n 30 | awk '{print $1}'";
          }
        ];
      }
      {
        description = "Reset last commit, keep changes staged";
        command = "git reset --soft HEAD~1";
      }
      {
        description = "Hard reset to origin/HEAD (DESTRUCTIVE)";
        command = "git reset --hard origin/HEAD";
      }
    ];
  }
  {
    tags = [ "lazygit" ];
    snippets = [
      {
        description = "Launch lazygit TUI";
        command = "lazygit";
      }
    ];
  }
  {
    tags = [
      "jj"
      "jujutsu"
    ];
    snippets = [
      {
        description = "Status (working copy)";
        command = "jj status";
      }
      {
        description = "Log (pretty graph)";
        command = "jj log";
      }
      {
        description = "Describe the current change";
        command = "jj describe -m '<msg>'";
        vars = [
          { name = "msg"; }
        ];
      }
      {
        description = "New empty change on top of @";
        command = "jj new";
      }
      {
        description = "Edit an earlier commit";
        command = "jj edit <rev>";
        vars = [
          {
            name = "rev";
            generator = "jj log --no-graph -T 'change_id.shortest()++\"\\n\"' -n 30";
          }
        ];
      }
      {
        description = "Squash current change into its parent";
        command = "jj squash";
      }
      {
        description = "Fetch from remote";
        command = "jj git fetch";
      }
      {
        description = "Push a bookmark (branch) to git remote";
        command = "jj git push --bookmark <name>";
        vars = [
          {
            name = "name";
            generator = "jj bookmark list -T 'name ++ \"\\n\"'";
          }
        ];
      }
      {
        description = "Undo the last jj operation";
        command = "jj op undo";
      }
    ];
  }
  {
    tags = [ "jjui" ];
    snippets = [
      {
        description = "Launch jjui (jujutsu TUI)";
        command = "jjui";
      }
    ];
  }
  {
    tags = [
      "gh"
      "github"
    ];
    snippets = [
      {
        description = "List my open PRs";
        command = "gh pr list --assignee @me --state open";
      }
      {
        description = "View current branch's PR";
        command = "gh pr view --web";
      }
      {
        description = "Create PR from current branch (prompts)";
        command = "gh pr create --web";
      }
      {
        description = "Check out a PR locally";
        command = "gh pr checkout <num>";
        vars = [
          {
            name = "num";
            generator = "gh pr list --json number,title --limit 30 | jq -r '.[] | \"\\(.number) \\(.title)\"'";
            column = 1;
          }
        ];
      }
      {
        description = "Merge current PR (squash)";
        command = "gh pr merge --squash --delete-branch";
      }
      {
        description = "View latest workflow run";
        command = "gh run list --limit 10";
      }
      {
        description = "Watch a running workflow";
        command = "gh run watch <id>";
        vars = [
          {
            name = "id";
            generator = "gh run list --json databaseId,displayTitle --limit 10 | jq -r '.[] | \"\\(.databaseId) \\(.displayTitle)\"'";
            column = 1;
          }
        ];
      }
      {
        description = "Clone a repo";
        command = "gh repo clone <repo>";
        vars = [
          { name = "repo"; }
        ];
      }
      {
        description = "Rerun a failed run";
        command = "gh run rerun <id> --failed";
        vars = [
          {
            name = "id";
            generator = "gh run list --status failure --json databaseId --limit 10 | jq -r '.[].databaseId'";
          }
        ];
      }
    ];
  }
  {
    tags = [ "act" ];
    snippets = [
      {
        description = "List workflows available to run";
        command = "act -l";
      }
      {
        description = "Run a workflow locally (push event)";
        command = "act -j <job>";
        vars = [
          {
            name = "job";
            generator = "act -l | awk 'NR>1 {print $2}'";
          }
        ];
      }
    ];
  }
]
