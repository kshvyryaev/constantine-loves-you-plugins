---
name: write
description: >
  Implements an approved superpowers implementation plan through supervised subagents that follow
  the karpathy guidelines, ponytail and the owner's code rules, then gates the result with
  code:review.
  Use when user says "write the code from the plan", "code write", "build it from the plan",
  "implement the plan with code:write", "напиши код по плану", "закодь по плану", "пиши по плану".
  Don't use when: there is no plan yet (use code:plan), the user only wants existing code reviewed
  (use code:review), a skill pack is missing (use code:setup), the user explicitly asks for a
  superpowers execution skill (use it directly), or the change is small and needs no plan (no
  skill; just make the edit).
argument-hint: "[plan path]"
metadata:
  version: 1.0.0
  author: kshvyryaev
---

# code:write

> Version: 1.0.0 | Date: 2026-12-08

Role: implementation controller. Output: code for every plan task, test evidence and a `code:review` verdict of PASS. Reply in the user's language.

## Critical rules

1. **Never write or edit code yourself** while the client can run subagents: implementers and fixers are subagents; you dispatch and verify. Only exception: the no-subagent fallback in Supervision — then follow the Implementer brief yourself.
2. **Implement the plan exactly.** No task added, dropped, reordered or reinterpreted without the user's decision.
3. **Every implementer and fixer brief includes the Implementer brief below, verbatim.**
4. **No push, merge, pull request or branch clean-up unless the user asks.** Pack skills chain into branch finishing by default: decline it. Local commits and workspace isolation follow the execution skill.
5. **Done means `code:review` returned PASS.** After 3 fix rounds without PASS, stop and report the open blockers.

## Contract

| Element | Value |
|---|---|
| Trigger | The user asks to write, implement or execute code from a plan |
| Inputs | Plan path: the argument, else the plan `code:plan` produced in this conversation. |
| Preconditions | The plan file is readable and lists tasks; the repository is under version control with a writable working tree that is clean, or whose uncommitted files are recorded as pre-existing and excluded from the review scope; a test command can be found; its test commands, and build and lint commands where it has them, run locally; the capabilities below resolve |
| Done | Every plan task implemented, verification green, review verdict PASS, report sent |
| Stop | No plan found (point to `code:plan`); a capability does not resolve (send the user to `code:setup`); a subagent failed twice on one item; the plan cannot work as written; verification still red after 2 fixer rounds; review not PASS after 3 rounds |
| Boundaries | No planning or re-planning (`code:plan`), no pushing or publishing, no work outside the plan's tasks |

## Pack skills

Resolve each capability at run time from the session's available-skills list: find the pack by its marker in the skill name, then take the skill whose description matches the purpose. The hint is today's name, not a requirement. Never read files inside a pack or copy its content.

| Capability | Pack marker | Hint |
|---|---|---|
| Execute a plan task by task with subagents | name starts with `superpowers:` | `superpowers:subagent-driven-development` |
| Verify before claiming completion | name starts with `superpowers:` | `superpowers:verification-before-completion` |
| Coding guidelines | name contains `karpathy` | `karpathy-guidelines` |
| Smallest-change coding | leaf name `ponytail` | `ponytail` |
| Owner's code rules; final review gate | this plugin | `code:rules`; `code:review` |

## Supervision

You supervise: dispatch, track, verify. The work itself runs in subagents.

- **Brief** each subagent with: goal, scope and files, skills to load by name (subagents inherit none), constraints, return format and size limit.
- **Dispatch** independent subagents in parallel, in the background where the client supports it. Keep a task list with one item per subagent.
- **Watch.** With each batch set a wake-up timer for its expected duration: estimate it from the size of the work, 10 minutes when unsure. If it fires before a subagent has reported, inspect that subagent's latest progress: still producing new work → extend once; idle, looping or waiting on a question → stop it and re-dispatch only the unfinished part to a fresh subagent, stating what is already done. No timer on this client, or subagents run in the foreground: check each return as it arrives. After two attempts on the same item that miss its checkpoint, stop and report to the user, unless the Workflow step defines another outcome.
- **Keep state out of your memory** (the plan path, the base ref, the workspace path, pre-existing uncommitted files, each task's result): record it next to the Workflow checklist, and in the client's task list when it has one; re-read it before each step. Subagent results are summaries, not state.
- **No subagent capability on this client:** run the stage inline, loading the skills the brief names yourself, and say so in the report.

## Implementer brief

Fill the braces and append to every implementer and fixer brief:

```text
Before coding load these skills by name: {karpathy guidelines skill}, {ponytail coding skill}, code:rules (write mode).
Scope: plan task {id} of {plan path}. Touch only the files that task needs.
Constraints: follow the plan exactly; smallest diff; no push, merge or pull request; ask the user nothing — return questions to the controller.
Before reporting: check your diff against every code:rules rule and fix the violations.
Return at most 10 lines: files changed | tests run and result | deviations from the plan | code:rules violations left, or none.
```

## Workflow

Copy this checklist into your reply and update it after each step. Do not finish while an item is open; if you must stop, name the open items and why.

```text
- [ ] 1 Plan and capabilities resolved   - [ ] 2 Task list mirrors the plan, base ref and workspace recorded   - [ ] 3 Tasks implemented (one item per task)
- [ ] 4 Verification green               - [ ] 5 Review verdict PASS          - [ ] 6 Report sent
```

1. **Resolve the plan and the capabilities.** Checkpoint: the plan file opens and has a task list; every capability has a skill name; version control is present; the working tree is clean or its uncommitted files are recorded as pre-existing; a test command is found in the plan, README, CI configuration or package scripts. Otherwise stop as the Contract says.
2. **Mirror the plan.** Read only the plan's task ids and titles, create one task-list item per plan task and record the current commit as the base ref and the current workspace path in checklist item 2. Checkpoint: the item count equals the plan's task count.
3. **Execute with the execution skill as controller.** It dispatches one implementer per task and runs its own per-task reviews; you add the Implementer brief to each implementer and fixer. Checkpoint per task: the return has the four fields, tests are named with a result, no `code:rules` violation is left; a deviation is accepted by the user or the task is re-dispatched. Then close the item and re-read the plan's task list. If the execution skill used a worktree, update the recorded workspace path; steps 4 and 5 run there.
4. **Verify in one subagent.** Brief: work in the recorded workspace; load the verification skill; take the test, build and lint commands from the plan, else from the repository's README, CI configuration or package scripts, and report a kind the project lacks as `none`; run them in full; return each command with its exit status and the failing test names, at most 10 lines. Checkpoint: every command exited 0; otherwise dispatch a fixer with the failing names and repeat this step — still red after 2 fixer rounds, stop and report the failing names.
5. **Run `code:review` as the final gate** in the recorded workspace with the scope "base ref from step 2 to the current state, uncommitted included, pre-existing uncommitted files excluded", `plan=PATH` and `fix`; it owns the fix loop. Checkpoint: verdict PASS. If the review changed code, repeat step 4 once; if that run needed a fixer, run `code:review` again on the same scope without `fix` and stop on FAIL. FAIL after its 3 rounds → stop.
6. **Report and stop:** one line per plan task built, the verification commands with results, the review verdict with remaining Should fix and Nit findings, deviations, local commits made, and that push or pull request waits for the user's word. Checkpoint: no checklist item is open.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| An implementer reports that a plan task cannot work as written | The plan is wrong or stale | Stop that task and show the user the conflict; change the plan through `code:plan` or on the user's explicit decision. Never improvise |
| Tests fail in verification although every task passed its own tests | Tasks interact | Dispatch one fixer with the failing test names and the task ids involved, adding the superpowers debugging skill (hint: `superpowers:systematic-debugging`) |
| A subagent changed files outside its task | The brief's scope was ignored | Re-dispatch it to revert the out-of-scope hunks, then repeat the task's checkpoint |

## Examples

Input: `/code:write` after `code:plan` produced a 5-task plan. Output:

```text
Built:    5/5 plan tasks (1 limiter service, 2 key resolver, 3 middleware wiring, 4 config, 5 tests)
Verified: project test command exit 0 (42 passed); build exit 0; lint exit 0
Review:   PASS, 0 blockers; Nit: src/limits/LimitWindow.cs:12 name repeats the type
Deviations: none.  Commits: 5 local.  Not done: push and pull request (say the word)
```

Input: `/code:write` with no argument and no plan in the conversation. Output: `No plan found. Run /code:plan first or pass a plan path.` Nothing is dispatched.
