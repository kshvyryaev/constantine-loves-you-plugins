---
name: plan
description: >
  Plans a coding task: a superpowers spec and implementation plan, plus a compact visual plan in
  lavish-axi that the user corrects at a high level while the low-level plan is rewritten to match.
  Use when user says "plan this task", "code plan", "make a plan for this feature", "draw the plan
  for this task", "show me the task plan visually", "спланируй задачу", "составь план задачи",
  "распланируй фичу", "нарисуй план задачи", "покажи план задачи визуально".
  Don't use when: a plan exists and the user wants the code (use code:write), the user wants written
  code reviewed (use code:review), a skill pack is missing (use code:setup), the user wants a visual
  of something that is not a task plan (use lavish), or the plan is not for a code change (no skill
  here covers it; say so).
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
6. **No commits** of the spec, plan or visual unless the user asks, yourself and in every brief.

## Contract

| Element | Value |
|---|---|
| Trigger | The user asks to plan a coding task or to see its plan visually |
| Inputs | Task description (the argument; if absent, ask for it). Or an existing spec and plan the user wants to see — paths given, or produced earlier in this conversation |
| Preconditions | A writable repository as working directory; the three capabilities below resolve; a browser in which the user can open the visual |
| Done | Spec and plan files exist, the user approved the visual or ended its session, the report is sent |
| Stop | A capability does not resolve (send the user to `code:setup`); a subagent failed twice on one item; the user cannot open the visual; the user abandons the task |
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
- **Watch.** With each batch set a wake-up timer for its expected duration: estimate it from the size of the work, 10 minutes when unsure. If it fires before a subagent has reported, inspect that subagent's latest progress: still producing new work → extend once; idle, looping or waiting on a question → stop it and re-dispatch only the unfinished part to a fresh subagent, stating what is already done. No timer on this client, or subagents run in the foreground: check each return as it arrives. After two attempts on the same item that miss its checkpoint, stop and report to the user, unless the Workflow step defines another outcome.
- **Keep state out of your memory** (the decisions list; the spec, plan and visual paths; the feedback rounds): record it next to the Workflow checklist, and in the client's task list when it has one; re-read it before each step. Subagent results are summaries, not state.
- **No subagent capability on this client:** run the stage inline, loading the skills the brief names yourself, and say so in the report.

## Workflow

Copy this checklist into your reply and update it after each step. Do not finish while an item is open; if you must stop, name the open items and why.

```text
- [ ] 1 Capabilities resolved   - [ ] 2 Design agreed     - [ ] 3 Spec and plan written   - [ ] 4 Visual built
- [ ] 5 Visual opened           - [ ] 6 Feedback applied (one line per round)             - [ ] 7 Report sent
```

1. **Resolve the three capabilities.** Checkpoint: each has a skill name and the lavish CLI answers its help command; otherwise stop and send the user to `code:setup`. When the user only wants to see an existing spec and plan, tick items 2 and 3 with those paths and go to step 4.
2. **Brainstorm with the user yourself**, using the brainstorming skill for the dialogue only: questions, options, agreed design. Steps 3–7 replace whatever file writing, review, visual tool or hand-off it prescribes afterwards. Send every codebase question to a read-only subagent that returns at most 15 lines (files, current behaviour, constraints). Checkpoint: the user confirmed the design in chat and you hold a decisions list: goal, scope, chosen approach, constraints, out of scope.
3. **Write the spec and plan in one subagent.** Brief: load the plan-writing skill, and the brainstorming skill for the spec format only; input is the decisions list, which is the approved design — ask nothing; write the spec, then the plan, where those skills prescribe; write no code, commit nothing and take no execution hand-off; return the spec path, the plan path and a task list of at most 15 lines `task id | title`. Checkpoint: both files exist and every task has an id; record both paths with the checklist.
4. **Build the visual in one subagent.** Brief: load the lavish skill and follow the guidance it points to for where the file goes and how it is built; inputs are the spec and plan paths; obey the Visual plan rules, pasted in full; write the file only — do not open it or wait on it; return the HTML path, each rule with `OK` or the reason it fails, and a `block | task ids` map, at most 15 lines. Checkpoint: the file exists; you count diagrams and words in the HTML yourself as rule 5 defines them and check rules 1 and 6 against the block map; the subagent's `OK` stands only for the judgment rules 2–4; otherwise re-dispatch with only the failed rule numbers.
5. **Open the visual and wait yourself**, through the lavish feedback loop (hint: `lavish-axi FILE`, then `lavish-axi poll FILE`). Tell the user in one line: annotate, press Send, end the session to approve. The wait has no deadline and no wake-up timer: never kill it; if it is interrupted, run it again. Checkpoint: the wait returned feedback (step 6) or a session end (step 7; with no feedback round, tick item 6 as `0 rounds`).
6. **Apply each feedback round in one subagent.** Brief: input is the feedback verbatim plus the spec, plan and visual paths; obey the Visual plan rules, pasted in full; load the plan-writing skill for the plan format; commit nothing; first rewrite the spec and plan at task level so they stay the source of truth, then update only the affected blocks in the same HTML file; return changed task ids, changed blocks and a one-line summary, at most 10 lines. Feedback that only asks a question: answer it in the reply and dispatch nothing. Checkpoint: the plan file changed, or the summary says why it did not need to. Then reply in lavish with the one-line summary and wait again (step 5).
7. **Report and stop.** Give the spec path, plan path, visual path, the number of feedback rounds and the next step `/code:write`. Checkpoint: the user approved or ended the session, and no checklist item is open.

## Visual plan rules

1. **Only these blocks, in this order:** the goal in 1–2 sentences; a before → after picture; diagrams of what changes (flow, sequence, components or data — only the kinds this task needs); numbered steps, each naming its plan task ids; open decisions or risks, only real ones — omit the block when there are none.
2. **Nothing else:** no intro, restated requirements, generic best practices, process talk or boilerplate sections.
3. **Picture first:** every block is a diagram with a caption of at most two lines; prose only where a picture cannot say it.
4. **Outsider-readable:** define each domain term once; no unexplained identifiers.
5. **About two screens:** at most 6 diagrams and 150 words outside them. A diagram is one `svg`, `canvas`, mermaid or pre-formatted diagram element; words outside them are all visible text outside those elements, captions included.
6. **Traceable:** every block names the plan task ids it covers, so an edit to a block maps to plan edits.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| The user says they left feedback but the wait returns nothing | Notes were not sent, or the wait was interrupted | Ask the user to press Send and run the wait again; accepted feedback stays queued |
| A subagent started writing code or offered an execution choice | A pack skill chained past the plan | Stop it, tell the user which files it touched, re-dispatch with Critical rule 1 quoted |
| The visual does not open | No browser on this machine, or the session is remote | Give the user the address or file path lavish reports; if they still cannot open it, stop and report the three paths with the visual marked not approved |

## Examples

Input: `/code:plan add rate limiting to the public API`. Output after approval:

```text
Spec:   the path reported in step 3
Plan:   the path reported in step 3 (7 tasks)
Visual: the path reported in step 4, approved after 2 feedback rounds
Next:   /code:write
```

Input (feedback round): a note on the "after" diagram — "limit per API key, not per IP". Output: one subagent rewrites plan tasks 2 and 4 and redraws that diagram; the lavish reply reads `Limit is now per API key: plan tasks 2 and 4 rewritten, the "after" diagram updated.`; the wait resumes.
