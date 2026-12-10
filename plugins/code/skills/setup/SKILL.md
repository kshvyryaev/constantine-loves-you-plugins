---
name: setup
description: >
  Use when the code plugin's skill packs need checking, installing or updating, or when code:plan or
  code:write stopped on a missing pack. Triggers: "set up the code plugin", "code setup", "check the
  code packs", "update the code packs", "настрой плагин code", "проверь зависимости code",
  "установи паки для code", "обнови паки code".
argument-hint: "[update]"
---

# code:setup

Thin check over four packs. Reply in the user's language.

| Pack | Needed | Present when |
|---|---|---|
| [superpowers](https://github.com/obra/superpowers) | plan, write | skills named `superpowers:*` for brainstorming, writing plans, subagent-driven development, code review |
| [andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills) | write | a skill whose name contains `karpathy` |
| [ponytail](https://github.com/DietrichGebert/ponytail) | write | skills `ponytail` and `ponytail-review` (any prefix) |
| [lavish-axi](https://github.com/kunchenguid/lavish-axi) | plan | a skill named `lavish`, and `lavish-axi --version` exits 0 |

1. **Check.** Match each row against the session's available-skills list. When `lavish-axi --version` does not exit 0, the row is `MISSING: lavish-axi CLI` with its error line. Show one table: `pack | status (OK / MISSING: what) | install form found`.
2. **Install every missing row now, without asking.**
   - Skill packs: commands come from the pack's README, never from memory, via a subagent that returns only the commands. Keep the install form already present; never add a second one. A pack with no form yet: the README's Claude Code plugin form if it has one, else its skills form.
   - CLI: `npm install -g lavish-axi`. On `EACCES` or `EPERM` run `npm install -g --prefix ~/.local lavish-axi` once; if `~/.local/bin` is not on PATH, append `export PATH="$HOME/.local/bin:$PATH"` to the rc file of `$SHELL`. Present only when `lavish-axi --version` or `~/.local/bin/lavish-axi --version` exits 0.
   - Never `sudo`, never `npm config set prefix`. Any other failure: report its error line and move on to the next row.
3. **Update** only on `update` or an explicit request; warn that a bare-skill update overwrites local edits.
4. **Finish.** Show the table again with each install result. After any install: tell the user to restart the session and run `/code:setup` again. All rows `OK`: next step `/code:plan`, or the skill that sent the user here.
