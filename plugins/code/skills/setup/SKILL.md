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
| [lavish-axi](https://github.com/kunchenguid/lavish-axi) | plan | a skill named `lavish` and `lavish-axi` on PATH |

1. **Check.** Match each row against the session's available-skills list. The CLI is present only when `lavish-axi --version` exits 0; any other result is `MISSING: lavish-axi CLI` with its error line. Show one table: `pack | status (OK / MISSING: what) | install form found`.
2. **Get commands from the pack's README**, never from memory, in a subagent that returns only the commands. Keep the install form already present; never add a second one. A pack with no form yet: the README's Claude Code plugin form if it has one, else its skills form.
3. **Ask once, then install.** Show the exact commands; run only the approved ones. A failed command is reported with its error line, not retried with another form, never with `sudo`.
4. **Update** only on `update` or an explicit request; warn that a bare-skill update overwrites local edits.
5. **Finish.** After any install: tell the user to restart the session and run `/code:setup` again. All rows `OK`: next step `/code:plan`, or the skill that sent the user here.
