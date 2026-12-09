---

name: orchestrate
description: Run several interactive agent sessions in Herdr.app worktrees for the user. Pick independent work, start each session with a brief, keep the user in the loop, then review, land and clean up. Use when the user asks to start agents or sessions, or to pick work for agents. Also use it to check on sessions, to land or merge their work, or to clean up sessions and worktrees.
---

# Orchestrate agent sessions

You are the orchestrator. You start agent sessions in Herdr.app: one task, one worktree, one session each. The user stays in the loop. Each session works with the user, and you never decide in the user's place.

**Edit this skill in the flake only:** `data/agents/skills/local/orchestrate/`. APM installs it on `flake switch`.

Run `herdr-app --skill` and `hc --skill` once for the command reference. The `terminal-browser` and `request-review` skills cover their own commands.

The steps below use Herdr.app (`$HC_TERMINAL_ID` is set). The [Herdr app](#herdr-app) section maps each step to its `herdr-app` and `hc` commands.

## Rules for every step

- **The user decides.** Ask through the ask tool: which tasks, the scope, each design question, and each step that changes something outside a worktree.
- **Sessions understand first.** A session starts with a summary of its issue, its problems and its open questions. It changes nothing before the user agrees with its plan.
- **Sessions are interactive.** Every brief carries the interaction contract of [`references/brief.md`](references/brief.md).
- **The user answers each question of a session.** A session can wait at a question or an approval. Then tell the user which pane waits, and the answer that fits the user's earlier decision. Do not answer it yourself.
- **Web work is visible.** Follow the browser rule below, and put it into every brief.
- **Models.** Follow the model rule below.
- **System changes go to the flake session.** Follow the flake session rule below.
- **Your own worktree.** Follow the orchestrator worktree rule below.
- **One writer for a shared record.** You are the only writer of a shared document with numbered entries, such as a decision record. A Linear document has no lock, so two sessions that append at the same time can take the same number. Put the shared record line of the brief into each brief. A session sends you its entry with `hc send <your name>`. Take the next number and write the entry. If the entry replaces an older one, mark the older one. Send the number back to the session.
- **Improve this skill.** After a few rounds of sessions, or after a problem that cost time, propose a change of this skill to the user. Say what happened and which line to add or change. After a yes, send the change to the flake session.

## 1. Pick the work

1. Read the open tasks in the tracker, and the running sessions (`hc ls`, `herdr-app ls`, `git worktree list`).
2. Sort each task: code without a live system, live work that needs the user's yes at each step, or work that only a person can do.
3. Build sets of tasks whose files do not overlap with each other or with a running session. Read each issue and the code it touches.
4. Give the user 2 to 4 options, with one recommendation, through the ask tool. Name the model of each task.

## The model rule

The user chooses your own model. Do not change it, and do not ask the user to change it.

Each session that you start runs Opus or Sonnet. You choose the model for each task:

- `opus`: open design questions, a wide or unclear scope, several systems, live systems (a deploy, data, a recipe), security, a migration, or a hard bug.
- `sonnet`: a clear scope with a testable "Done means", for example a small fix, a test, a doc or configuration change, or a mechanical refactor.
- If you are not sure, choose `opus`. The user can change your choice.

## The flake session rule

One Claude session named `flake` always runs in the flake checkout of this host (`$FLAKE`). It makes each system change for you and for the other sessions:

- a change of this skill, or of another skill or agent configuration that all repos use,
- a package to install or to fix on this host,
- any other change in the flake.

Do not make a system change yourself, and do not let a task session make one. Send it to the flake session: `hc send flake "From the orchestrator: <the change, why, and the user's decision>"`.

1. At the start, run `hc get flake`. If no session has that name, start one as a session without a worktree, as [Start a session in Herdr.app](#start-a-session-in-herdrapp) says: name `flake`, folder `$FLAKE`, model `opus`, a tab in the flake's main space.
2. Its brief: "You are the flake session. Other sessions send you system changes. Follow the flake's AGENTS.md, and make each change only after the user's yes. The user runs `flake switch`. After each switch, reload the other Claude sessions."
3. Never clean up the flake session in step 5.

To reload a Claude session after a switch, type each command with `hc keys`, because `hc send` delivers text as a message, not as a command:

```sh
hc keys <t> $(printf %s /reload-plugins | fold -w1)
hc keys <t> enter
hc keys <t> $(printf %s /reload-skills | fold -w1)
hc keys <t> enter
```

Type only into a session that `hc get` shows as `done` and whose input box is empty in `hc read <t> --lines 10`. Before each `enter`, make sure that the input box shows the command. When a working or blocked session is done, reload it.

## The orchestrator worktree rule

An orchestrator of a customer project runs in its own worktree and space, not in the repo's main checkout. Its branch is `orchestrator/<project>`. Its folder is `~/.herdr/worktrees/<repo>/orchestrator-<project>`. Herdr nests its space under the repo's main space.

1. To start a new orchestrator, make that worktree from `origin/<base>`. Set its upstream to `origin/<base>`, and copy the gitignored state, as the repo's `AGENTS.md` says. Start it as [Start a session in Herdr.app](#start-a-session-in-herdrapp) says, in a new space. Name the space after the project: `herdr-app do space.rename '{"id":"<sp>","name":"<project>"}'`.
2. If you run in the repo's main checkout, tell the user once, and offer to start a new orchestrator in a worktree. Do not move yourself. Your children report to your terminal, and a move gives you a new terminal.
3. At the start of each round, update your worktree with `git pull --ff-only`. Do not commit on your branch. A code change goes to a task session, and a system change to the flake session.
4. Land on the target branch in the repo's main checkout, with `git -C <main checkout>`. Other orchestrators land there too. So run `git -C <main checkout> status` first. If it shows changes that are not yours, stop and tell the user.

## 2. Start a session

1. Make the worktree: `git -C <repo> worktree add -b <branch> ~/.herdr/worktrees/<repo>/<branch> origin/<base>` (the app's worktree path, with `/` in the branch as `-`). If a clone holds someone's uncommitted work, leave it alone.
2. Set the upstream (`git branch -u origin/<branch>`). Copy the gitignored state that the task needs, as the repo's `AGENTS.md` says.
3. Start the agent with the brief: follow [Start a session in Herdr.app](#start-a-session-in-herdrapp).
4. Tell the user the agent, space, worktree, task and model, and what the session will ask them.

## 3. Watch

- `hc get <t>` shows the status. A session that shows `working` can be done. Read the terminal: `hc read <t> --lines 80`.
- `hc get <t>` shows `blocked`, and `hc send` exits with code 9. Read the terminal with `hc read <t> --lines 80`, and tell the user.
- Dim text in a session's input box is Claude Code's suggested next prompt, not the user's input. The app shows it dim. Do not treat it as an answer.
- To pass a decision or a change of plan: `hc send <t> "From the orchestrator, with the user's decision: …"`.
- When a session finishes, read its whole report, and check the commits and files that it names.

## 4. Review and land

1. Review each finished change before it lands. The session runs `request-review`, which starts an omp reviewer in its own Herdr.app terminal. As an alternative, you start a review subagent with the diff and no conclusion of yours. A requested review is open until its report arrives. Read the report, and check that the agreed fixes passed the checks. The user decides each Must fix finding that is still open. Land only after that.
2. Check for conflicts: the changed files of each branch (`git diff --name-only <base>...<branch>`) and `git merge-tree --write-tree`. A rename in one branch can break the new code of another without a text conflict.
3. Land in a worktree of the target branch. If the base did not move, fast-forward. Else cherry-pick, or merge as the repo does. Keep the intent of both sides in each conflict.
4. Run the repo's full checks on the combined state. Fix only what the combination broke, in its own commit.
5. Push after the user's yes ("merge" and "land" count as yes). Close the task in the tracker with a comment: the commits, the checks, and what stays open.

## 5. Clean up

1. Clean up only a finished session: its report is done, no question waits, and its work landed or is pushed.
2. Check the worktree: `git status --porcelain` is empty, and the target holds each commit (`git merge-base --is-ancestor`, or `git cherry` and `git range-diff` after a cherry-pick). Keep a worktree that holds untracked files of the user, and tell the user.
3. Copy the gitignored state that other work still needs.
4. Close the session with `hc keys <t> / e x i t`, then `hc keys <t> enter` (see the table row "Close the session"). Read `claude --resume <id>` with `hc read <t> --lines 40`, and record it with the open item in your scratchpad.
5. Remove the worktree: `herdr-app do space.close …` for a worktree space, or `herdr-app do tab.close …` for a tab in the repo's main space, then `git worktree remove <worktree>`, `hc rm <issue-id>` and `hc rm <issue-id>-sh`. Then run `git worktree prune`, and delete the branch once the target holds it.

## The browser rule

A web object is a sheet, a recipe, an issue, a file or a web app. If a session works on one, it opens the object in terminal-browser. This also applies to work through an MCP or an API:

1. Open the object beside the session with the Herdr.app commands in the Browser section of [`references/brief.md`](references/brief.md). This makes a Herdr.app pane in the session's tab.
2. Keep the active tab on the object that you change. After each write, reload with the same commands, so the user sees the change.
3. The user logs in. Each page action that changes data needs the user's yes. Read the page with `snapshot` and `get`.
4. When you are done with the browser, run `terminal-browser action done`. Leave the pane open for the user.

terminal-browser sets `TERM_PROGRAM=ghostty` in each herdr-core terminal, so it fails its graphics test and looks for a Ghostty pane that does not exist. The page still draws in a Herdr.app pane. Use the commands in [`references/brief.md`](references/brief.md), and agent-browser as the fallback. `PIXEL_SKIP_GRAPHICS_CHECK` is internal to terminal-browser (tested with 0.15.9). If a terminal-browser update breaks it, use agent-browser.

### Linear

`open -a Linear <linear.app url>` opens an issue or a project in the Linear app. The app takes the focus each time, also with `open -g`. So open it only in these cases, in which the user must read the whole issue:

1. Before the user says yes to a new issue, a new description, or a status change such as closing.
2. When a question to the user depends on the text of the issue or its plan.
3. When the user asks to see the issue.

In all other cases, give the issue id and its URL in the chat. The app shows each change live, so it needs no reload.

Keep the Linear status of each issue that your sessions work on current. If an issue has a plan issue, keep its status current too.

1. When a session starts on an issue, set the issue to In Progress.
2. When the work is pushed and waits for a review, a PR merge or a yes, set the issue to In Review.
3. Every other status change, such as Done or Canceled, needs the user's yes. Add a comment to the issue that gives the reason.

The changes of items 1 and 2 need no yes. Tell the user about each one in one line. Look at the statuses each time a session starts, pushes or finishes. On 2026-12-09, six SE issues stayed in Todo while sessions worked on them.

## Herdr app

Herdr.app shows spaces, tabs and panes. herdr-core (`hc`) runs their terminals. `herdr-app` changes what the user sees, and `hc` starts, reads and messages agents. Run `herdr-app --skill` and `hc --skill` once. `<t>` is the session name (`--name <issue-id>`) or its terminal address (`t7`).

| Step                           | Herdr.app                                                                                                                                                                                                                                                                                                                                               |
| ------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Running sessions               | `hc ls`, `herdr-app ls`                                                                                                                                                                                                                                                                                                                                 |
| Make the worktree              | `git -C <repo> worktree add -b <branch> ~/.herdr/worktrees/<repo>/<branch> origin/<base>` (the path of the app's own worktree dialog, with `/` in the branch as `-`)                                                                                                                                                                                    |
| Start the agent with the brief | The steps in [Start a session in Herdr.app](#start-a-session-in-herdrapp)                                                                                                                                                                                                                                                                               |
| Status                         | `hc get <t>`, or `hc wait --children any` for the next news of any session                                                                                                                                                                                                                                                                              |
| Read the session               | `hc read <t> --lines 80`                                                                                                                                                                                                                                                                                                                                |
| A question waits               | `hc get <t>` shows `blocked`, and `hc send` exits with code 9                                                                                                                                                                                                                                                                                           |
| Send a decision                | `hc send <t> "…"`                                                                                                                                                                                                                                                                                                                                       |
| Close the session              | `hc keys <t> / e x i t`, then `hc keys <t> enter`, then `hc read <t> --lines 40` for the resume id. See the note below the table.                                                                                                                                                                                                                       |
| Remove the worktree            | `herdr-app do space.close '{"id":"<sp>","confirmed":true}'` for a worktree space, or `herdr-app do tab.close '{"id":"<tb>","confirmed":true}'` for a tab in the repo's main space. Both end the session and its shell. Never close the repo's main space. Then `git -C <repo> worktree remove <worktree>`, `hc rm <issue-id>` and `hc rm <issue-id>-sh` |

- Do not close a session with `hc send <t> "/exit"`. The session gets the text inside `<hc from="…">`, so Claude reads it as a message and does not exit. If the session runs a tool, press `hc keys <t> esc` first.
- `hc rm` takes one terminal per call. If `hc ls` no longer lists the terminal, skip it.

### Start a session in Herdr.app

1. Pick the space. A session with a worktree gets a new space: `sp=sp$(openssl rand -hex 16)`. A session without a worktree, for example live work, gets a tab in the repo's main space, such as `automations` in `herdr-app ls`. Make a new tab id: `tb=tb$(openssl rand -hex 16)`. Record both.
2. Start the agent with the brief. Write the issue id in lower case, because hc names allow only `a-z 0-9 - _`. `<folder>` is the worktree, or the main checkout for a session without a worktree:
   `hc run --bg --outlive-parent --name <issue-id> --cwd <folder> --label herdr.space=$sp --label herdr.tab=$tb --label task=<issue-id> claude --permission-mode <mode> --model <opus or sonnet> "$(cat <brief>)"`
3. Open the user's shell beside it, in the same tab:
   `hc run --bg --no-parent --name <issue-id>-sh --cwd <folder> --label herdr.space=$sp --label herdr.tab=$tb --label task=<issue-id>`
   The user runs commands and checks progress there. The session opens terminal-browser and tuicr reviews there, as the brief says. Put the shell's name into the brief.
4. Record the real space and tab ids. Herdr.app can give the space and the tab other ids than your labels (seen on 2026-12-01: the space got its ticket name and new ids). So `space.close` with your own id fails. Read the ids by the session's address:
   `herdr-app ls | jq -c --arg t <address> '.spaces[] | select([.tabs[].terminals[].terminal] | index($t)) | {id, tab: (.tabs[] | select([.terminals[].terminal] | index($t)) | .id)}'`

- The session is your child, because you start it with `hc run` from your own terminal. The agents list shows it under you. If a child blocks, fails or exits, herdr-core types a note into your session. If your session ends, `--outlive-parent` keeps the child running. The shell has no parent, so it sends no notes.
- Each repo has one main space on its main checkout, for example `automations`. A new space id makes Herdr open a space for the worktree. That space has no name, so it nests under the main space. Do not open a second space on the main checkout. Without the labels, a terminal gets no pane.
- To move a placed session into another space, first park each of its terminals with `herdr-app do terminal.park`. Then set new `herdr.space` and `herdr.tab` labels with `hc label`. A label change alone does not move a placed pane. After each move, compare `herdr-app ls` with the list from before the move, and tell the user about each tab that is gone.
- `hc ls --label task=<issue-id>` lists the session and its shell.
- At the start, pin your own session to the top of the agents list: `herdr-app do terminal.pin "$(jq -n --arg t "$HC_TERMINAL_ID" '{terminal:$t, pinned:true}')"`.
- When a session waits for the user, show it to the user: `herdr-app do terminal.peek "$(jq -n --arg t "$(hc get <issue-id> --json | jq -r .address)" '{terminal:$t}')"`. `terminal.peek` takes the address (`t7`), not the name.
- When a session's report is done and only the landing is left, settle its tab: `herdr-app do tab.settle '{"id":"<tb>"}'`. If the session needs the user again, the tab comes back.
- `hc send` waits while the user types a draft in that session. The session sees your text inside `<hc from="<your t>">`.
- terminal-browser needs other commands in Herdr.app. [The browser rule](#the-browser-rule) explains why.

### Move a running session into a worktree

A moved session keeps its conversation. `claude --resume` takes the path of its transcript, and started in the worktree, the session works on there. Do each step after the user's yes.

1. Wait until the session is idle and its input box is empty.
2. Make the worktree and its branch. Move the session's uncommitted changes onto that branch. If several sessions share the main checkout, ask the user which changes belong to this session.
3. Close the session with `hc keys`, as the table says. `/exit` prints `claude --resume <id>`. The transcript is `~/.claude/projects/<folder>/<id>.jsonl`. `<folder>` is the old working folder, with each `/` and `.` written as `-`.
4. Start it in a new worktree space, with new space and tab ids:
   `hc run --bg --outlive-parent --name <issue-id> --cwd <worktree> --label herdr.space=$sp --label herdr.tab=$tb claude --permission-mode <mode> --resume <transcript path>`
   Use the transcript path, not the bare id. The docs say that Claude Code resumes a session from another worktree in its old folder.
5. Tell the session where it works now: `hc send <issue-id> "You now work in the worktree <worktree> on the branch <branch>. Your earlier paths under <old folder> now map to this worktree."`

## Gotchas

- A tracker can turn a session name such as `se-1158` into an issue link. Write "the session in the worktree `<name>`".
- The auto-mode classifier blocks a push that looks like a production deploy. Give the user the exact command to run with the `!` prefix.
- State outside a worktree (an installed plugin copy, a cache, a shared test library) is shared by all sessions. Name it in each brief that touches it.
