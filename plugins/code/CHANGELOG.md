# Changelog

## 2.4.0 — 2026-12-21

### Changed

- `plan`: lavish is the conversation surface from the first brainstorming question. Questions, playback, approaches, the builder check's questions and spec approval go into the lavish page, not the chat; brainstorming's Visual Companion is never offered. The plan visual later replaces the conversation blocks in the same session.
- `plan` and `setup` call `lavish-axi` directly, never through `npx`: RTK's hook rewrites `npx`. `setup` installs the CLI with `npm i -g lavish-axi`; the daily hook already updates that install. This reverts the `npx` choice from 2.1.0.

## 2.3.0 — 2026-12-12

### Changed

- `write`: implementers and the fixer run only the tests covering their change, never the full suite. This overrides superpowers' "full suite before committing", which used to run up to 8 times per `/code:write`.
- `write`: the full suite is the MR pipeline's job. The pipeline runs alongside each review round, and a failed job is a Blocker for the fixer. With no remote and no CI config, the full suite runs locally once before the MR.
- `write`: the report includes the CI status and the pipeline link.

## 2.2.0 — 2026-12-11

### Changed

- `write/rules.md` was refreshed from the owner's review comments on his MRs for 2026-12-04..11: 57 MRs, 128 comments. It still has 8 rules in karpathy style and is ordered by frequency.
  - New rule 4, "Every line answers to the task" (14 comments in 6 MRs). Drive-by edits, extra logs, `try/catch`, converters and needless optimization are Blockers.
  - New points:
    - a blank line between steps (rule 2);
    - infrastructure in the common module (rule 3);
    - a request → response client contract, and localization with English in code (rule 5);
    - `required` instead of `= null!`, and an enum for a closed set (rule 6);
    - a service behind an interface with no static (rule 7);
    - the same order in cache keys (rule 8).
  - Removed "duplicate rather than abstract": it got no support this week, and its useful part is now in rule 4.

## 2.1.1 — 2026-12-11

### Fixed

- `setup` reported auto-update as on for a global skill that `npx skills` did not track (`Source: untracked`), which the daily hook skips. It now checks `npx -y skills ls -g` and reinstalls such a skill with the README's `npx skills add … -g -y`, so the lock file tracks it.

## 2.1.0 — 2026-12-10

### Added

- `hooks/`: a SessionStart hook that runs once a day in the background. It updates global skills (`npx skills update -g`) and a global `lavish-axi` npm install, if there is one.
- `setup` turns on marketplace auto-update (`autoUpdate: true` in `extraKnownMarketplaces`) for every pack installed as a plugin. Its table shows an auto-update status for each pack.

### Changed

- The `lavish-axi` CLI is no longer installed. `setup` and `plan` run it through `npx -y lavish-axi`, which fetches the latest release, so the `EACCES` fallback from 2.0.2 is gone.
- Skill-form packs are installed globally (`-g`), so the daily hook updates them.

## 2.0.2 — 2026-12-10

### Changed

- `setup` installs every missing pack and the `lavish-axi` CLI without asking.
- When `npm install -g` fails with `EACCES` or `EPERM`, `setup` installs the CLI to `~/.local` and adds `~/.local/bin` to PATH in the shell rc. It never uses `sudo` or `npm config set prefix`.

## 2.0.1 — 2026-12-10

### Added

- `evals/`: four `claude plugin eval` cases (setup, plan without the lavish CLI, write without a plan, write end to end on a small repo) and `evals/sync-packs.sh`, which copies the installed packs in for the runs.

### Fixed

- `plan` checks `lavish-axi` and the pack skills before brainstorming and stops with `/code:setup`; before, it brainstormed first and once carried on without the CLI.
- `setup` counts the CLI as present only when `lavish-axi --version` exits 0.

## 2.0.0 — 2026-12-09

### Changed

- Every skill rewritten as a thin layer over the packs, about 30–40 lines each.
- `write` now runs the whole loop: implement → draft MR → two fresh reviewers (superpowers + rules, ponytail-review + karpathy) → fixer, at most 3 rounds.
- Code rules moved to `skills/write/rules.md`, rebuilt from the owner's review comments on the last 20 MRs.

### Removed

- `review` and `rules` skills (merged into `write`).

## 1.0.0 — 2026-12-08

### Added

- `setup` skill: checks that superpowers, andrej-karpathy-skills, ponytail and lavish-axi are installed and usable, resolves install commands from each pack's README and installs the missing pieces with consent; `update` argument for updates.
- `plan` skill: superpowers brainstorming, spec and implementation plan, plus a compact visual plan in lavish-axi; feedback on the visual is written back into the spec and plan before the visual is redrawn.
- `write` skill: implements the plan task by task in supervised subagents that load the karpathy guidelines, ponytail and `code:rules`, verifies the result and gates it with `code:review`.
- `review` skill: four parallel read-only reviewers (superpowers, ponytail, karpathy, `code:rules`) merged into one verdict with `file:line` evidence; optional fix mode, at most three rounds.
- `rules` skill (internal, not user-invocable): the single source of the code rules that `write` and `review` load.
- Every skill resolves pack skills at run time by pack marker and purpose, and runs its work in subagents under one supervision protocol.
