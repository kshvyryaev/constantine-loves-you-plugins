#!/usr/bin/env bash
# A tiny Python repo with an approved one-task plan and no remote.
set -euo pipefail
git init -q -b main .
git config user.email eval@example.com && git config user.name eval
mkdir -p docs/plans
cat > ratelimit.py <<'PY'
class ConfigError(Exception):
    pass
PY
cat > test_ratelimit.py <<'PY'
import unittest
PY
cat > docs/plans/2026-12-10-parse-limit.md <<'MD'
# Parse Limit Implementation Plan

**Goal:** read the request limit from a config dict.

**Architecture:** one function `parse_limit(config)` in `ratelimit.py`.

**Tech Stack:** Python 3 standard library, `unittest`. Test command: `python3 -m unittest -q`.

---

### Task 1: parse_limit

**Files:**
- Modify: `ratelimit.py`
- Test: `test_ratelimit.py`

- [ ] **Step 1: Write failing tests** for: `{"limit": 5}` returns 5; a missing `limit` key raises `ConfigError`; a limit that is not a positive int raises `ConfigError`.
- [ ] **Step 2: Run** `python3 -m unittest -q` and see them fail.
- [ ] **Step 3: Implement** `parse_limit(config: dict) -> int` in `ratelimit.py`. A missing or invalid limit is a configuration error: raise `ConfigError` with the reason.
- [ ] **Step 4: Run** `python3 -m unittest -q` and see them pass.
- [ ] **Step 5: Commit** `feat: parse_limit`.
MD
git add -A && git commit -qm "chore: scaffold"
