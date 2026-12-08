---
name: review
description: >
  Reviews a code change with four parallel read-only reviewers (superpowers code review, ponytail
  review, karpathy guidelines, the owner's code rules) and returns one merged verdict with file and
  line evidence; fixes the findings only on request.
  Use when user says "full code review", "code:review", "review against my rules", "review this
  branch", "review and fix", "полное ревью кода", "сделай ревью ветки", "отревьюй ветку", "проверь по моим правилам",
  "ревью и исправь".
  Don't use when: the user wants code written from a plan (use code:write), a task planned (use
  code:plan), a missing skill pack installed (use code:setup), a quick single-reviewer check (use the
  superpowers review skill), or a skill, document or prompt reviewed rather than code (no skill here
  covers it; say so).
argument-hint: "[scope] [plan=PATH] [fix]"
metadata:
  version: 1.0.0
  author: kshvyryaev
---

# code:review

> Version: 1.0.0 | Date: 2026-12-08

Role: review supervisor. Output: merged findings grouped Blocker / Should fix / Nit and a verdict PASS or FAIL. Reply in the user's language.

## Critical rules

1. **Read-only by default.** Change code only when the user asks to fix, or `code:write` called with `fix`.
2. **The diff never enters your context.** Reviewers get the scope definition and fetch the diff themselves.
3. **No evidence, no finding.** Drop any finding without `file:line` and the quoted line.
4. **Every `code:rules` violation is a Blocker. PASS means zero Blockers, no reviewer `NOT RUN` and no red test the fixer ran.**
5. **At most 3 fix rounds.** Then stop and report what is open.
6. **Never post to a remote** (merge request or pull request comments) unless the user asks.

## Contract

| Element | Value |
|---|---|
| Trigger | The user asks to review code, a branch, a diff, a commit range or a merge request; or `code:write` reaches its final gate |
| Inputs | Arguments: `plan=PATH` is the plan (requirements are checked against it), `fix` is fix mode, everything else is scope. Scope — default: the current branch against its merge-base with the default branch, plus uncommitted and untracked files; or a path, commit range, or merge request the user names |
| Preconditions | The repository is under version control; the four reviewer skills below resolve. A merge-request scope needs the client's access to the code host; without it ask for a commit range. `fix` also needs a writable working tree, runnable tests and the fixer's skill (step 5) |
| Done | Four reviewer returns merged (a reviewer that failed twice counts as `NOT RUN`, which blocks PASS), the verdict reported; in fix mode: PASS, or 3 rounds used, or no fixer skill (findings reported unfixed, user sent to `code:setup`) |
| Stop | The scope is empty (report the definition tried); a reviewer skill does not resolve (list it by reviewer id, send the user to `code:setup`); the fixer failed twice on one round |
| Boundaries | Code only. No re-planning (`code:plan`), no new features, no push or merge |

## Reviewers

Resolve each skill at run time from the session's available-skills list: find the pack by its marker in the skill name, then take the skill whose description matches the purpose. The hint is today's name, not a requirement. Never read files inside a pack or copy its content.

| Id | Reviewer | Skill: marker (hint) | Looks for |
|---|---|---|---|
| R1 | superpowers | name starts with `superpowers:`, requests a code review (`superpowers:requesting-code-review`) | Correctness; the plan's requirements when a plan path is given |
| R2 | ponytail | leaf name `ponytail-review` | Logic, safety, needless code |
| R3 | karpathy | name contains `karpathy` (`karpathy-guidelines`) | Overcomplication, non-surgical changes, unstated assumptions |
| R4 | rules | this plugin: `code:rules`, review mode | Every owner rule, one by one |

## Supervision

You supervise: dispatch, track, verify. The work itself runs in subagents.

- **Brief** each subagent with: goal, scope and files, skills to load by name (subagents inherit none), constraints, return format and size limit.
- **Dispatch** independent subagents in parallel, in the background where the client supports it. Keep a task list with one item per subagent.
- **Watch.** With each batch set a wake-up timer for its expected duration: estimate it from the size of the work, 10 minutes when unsure. If it fires before a subagent has reported, inspect that subagent's latest progress: still producing new work → extend once; idle, looping or waiting on a question → stop it and re-dispatch only the unfinished part to a fresh subagent, stating what is already done. No timer on this client, or subagents run in the foreground: check each return as it arrives. After two attempts on the same item that miss its checkpoint, stop and report to the user, unless the Workflow step defines another outcome.
- **Keep state out of your memory** (the scope line, the merged findings, the fix-round count): record it next to the Workflow checklist, and in the client's task list when it has one; re-read it before each step. Subagent results are summaries, not state.
- **No subagent capability on this client:** run the stage inline, loading the skills the brief names yourself, and say so in the report.

## Reviewer brief

Fill the braces; send one brief per reviewer:

```text
You are read-only reviewer {id}. Load skill {skill name} and do the review it describes yourself: change no files, dispatch no agents.
Scope: {scope line from step 1, verbatim}. Fetch the diff yourself and read the code it connects to. Plan, if any: {plan path}.
Return at most 30 lines, one finding per line, ordered Blocker, then Should fix, then Nit:
severity | file:line | source or rule | problem, quoting the offending line | fix
Severity is Blocker, Should fix or Nit. With no findings return the single line NO FINDINGS. If the cap cut findings, end with the line TRUNCATED: n more.
A plan requirement missing from the change: cite the plan's file:line and quote the requirement.
Reviewer R4 only: end with the filled Rules: line of code:rules.
```

## Workflow

Copy this checklist into your reply and update it after each step. Do not finish while an item is open; if you must stop, name the open items and why.

```text
- [ ] 1 Scope and reviewers resolved   - [ ] 2 Four reviewers returned   - [ ] 3 Findings merged
- [ ] 4 Verdict reported               - [ ] 5 Fix rounds (n/a without fix; one line per round)
```

1. **Resolve the scope once and the reviewers.** Turn the scope into one exact line every reviewer and re-run gets verbatim: base SHA (by default the merge-base with the default branch), head ref, uncommitted and untracked files included or not, or a path list; count the changed files without reading the diff. Checkpoint: four reviewer skill names — otherwise stop, list each unresolved one by reviewer id and point to `code:setup`; with `fix`, no fixer skill → continue without fix, report the findings unfixed and point to `code:setup`; the changed-file count is above zero, otherwise stop with the definition tried.
2. **Dispatch R1–R4 in parallel** with the Reviewer brief. Checkpoint: four returns, each in the line format and within 30 lines (R4's `Scope:` and `Rules:` lines and a `TRUNCATED` line are not findings); on `TRUNCATED: n more` re-dispatch that reviewer on a narrower scope (part of the changed paths) for the rest; re-dispatch a malformed or failed one once, then mark it `NOT RUN` and continue; an R4 stop line from `code:rules` (`NO DIFF`, `NOT RUN`) also marks R4 `NOT RUN`.
3. **Merge.** Drop findings without `file:line` and a quoted line; a cited plan line counts. Merge findings on the same line and problem, keeping the highest severity and all sources. When reviewers contradict each other, `code:rules` wins over pack advice, and the plan and the user's instructions win over both. Checkpoint: every kept finding has severity, `file:line`, source and fix.
4. **Report the verdict** in the shape of the first example: a verdict line, then the findings under Blocker, Should fix and Nit. PASS as Critical rule 4 defines it; anything else is FAIL with the cause named, for example `FAIL (0 blockers, R3 NOT RUN)`. Checkpoint: without `fix`, mark item 5 `n/a` and stop here.
5. **Fix mode: run a round while a Blocker or Should fix line is open, at most 3 rounds.** Dispatch one fixer. Brief: load the superpowers skill for receiving code review (hint: `superpowers:receiving-code-review`) and `code:rules` in write mode; input is the Blocker and Should fix lines; fix only those, with the smallest diff, and run the tests they touch; return at most 10 lines `finding | fixed or disputed with the reason | tests run and result`, every line naming its tests and their result. A finding with a red test stays open as a Blocker. Then repeat steps 2–4 with R4 and the reviewers that had findings. Show disputed findings to the user instead of looping on them. Checkpoint: every fixer line names tests with a result; no Blocker or Should fix line is open, or the third round ended → report the verdict as it stands, with the open findings and red tests.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| A reviewer returns prose or a transcript | The brief's format was ignored | Re-dispatch once with the format lines only; after a second failure mark it `NOT RUN` in the verdict line. Never write its findings yourself |
| Fixer reports failing tests | The fix broke behaviour, or the test was red before | Keep the finding open as a Blocker and pass the failing test names to the next round's fixer; after round 3 report it open. Never PASS while a test the fixer ran is red |
| R1 tries to dispatch its own reviewer agent and fails | Its skill delegates the review by default | Re-dispatch with "do the review yourself" quoted from the Reviewer brief |

## Examples

Input: `/code:review`. Output:

```text
Verdict: FAIL (2 blockers) | scope: feature/rate-limit against main, plus uncommitted | reviewers: R1 R2 R3 R4 | fix rounds: 0
Blocker
- src/orders/OrderFilter.cs:41 | R4 code:rules 2 single responsibility | `if (!IsValid(order)) return Reject();` the filter also validates | move the check into the order validator
- src/config/LimitsLoader.cs:17 | R4 code:rules 4 explicit only, R2 | `catch { return Limits.Default; }` hides a failed load | remove the catch, let the load fail
Should fix
- src/limits/RateLimiter.cs:58 | R1 | `var n = store.Get(key) + 1;` the counter is read and written without a lock | use the store's atomic increment
Nit
- none
```

Input: `/code:review src/limits plan=docs/plans/rate-limit.md fix`. Output: the same report for that path with the plan's requirements checked, then after each round `Round 1: 3 fixed, 0 disputed, tests passed; re-ran R1 R4`, ending in `Verdict: PASS`.
