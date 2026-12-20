## Caya

These rules apply on work hosts and add to the rules above. Edit them in `data/agents/skills/work/orchestrate/caya.md`. On work hosts, `apm.nix` appends that file to this skill.

- **Data sessions.** Never read the screen of a data session. Follow the data session rule below.
- **Linear.** Follow the Linear rule below, and put its brief line into each brief.

### The data session rule

A data session is a Claude Code session on Amazon Bedrock that reads customer data. Start one only with `hc run --bg --no-notify --rm mise run data-session <customer>`. Linear SE-1687 holds its decisions, and the repo's `AGENTS.md` has the details. Each other session is a normal session, and you are one too.

1. Never read the screen of a data session, and never wait on it: no `hc read`, `hc wait`, `hc attach`, `terminal.peek` or `herdr-app shot`. The screen can show customer data, and your reads go to the Anthropic API.
2. A data session has the label `caya.data=1`. The mise task sets it before Claude Code starts. Since automations PR 149, no hook blocks a screen read of such a terminal. This rule is the only protection. Before a loop over terminals, such as `hc wait --children any`, check each label with `hc get`, and leave out each data terminal.
3. Read only `hc get` and the messages that the data session sends you. To learn its state, ask it for a report with `hc send`. Send to it as to any other session. Your text gets no check.
4. A data session sends text out only with one literal `hc send`. First, Haiku on Bedrock checks the text for customer data. If Haiku blocks the text, the data session gets the reason and writes the text again. Do not ask it to send the blocked content in another way.
5. If `hc get` shows `blocked`, tell the user which pane waits. The user reads the screen.
6. Do not type into a data session with `hc keys`, for example to reload it, because you cannot see its input box. Ask the user to do it.
7. The data guard of the automations repo blocks each Bash command whose text names the data folder of the customer, an `hc send` message included. In a brief or a message, name that folder only in other words, for example "the data folder of the customer".
8. The same guard reads a lone `/` in a command as the root folder, and blocks the command. So type a slash command into a session with `printf` and `fold`, as the table row "Close the session" does.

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

Put this line into the Browser section of each brief:

```md
- A Linear issue goes into the Linear app (`open -a Linear <linear.app url>`), not into terminal-browser. The app takes the focus, so open it only when the user must read the whole issue: before a yes to a new issue, a new description or a status change, when your question depends on the issue text, or when the user asks. Else give the issue id and its URL in the chat.
```
