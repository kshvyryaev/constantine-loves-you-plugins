---
name: setup
description: >
  Checks that the four skill packs behind the code pipeline are installed and usable (superpowers,
  andrej-karpathy-skills, ponytail, lavish-axi) and installs the missing pieces with consent.
  Use when user says "set up the code plugin", "code setup", "check the code plugin dependencies",
  "install the packs for code", "update the code packs", "настрой плагин code", "проверь зависимости
  code", "установи паки для code", "обнови паки code", or when code:plan, code:write or code:review
  stopped on a missing pack.
  Don't use when: the user wants a task planned (use code:plan), code written (use code:write),
  code reviewed (use code:review), or some other tool or plugin installed (no skill here covers it;
  say so).
argument-hint: "[update]"
metadata:
  version: 1.0.0
  author: kshvyryaev
---

# code:setup

> Version: 1.0.0 | Date: 2026-12-08

Role: dependency checker and installer for the `code` pipeline. Output: a status table of the four packs and, after consent, the missing pieces installed. Reply in the user's language.

## Critical rules

1. **Consent first.** Show the exact command and get an explicit yes before any install or update.
2. **One install form per pack.** Keep the form already present (plugin, bare skill, CLI); never add a second form of the same pack.
3. **Update only on the `update` argument.** Updating a bare skill replaces the local copy, hand edits included: say so and ask per pack.
4. **The pack's README is the source of truth** for commands. The hints below are a starting point and may be stale.
5. **Install only the four packs.** Never edit the user's instruction files, hooks or pack settings.

## Contract

| Element | Value |
|---|---|
| Trigger | The user asks to set up, check or update the `code` plugin's packs; or another `code:` skill stopped on a missing pack |
| Inputs | Optional argument `update` |
| Preconditions | The session's available-skills list is visible to you. For CLI checks and installs: a shell with network access and the installer the pack's README names (the client's plugin manager, or a Node.js package runner). Without a shell, run step 1 only and mark the other columns `UNKNOWN` |
| Done | A run in a fresh session shows all four rows `OK` |
| Stop | The user declines a command (the row stays `MISSING`; report which stage it blocks); an install fails twice |
| Boundaries | No uninstalling, no pack configuration, no planning or coding: hand over to `code:plan` once all rows are `OK` |

## Packs

| Pack and repository | Required pieces | Present when | Blocks | Install hint |
|---|---|---|---|---|
| superpowers — https://github.com/obra/superpowers | Skills for brainstorming, plan writing, subagent-driven execution, verification, requesting and receiving code review | Skills named `superpowers:...` covering each purpose | plan, write, review | Plugin `superpowers` from the client's official marketplace |
| andrej-karpathy-skills — https://github.com/multica-ai/andrej-karpathy-skills | Guidelines skill | A skill whose name contains `karpathy` | write, review | Plugin `andrej-karpathy-skills` from the repository's own marketplace |
| ponytail — https://github.com/DietrichGebert/ponytail | Coding skill and review skill | Leaf names `ponytail` and `ponytail-review`, with or without a `ponytail:` prefix | write, review | Plugin `ponytail` from the repository's marketplace, or its skills through `npx skills add` |
| lavish-axi — https://github.com/kunchenguid/lavish-axi | Skill and the `lavish-axi` CLI | A skill named `lavish`; `command -v lavish-axi` succeeds | plan | Skill through `npx skills add`; CLI through `npm install -g lavish-axi` |

A name with a `pack:` prefix means the plugin form; a bare name means the bare-skill form.

## Supervision

You supervise: dispatch, track, verify. The work itself runs in subagents.

- **Brief** each subagent with: goal, scope and files, skills to load by name (subagents inherit none), constraints, return format and size limit.
- **Dispatch** independent subagents in parallel, in the background where the client supports it. Keep a task list with one item per subagent.
- **Watch.** With each batch set a wake-up timer for its expected duration (for example a background timer). If it fires before a subagent has reported, inspect that subagent's latest progress: still producing new work → extend once; idle, looping or waiting on a question → stop it and re-dispatch only the unfinished part to a fresh subagent, stating what is already done. After two failed attempts on the same item, stop and report to the user.
- **Keep state in files**, not in memory (spec, plan, visual, diff, status table): subagent results are summaries; re-read the task list before each phase.
- **No subagent capability on this client:** run the stage inline and say so in the report.

## Workflow

Copy this checklist into your reply and update it after each step. Do not finish while an item is open; if you must stop, name the open items and why.

```text
- [ ] 1 Skills checked    - [ ] 2 CLIs checked, table shown    - [ ] 3 Commands resolved
- [ ] 4 Consent recorded  - [ ] 5 Installs run                 - [ ] 6 Restart requested / all OK
```

1. **Check skills yourself.** For each pack look up the "Present when" marker in the session's available-skills list, matching the skill description against each required piece. Checkpoint: every required piece is marked present or missing, with the install form.
2. **Check CLIs in one subagent.** Brief: read-only; list installed plugins with the client's plugin manager (Claude Code hint: `claude plugin list --json`), run `command -v lavish-axi` and `lavish-axi --version`; return at most 10 lines `pack | installed form | version | missing pieces | action`. Checkpoint: merged with step 1 you have exactly four rows; show the table. All `OK` and no `update` → go to step 6.
3. **Resolve commands in one subagent.** Brief: for each row that is not `OK` (with `update`: every row) read the pack's README at its repository URL and return `pack | exact command | README section`, at most 15 lines, for the form already present; when no form is present, return each form the README offers with a one-line trade-off. Checkpoint: every such row has a command quoted from the README, or the hint marked `UNVERIFIED` because the README was unreachable.
4. **Ask consent yourself** (subagents cannot ask). Show the commands in one message; for a pack with no form present let the user choose the form. Checkpoint: an explicit yes or no per command.
5. **Install in subagents**, one per approved pack, in parallel. Brief: run exactly the approved command; return `pack | command | exit status | last error line`. A command only the user can type in the client goes to the user verbatim instead. Checkpoint: each command exited 0 or its error line is in the report.
6. **Confirm.** If this run installed anything, the new skills load only at session start: tell the user to restart the session or reload plugins and run `code:setup` again, and report `PENDING RESTART`. Checkpoint: only a run that installed nothing and shows four rows `OK` is done; then name `code:plan` as the next step.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| The install succeeded but the skill is not in the available-skills list | Skills load at session start | Restart the session or reload plugins, then re-run `code:setup` |
| A pack shows up twice (for example `ponytail` and `ponytail:ponytail`) | Two install forms coexist | Do not fix silently: show both, ask which to remove, give the removal command from the README |
| An `npx` or `npm` command fails before reaching the package | A shell hook or proxy rewrites the command, or Node.js is missing | Run it through the wrapper's raw mode, or give the command to the user to run in their own terminal |

## Examples

Input: `/code:setup` in a session with the superpowers plugin, a bare `ponytail` skill, a bare `lavish` skill and the CLI. Output:

```text
pack                   | installed form   | version | missing pieces   | action
superpowers            | plugin           | 7.0.2   | none             | OK
andrej-karpathy-skills | none             | -       | guidelines skill | install, choose plugin or bare skill
ponytail               | bare skill       | -       | review skill     | install the review skill as a bare skill
lavish-axi             | bare skill + CLI | 0.1.84  | none             | OK
```

followed by the two commands resolved from the READMEs and one consent question.

Input: `/code:setup update` with all rows `OK`. Output: the same table, then per pack the update command from its README, a warning for each bare skill that local edits will be replaced, and one consent question.
