[
  {
    tags = [
      "llm"
      "agent"
      "sandbox"
      "nono"
    ];
    notes = [
      "Single sandboxed entry point for every coding agent. Per-agent identity"
      "(claude, pi, omp), broker-injected creds, Co-Authored-By trailer."
      "Implementation: lib/nono-profiles.nix. ADR: docs/adr/0001-nono-as-single-sandboxing-system.md."
    ];
    snippets = [
      {
        description = "List available agents";
        command = "agent ls";
      }
      {
        description = "Launch an agent in its sandbox (foreground TUI)";
        command = "agent <agent>";
        vars = [
          {
            name = "agent";
            generator = "agent ls";
          }
        ];
      }
      {
        description = "Pass arguments through to the agent";
        command = "agent <agent> <args>";
        vars = [
          {
            name = "agent";
            generator = "agent ls";
          }
          { name = "args"; }
        ];
      }
      {
        description = "One-line summary of running sessions (banner-friendly)";
        command = "agent status";
      }
      {
        description = "Verify keyring, podman, profiles";
        command = "agent doctor";
      }
      {
        description = "List running / detached sandbox sessions";
        command = "agent ps";
      }
      {
        description = "Attach to a detached session (Ctrl-] d to detach)";
        command = "agent attach <session>";
        vars = [
          {
            name = "session";
            generator = "nono ps --json 2>/dev/null | jq -r '.[].session_id'";
          }
        ];
      }
      {
        description = "Stop a running session";
        command = "agent stop <session>";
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
      "llm"
      "claude"
    ];
    notes = [
      "Claude Code CLI — direct (unsandboxed) invocations. For sandboxed runs use"
      "`agent claude` from the agent-dispatcher cheat above."
    ];
    snippets = [
      {
        description = "Start an interactive session (cwd as context)";
        command = "claude";
      }
      {
        description = "One-shot query, non-interactive";
        command = "claude -p '<prompt>'";
        vars = [
          { name = "prompt"; }
        ];
      }
      {
        description = "Resume the previous conversation";
        command = "claude -c";
      }
      {
        description = "Resume a conversation (pick from list or pass id)";
        command = "claude -r";
      }
      {
        description = "Specify model explicitly";
        command = "claude --model <model>";
        vars = [
          {
            name = "model";
            generator = "echo \"claude-sonnet-4-5;claude-opus-4-5;claude-haiku-4-5\" | tr ';' '\\n'";
          }
        ];
      }
      {
        description = "Pipe file contents as prompt";
        command = "cat <file> | claude -p '<prompt>'";
        vars = [
          {
            name = "file";
            generator = "fd --type f";
          }
          { name = "prompt"; }
        ];
      }
    ];
  }
  {
    tags = [
      "llm"
      "pi"
    ];
    snippets = [
      {
        description = "Ask Pi a one-shot question";
        command = "p <question>";
        vars = [
          { name = "question"; }
        ];
      }
      {
        description = "Pipe command output into Pi shortcut";
        command = "<command> | p <question>";
        vars = [
          {
            name = "command";
            generator = "echo \"just list\"";
          }
          {
            name = "question";
            generator = "echo \"what is this\"";
          }
        ];
      }
    ];
  }
  {
    tags = [
      "docs"
      "man"
      "bat"
    ];
    notes = [
      "Man page viewer with syntax highlighting via bat."
    ];
    snippets = [
      {
        description = "man page via bat (syntax-highlighted man)";
        command = "MANPAGER='sh -c \"col -bx | bat -l man -p\"' man <cmd>";
        vars = [
          { name = "cmd"; }
        ];
      }
    ];
  }
]
