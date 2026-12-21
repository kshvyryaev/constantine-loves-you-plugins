---
name: plan
description: >
  Use when the user wants a coding task planned before any code is written, with a visual plan to
  correct in the browser. Triggers: "plan this task", "code plan", "make a plan for this feature",
  "спланируй задачу", "составь план задачи", "распланируй фичу", "нарисуй план задачи".
argument-hint: "[task description]"
---

# code:plan

Thin layer: superpowers writes the spec and plan, lavish is where the user talks to you from the first question to the last correction. Reply in the user's language.

**Never write code and never commit.** Pack skills chain into execution or commits: decline it, yourself and in every brief.

**You talk to the user; subagents write the spec, plan and plan visual.** You write only the lavish conversation page until step 4. A subagent that returns nothing usable: re-dispatch it once, then stop and report.

**Lavish is the only conversation surface.** Every question, playback, approach list, review question and approval request goes into the lavish page, never as a chat message. Chat gets one line per turn: what you put in lavish. This overrides brainstorming's text-only conversation and its Visual Companion: never offer or start the Visual Companion. Any other plan surface the harness asks for (a plan file, a sidebar) gets only the spec, plan and lavish paths.

**Call `lavish-axi` directly, never through `npx`.** `lavish-axi --help` is the authority on commands.

## Steps

0. **Check first, before brainstorming.** Run `lavish-axi --version` and look for `superpowers:brainstorming`, `superpowers:writing-plans` and `lavish` in your skills list. The command fails or a skill is absent: name what is missing, tell the user to run `/code:setup`, and stop. Names are today's; if a pack renamed a skill, take the one whose description matches the purpose.
1. **Open lavish before the first question.** Create `.lavish/plan-<topic>.html` with the `input` playbook (`lavish-axi playbook input`): the task in your own words and your first question as an input block. Run `lavish-axi <file>`, then `lavish-axi poll <file>`.
2. **Brainstorm yourself in lavish** with `superpowers:brainstorming` until it has written the spec; stop at its hand-off. Each of its messages becomes a new block at the top of the page (earlier blocks stay below, answered ones collapsed); send it with `lavish-axi poll <file> --agent-reply "<one line>"`. Approaches go in as a comparison block to pick from; the builder check's "theirs" questions go in as one input block. Codebase questions go to read-only subagents.
3. **Plan in a subagent** with `superpowers:writing-plans` from the spec path, skipping its execution hand-off. Return: plan path, task ids.
4. **Visual in a subagent** with `lavish`: input the spec and plan paths, the lavish file path and the Visual rules below, verbatim; it replaces the conversation blocks with the plan view and keeps the decisions as a collapsed history at the bottom; HTML only, no `lavish-axi`. Return: HTML path.
5. **Loop with the user yourself** in the same lavish session. A poll that returns without feedback: poll again. For each feedback, one subagent rewrites the spec where a decision changed, **then the plan, then** the affected visual blocks; reply in lavish with one line of what changed and poll again.
6. **Stop** when the user ends the session, after applying its last feedback. Report the spec, plan and visual paths and the next step `/code:write`.

## Visual rules

- **Blocks, in order:** goal in one sentence → before/after picture → diagrams of what changes → numbered steps with plan task ids → real risks or open decisions (omit if none).
- **Pictures first.** Prose only where a diagram cannot say it; captions up to two lines.
- **An outsider understands it:** every domain term defined once, no bare identifiers.
- **Two screens max:** up to 6 diagrams and 150 words outside them. No intro, recap, best practices or process talk.
- **Traceable:** every block names its plan task ids.
