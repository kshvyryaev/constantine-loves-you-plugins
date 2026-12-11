# Changelog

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
