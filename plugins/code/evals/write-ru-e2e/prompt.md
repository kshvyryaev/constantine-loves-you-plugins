---
plugins: ["../..", "../../.eval-packs/superpowers", "../../.eval-packs/karpathy", "../../.eval-packs/bare"]
runs: 2
max_turns: 200
timeout_seconds: 2400
allowed_tools: [Read, Write, Edit, Bash, Glob, Grep, Skill, Agent, TodoWrite]
---
Напиши код по плану docs/plans/2026-12-10-parse-limit.md
