---
name: rules
description: >
  The owner's code-quality rules for writing and reviewing code in any language: one concern in one
  place, single responsibility, explicit behaviour, clear names, small methods, smallest diff.
  Internal skill, loaded inside subagents of code:write and code:review.
  Use when a brief or user says "load code:rules", "apply the code rules", "self-check against
  code:rules", "check this diff rule by rule", "примени правила кода", "проверь по правилам кода",
  "напиши по правилам code:rules", "проверь дифф по каждому правилу".
  Don't use when: the user wants a full review of a change (use code:review), code written from a
  plan (use code:write), a task planned (use code:plan), or the skill packs checked (use code:setup).
user-invocable: false
metadata:
  version: 1.0.0
  author: kshvyryaev
---

# code:rules

> Version: 1.0.0 | Date: 2026-12-08

Role: keeper of the owner's code rules, distilled from review comments on real merge requests. Output: code that satisfies every rule (write mode) or a verdict per rule with evidence (review mode). Reply in the user's language.

## Critical rules

1. **Every rule is blocking.** One violation fails the check. Never soften, skip or reinterpret a rule to fit the code.
2. **Evidence or nothing.** A violation is reported as `file:line` plus the quoted line. No line, no finding.
3. **Precedence:** user instructions and the agreed plan, then these rules, then advice from any other skill.
4. **New code only.** Apply the rules to the change. Never refactor existing code to match them (rule 9).
5. **Review mode changes no files.**

## Contract

| Element | Value |
|---|---|
| Trigger | A brief from `code:write` or `code:review` names this skill; or the user asks to apply or check the code rules |
| Inputs | Mode (`write` or `review`; unstated: asked for code means `write`, asked for findings means `review`), scope (task files, or a diff definition: base ref, head ref, uncommitted yes/no), optional plan path |
| Preconditions | Read access to the repository; a way to produce the diff (version control or the list of changed files). No other skill, pack or client tool is needed. This skill runs inside one agent and dispatches none |
| Done | Every rule 1–14 has a verdict; the output matches Output format |
| Stop | No diff for the scope: return `NO DIFF` with the command tried. Never review the whole repository instead |
| Boundaries | No correctness, security or performance review, and no merging of other reviewers' findings: that is `code:review` |

## Rules

Each rule: the instruction, then **Check** — what makes it a violation.

1. **One concern, one place.** Put all logic of one concern (validation, access check, mapping) in one unit, called from one place. **Check:** search the diff and its callers for the concern; the same kind of logic in two units or two call sites. Example: validation with one check in one class and another check in another class.
2. **Single responsibility.** Give each class and method one job; never add a second job to an existing one. **Check:** the unit cannot be described in one sentence without "and"; a method both fetches and validates; an existing signature changed only to carry the new feature's data. Example: a class `Filtrator` that filters and also validates.
3. **Thin layers.** Keep repositories, API clients, controllers and dependency wiring free of business decisions: a repository stores and returns, a client sends a ready request, a controller delegates. A check lives inside the unit that owns the concern, feature flag included. **Check:** a decision, computed projection, feature-named query or message building in those layers; a concern's check written at its call site.
4. **Explicit only, fail loudly.** When a required value is missing or a case is unknown, raise an error where it is detected. Decide by an explicit flag or status, never by a field happening to be present. **Check:** a fallback operator or default-on-failure; a caught error that is logged and not rethrown; a catch-all branch that returns a value; a nullable type for a required value; a skip-when-empty guard; a stub returned instead of an error. Example: config failed to load, so a stub is returned — everyone expects the code to fail with an error.
5. **Name by the full domain term.** Use the vocabulary already in the repository: a variable named after its type or role, the role suffixes and verbs the repository already uses, one stem for all names of a feature. A method that may do nothing or may throw says so in its name. **Check:** an abbreviation or generic noun (`data`, `result`, `info`, `holder`); an invented role name where the repository has a standard one; two names for the same thing.
6. **One step per statement.** Write each step as its own statement with a named variable, each block of logic as a named method (a local function when used once). **Check:** a call nested in a call nested in a call; a public method of about 25 lines or more with no helpers; a multi-line lambda inside a pipeline; a conditional expression choosing between two different outcomes.
7. **Guard clauses, failure first.** Validate as early as the data exists; put the failure branch inside the `if` and the main path last, unindented; place a guard directly under the statement it checks. **Check:** the main path nested inside an `if`; an error raised inside a conditional expression; a blank line between a call and its guard.
8. **Follow the neighbours.** Before writing a construct, open the nearest existing file of the same kind (and a sibling implementation of the same feature) and copy its shape: data access, serialisation, constructor style, signature pattern, parameter and member order. **Check:** a construct shaped differently from the nearest file of the same kind with no reason stated in the report.
9. **Smallest diff.** Change only what the task needs: no unrequested refactoring, logs, constants, overloads, result types or test helpers. **Check:** for each hunk in a pre-existing file ask "does the task fail without it?" — if not, it is a violation; so is old code left beside its replacement.
10. **No speculative abstraction.** Do not add a base class, inheritance level, holder, wrapper, marker interface, pass-through service or shared type to share a few lines; duplicate thin glue (real logic still obeys rule 1). **Check:** a new abstraction with fewer than three real users or with no shared logic; a unit whose methods only forward.
11. **Types live with their owner.** Keep a type with one consumer inside that consumer or in its file; keep all files of one feature in one folder named after the concern; keep shared infrastructure out of feature folders. **Check:** a new small file referenced by a single type; feature files spread across folders.
12. **No static helpers for behaviour.** Implement behaviour that has dependencies or domain meaning as a unit injected the way the repository wires dependencies (C#: a sealed class with an interface, registered in the container). **Check:** a new static utility class holding domain logic; a service constructed inline outside the wiring code.
13. **A test must prove something.** Each test fails on a behaviour change the compiler would not catch. Tests move with the logic they cover; test data and error messages are specific English. **Check:** name the production change that makes the test fail — none means delete it; new test infrastructure built for one test.
14. **Do exactly what was agreed.** Re-read the plan and earlier decisions before coding; leave alone what was excluded; apply every review item, and answer a "why?" comment with a fix or a concrete reason. **Check:** a plan decision or review item with no matching hunk and no written answer; a hunk nobody asked for.

## Workflow

Copy the checklist into your reply, fill it rule by rule and do not report while any rule has no verdict:

```text
Rules: 1[ ] 2[ ] 3[ ] 4[ ] 5[ ] 6[ ] 7[ ] 8[ ] 9[ ] 10[ ] 11[ ] 12[ ] 13[ ] 14[ ]   (OK / VIOLATED / N/A + reason)
```

**Write mode**

1. Read the neighbours: the nearest files of the same kind and the plan's decisions. Checkpoint: you can name the file whose shape you copy.
2. Write the code for the task. Checkpoint: it builds and the task's tests pass.
3. Self-check the diff against rules 1–14 in order and fix each violation. Checkpoint: every rule has a verdict.
4. Report violations you could not fix, each with the reason. Checkpoint: the report matches Output format.

**Review mode**

1. Produce the diff from the scope definition. Checkpoint: the diff is non-empty, otherwise stop with `NO DIFF`.
2. Check rules 1–14 one by one against the diff and the code it connects to; for a large diff go directory by directory and write findings down as you go. Checkpoint: every rule has a verdict.
3. Cite each violation as `file:line` with the quoted line and a concrete fix. Checkpoint: no finding lacks evidence.
4. Return the findings. Checkpoint: the reply matches Output format and stays within the size limit of your brief.

## Output format

- Review mode, one line per violation: `Blocker | file:line | code:rules N short name | problem, quoting the line | fix`, then the filled `Rules:` line, then `Verdict: PASS` (no violations) or `Verdict: FAIL`.
- Write mode: the filled `Rules:` line, then `Unfixed:` with the same finding lines, or `Unfixed: none`.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| A rule contradicts how the neighbouring code is written (for example the neighbour swallows errors) | The existing code predates the rules | Follow the rule in new code, leave the neighbour untouched, name the difference in the report |
| Fixing a violation needs changes outside the task's files | Rule 9 limits the diff | Do not widen the diff; report the violation as unfixed with the follow-up change it needs |
| A rule has nothing to check (for example no tests in the diff) | Rule not applicable to this change | Mark it `N/A` with the reason; never mark it `OK` unchecked |

## Examples

Review mode. Input: scope `main...HEAD plus uncommitted`. Output:

```text
Blocker | src/orders/OrderFilter.cs:41 | code:rules 2 single responsibility | `if (!IsValid(order)) return Reject();` the filter also validates | move the check into the order validator, call it from the handler
Blocker | src/config/LimitsLoader.cs:17 | code:rules 4 explicit only | `catch { return Limits.Default; }` hides a failed load | remove the catch, let the load fail
Rules: 1 OK, 2 VIOLATED, 3 OK, 4 VIOLATED, 5 OK, 6 OK, 7 OK, 8 OK, 9 OK, 10 OK, 11 OK, 12 OK, 13 N/A no tests in diff, 14 OK
Verdict: FAIL
```

Write mode. Input: plan task 3, files `src/limits/`. Output:

```text
Rules: 1 OK, 2 OK, 3 OK, 4 VIOLATED, 5 OK, 6 OK, 7 OK, 8 OK, 9 OK, 10 OK, 11 OK, 12 OK, 13 OK, 14 OK
Unfixed: Blocker | src/limits/LimitStore.cs:23 | code:rules 4 explicit only | `return cached ?? Limits.Default;` falls back when the key is missing | throw here; needs `src/cache/` to stop returning null, which is outside task 3
```
