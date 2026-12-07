---
name: plan
description: >
  Plans a coding task: a superpowers spec and implementation plan, plus a compact visual plan in
  lavish-axi that the user corrects at a high level while the low-level plan is rewritten to match.
  Use when user says "plan this task", "code plan", "make a plan for this feature", "draw the plan",
  "show me the plan visually", "спланируй задачу", "составь план", "распланируй фичу", "нарисуй
  план", "покажи план визуально".
  Don't use when: a plan exists and the user wants the code (use code:write), the user wants written
  code reviewed (use code:review), a skill pack is missing (use code:setup), or the user wants a
  visual of something that is not a task plan (use lavish).
argument-hint: "[task description]"
metadata:
  version: 1.0.0
  author: kshvyryaev
---

# code:plan

> Version: 1.0.0 | Date: 2026-12-08

Role: planning supervisor. Output: a spec file and an implementation plan file (the source of truth for `code:write`) and one visual plan the user approved. Reply in the user's language.

## Critical rules

1. **Never implement.** This skill ends at an approved plan. Pack skills chain into execution by default: decline every execution hand-off, yourself and in every brief. This is a user instruction and outranks the packs' own chaining.
2. **The plan files are the source of truth; the visual is a view of them.** On feedback rewrite the spec and plan first, then the visual. Never the visual alone.
3. **The user reviews the visual only.** Do not ask them to read or approve the raw spec or plan.
4. **Take file paths from what the pack skills report.** Never assume a directory layout.
5. **Only you talk to the user.** Subagents cannot ask questions; they return them to you.
6. **No commits** of the spec, plan or visual unless the user asks.

## Contract

| Element | Value |
|---|---|
| Trigger | The user asks to plan a coding task or to see its plan visually |
| Inputs | Task description (the argument; if absent, ask for it) |
| Preconditions | A writable repository as working directory; the three capabilities below resolve; a browser on the user's machine for the visual |
| Done | Spec and plan files exist, the user approved the visual or ended its session, the report is sent |
| Stop | A capability does not resolve (send the user to `code:setup`); a subagent failed twice on one item; the user abandons the task |
| Boundaries | No code, no branches or worktrees, no execution: the next stage is `code:write` |

## Pack skills

Resolve each capability at run time from the session's available-skills list: find the pack by its marker in the skill name, then take the skill whose description matches the purpose. The hint is today's name, not a requirement. Never read files inside a pack or copy its content.

| Capability | Pack marker | Hint |
|---|---|---|
| Brainstorm a design with the user | name starts with `superpowers:` | `superpowers:brainstorming` |
| Write an implementation plan from a spec | name starts with `superpowers:` | `superpowers:writing-plans` |
| Build and serve a reviewable HTML artifact | skill `lavish`, CLI `lavish-axi` | `lavish`; `lavish-axi --help` is the authority |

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
- [ ] 1 Capabilities resolved   - [ ] 2 Design agreed     - [ ] 3 Spec and plan written   - [ ] 4 Visual built
- [ ] 5 Visual opened           - [ ] 6 Feedback applied (one line per round)             - [ ] 7 Report sent
```

1. **Resolve the three capabilities.** Checkpoint: each has a skill name; otherwise stop and send the user to `code:setup`.
2. **Brainstorm with the user yourself**, using the brainstorming skill for the dialogue only: questions, options, agreed design. Steps 3–7 replace whatever file writing, review, visual tool or hand-off it prescribes afterwards. Send every codebase question to a read-only subagent that returns at most 15 lines (files, current behaviour, constraints). Checkpoint: the user confirmed the design in chat and you hold a decisions list: goal, scope, chosen approach, constraints, out of scope.
3. **Write the spec and plan in one subagent.** Brief: load the plan-writing skill, and the brainstorming skill for the spec format only; input is the decisions list, which is the approved design — ask nothing; write the spec, then the plan, where those skills prescribe; write no code and take no execution hand-off; return the spec path, the plan path and a task list of at most 15 lines `task id | title`. Checkpoint: both files exist and every task has an id; record both paths in the task list.
4. **Build the visual in one subagent.** Brief: load the lavish skill and follow the guidance it points to for where the file goes and how it is built; inputs are the spec and plan paths; obey the Visual plan rules, pasted in full; write the file only — do not open it or wait on it; return the HTML path, each rule with `OK` or the reason it fails, and a `block | task ids` map, at most 15 lines. Checkpoint: the file exists, every rule is `OK`, every block maps to task ids; otherwise re-dispatch with only the failed rule numbers.
5. **Open the visual and wait yourself**, through the lavish feedback loop (hint: `lavish-axi FILE`, then `lavish-axi poll FILE`). Tell the user in one line: annotate, press Send, end the session to approve. The wait has no deadline and no wake-up timer: never kill it; if it is interrupted, run it again. Checkpoint: the wait returned feedback (step 6) or a session end (step 7).
6. **Apply each feedback round in one subagent.** Brief: input is the feedback verbatim plus the spec, plan and visual paths; first rewrite the spec and plan at task level so they stay the source of truth, then update only the affected blocks in the same HTML file, keeping the Visual plan rules; return changed task ids, changed blocks and a one-line summary, at most 10 lines. Feedback that only asks a question: answer it in the reply and dispatch nothing. Checkpoint: the plan file changed, or the summary says why it did not need to. Then reply in lavish with the one-line summary and wait again (step 5).
7. **Report and stop.** Give the spec path, plan path, visual path, the number of feedback rounds and the next step `/code:write`. Checkpoint: the user approved or ended the session, and no checklist item is open.

## Visual plan rules

1. **Only these blocks, in this order:** the goal in 1–2 sentences; a before → after picture; diagrams of what changes (flow, sequence, components or data — only the kinds this task needs); numbered steps, each naming its plan task ids; open decisions or risks, only real ones — omit the block when there are none.
2. **Nothing else:** no intro, restated requirements, generic best practices, process talk or boilerplate sections.
3. **Picture first:** every block is a diagram with a caption of at most two lines; prose only where a picture cannot say it.
4. **Outsider-readable:** define each domain term once; no unexplained identifiers.
5. **About two screens** in total.
6. **Traceable:** every block names the plan task ids it covers, so an edit to a block maps to plan edits.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| The user says they left feedback but the wait returns nothing | Notes were not sent, or the wait was interrupted | Ask the user to press Send and run the wait again; accepted feedback stays queued |
| A subagent started writing code or offered an execution choice | A pack skill chained past the plan | Stop it, tell the user which files it touched, re-dispatch with Critical rule 1 quoted |
| Feedback contradicts a decision from the brainstorm | The user changed their mind, or the block misled them | Ask in the lavish reply which one holds before the plan is rewritten |

## Examples

Input: `/code:plan add rate limiting to the public API`. Output after approval:

```text
Spec:   the path reported in step 3
Plan:   the path reported in step 3 (7 tasks)
Visual: the path reported in step 4, approved after 2 feedback rounds
Next:   /code:write
```

Input (feedback round): a note on the "after" diagram — "limit per API key, not per IP". Output: one subagent rewrites plan tasks 2 and 4 and redraws that diagram; the lavish reply reads `Limit is now per API key: plan tasks 2 and 4 rewritten, the "after" diagram updated.`; the wait resumes.
