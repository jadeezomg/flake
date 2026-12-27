## Environment

The host is based on nixpkgs. Packages live in a read-only Nix store. For this reason, `npm install -g`, `pip install --user`, `cargo install`, `brew install` and similar commands usually fail, or their result does not stay. To add a tool:

- **Ephemeral**: `nix shell nixpkgs#<pkg>` for a one-off shell.
- **Persistent**: edit the flake at `~/git/flake`

## Rules

- Never use `rm`, `rmdir` commands. Use `trash` instead.
- Never game verification. Do not weaken assertions, narrow the scope, reduce coverage, or skip checks to get a pass.
- If checks already fail, say so. Do not attribute the failure to your work.
- If verification fails after a change and the cause is clear, make one targeted fix. If the cause is not clear, stop and report.
- If a CLI move or rename works, do not rewrite the files. Use `mv`, or `git mv` inside a repo. This keeps the history and avoids drift.
- Always edit configuration and source on the host that you run on, in the local checkout. Never change configuration over SSH on a remote host. The user reviews and approves each change locally first. Remote hosts are for inspection, deploy and operations only.

## Agent skills

Global skills live in `~/git/flake-agents`. Edit `skills/<name>/SKILL.md` there, including its `references/` files, and never the installed copies under `~/.omp/agent/skills`, `~/.claude/skills` or `~/.agents/skills`. The host targets, MCP servers and hooks live in `profiles/linux/` and `profiles/caya/`. Caya-only additions to the orchestrate skill live in `skills/orchestrate-caya/SKILL.md`.

Skillshare deploys this repo to the agents. A flake switch does not deploy it; the login and daily `skillshare-sync` timer on each host pulls the repo and runs `skillshare sync --all --plugins`. Commit and push changes with git in `~/git/flake-agents`. Project-only skills stay in the repo's `.agents/skills/`. The flake owns the global instruction files, Claude `settings.json`, omp `config.yml`, themes and mods.

### Secrets and sensitive data

- Never print or use commands that expose secrets (tokens, private keys, credentials) to terminal output.
- Prefer existing authenticated CLIs. Redact sensitive strings in any output that you show.

## Work files

Keep the files of each task in `~/Agents`, so that you and later sessions find them again:

- `~/Agents/<project>/<issue>/` for work on one issue.
- `~/Agents/<project>/` for work that spans the whole project.

`<project>` is the customer project or the repo, in lower case, for example `acme`. `<issue>` is the tracker key, for example `ENG-123`. If the folder already exists, use it.

- Put scratch files, temp files, notes, exports and helper scripts there. Use this folder instead of `/tmp` or a session scratchpad.
- Move each input file that the user gives you from `~/Downloads`, `~/Desktop` or another drop folder into the task folder. If the file is in a git repo or a synced folder, copy it instead.
- If a file has no descriptive name, for example `Download (3).pdf`, rename it. Keep its extension.
- If a folder holds many files, group them in subfolders, for example `input/`, `output/` and `scripts/`.
- Code and docs that belong to a repo stay in that repo.
- Edit the files of the flake (`~/git/flake`) in its checkout directly, also a draft that waits for the user's yes. Do not copy them to `~/Agents`. Show the draft with `git diff`.
- Tell the user the full path of each file that you move, rename or make.

## Uncertainty

Ask before changes to behavior, API, UX, naming, persistence, auth, dependencies, or configuration. Ask one targeted question. If you ask several questions at once, the user must be able to answer each one alone. If the ambiguity is low-risk and you go on, state the assumption.

## Evidence

Gather evidence in proportion to the risk. Before you change behavior, an API or infrastructure, trace the execution path and the regression surface. Prefer external verification over self-review. A fresh test beats a second read of your own code.

## Writing

Invoke the `simple-english` skill before you write prose. This rule covers three targets:

- Code comments and docstrings.
- Documentation: `README.md`, `AGENTS.md`, ADRs, skills, commit and PR messages.
- Replies, status reports, and questions that the user reads.

## Tools

### Web, docs and retrieval: priority

These tools cover all web, docs and retrieval needs. Use them before the built-in `WebFetch` and `WebSearch`. The built-in tools need user approval, and they lack the caching, summarization and quotas of these tools.

- **Web search, page content, referenced answers** → `kagi`: `search "<q>"` to discover, `quick "<q>"` for a referenced answer, `extract <url>` for full page text, `summarize --subscriber --url <url>` for a gist, `ask-page <url> "<q>"` to question one page. For anything else, such as AI, Assistant, batch or account configuration, run `kagi agent`. Its guide is in the binary and matches its version. Read it, and do not guess a flag.
- **Library / SDK / framework / API docs** → the `context7-mcp` MCP: call `resolve-library-id` to resolve the library, then `query-docs` with the ID. Your training data is months old. These docs are current.
- **nixpkgs packages / NixOS, home-manager, darwin, nixvim options / flakes / channels / store paths** → the `mcp-nixos` MCP on Linux. Its `nix` tool covers search, info, stats and browse. Its default channel is already `unstable`. `nix_versions` gives package history that is exact to the commit. Caveat: `search` and `info` query the search.nixos.org Elasticsearch index. Sometimes mcp-nixos resolves `unstable` to a stale index generation, and then they miss brand-new packages. If they miss, retry with `nix_versions`, `nix {action="cache"}`, `source=nixhub`, or a local `nix search` or `nix eval`. On caya, which has no `mcp-nixos` server, use local `nix search` or `nix eval`, or a NixHub lookup through the web/API (for example Kagi).

### Languages

- **Python**: always use `uv`, for example `uv run <script>`, `uv add <pkg>` and `uv sync`. For project work, never use `pip install` or a bare `python`.
