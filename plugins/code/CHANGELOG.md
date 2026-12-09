# Changelog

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
