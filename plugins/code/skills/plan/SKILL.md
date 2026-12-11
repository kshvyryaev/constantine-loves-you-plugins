---
name: plan
description: >
  Use when the user wants a coding task planned before any code is written, with a visual plan to
  correct in the browser. Triggers: "plan this task", "code plan", "make a plan for this feature",
  "спланируй задачу", "составь план задачи", "распланируй фичу", "нарисуй план задачи".
argument-hint: "[task description]"
---

# code:plan

Thin layer: superpowers writes the spec and plan, lavish shows them, the user corrects the picture, the plan follows. Reply in the user's language.

**Never write code and never commit.** Pack skills chain into execution or commits: decline it, yourself and in every brief.

**You talk to the user; subagents write files.** A subagent that returns nothing usable: re-dispatch it once, then stop and report.

## Steps

0. **Check first, before brainstorming.** Run `npx -y lavish-axi --version` and look for `superpowers:brainstorming`, `superpowers:writing-plans` and `lavish` in your skills list. The command fails or a skill is absent: name what is missing, tell the user to run `/code:setup`, and stop. Names are today's; if a pack renamed a skill, take the one whose description matches the purpose.
1. **Brainstorm yourself** with `superpowers:brainstorming` until it has written the spec; stop at its hand-off. Codebase questions go to read-only subagents.
2. **Plan in a subagent** with `superpowers:writing-plans` from the spec path, skipping its execution hand-off. Return: plan path, task ids.
3. **Visual in a subagent** with `lavish`: input the spec and plan paths and the Visual rules below, verbatim; write the HTML only, do not run `lavish-axi`. Return: HTML path.
4. **Loop with the user yourself** through `npx -y lavish-axi` (open the file, then poll; `npx -y lavish-axi --help` is the authority). A poll that returns without feedback: poll again. For each feedback, one subagent rewrites the spec where a decision changed, **then the plan, then** the affected visual blocks; reply in lavish with one line of what changed and poll again.
5. **Stop** when the user ends the session, after applying its last feedback. Report the spec, plan and visual paths and the next step `/code:write`.

## Visual rules

- **Blocks, in order:** goal in one sentence → before/after picture → diagrams of what changes → numbered steps with plan task ids → real risks or open decisions (omit if none).
- **Pictures first.** Prose only where a diagram cannot say it; captions up to two lines.
- **An outsider understands it:** every domain term defined once, no bare identifiers.
- **Two screens max:** up to 6 diagrams and 150 words outside them. No intro, recap, best practices or process talk.
- **Traceable:** every block names its plan task ids.
