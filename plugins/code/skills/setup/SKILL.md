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

1. **Check.** Match each row against the session's available-skills list. When `lavish-axi --version` does not exit 0, the row is `MISSING: lavish-axi CLI` with its error line. Show one table: `pack | status (OK / MISSING: what) | install form | auto-update`.
2. **Install every missing row now, without asking.** Commands come from the pack's README, never from memory, via a subagent that returns only the commands. Keep the install form already present; never add a second one. A pack with no form yet: the README's Claude Code plugin form if it has one, else its skills form with `-g`. The CLI: `npm i -g lavish-axi`; always call it as `lavish-axi`, never through `npx` (RTK's hook rewrites `npx` and can break it). Never `sudo`. A failed command: report its error line and move on to the next row.
3. **Turn on auto-update, without asking.**
   - Plugin form: in `~/.claude/settings.json` set `"autoUpdate": true` on the pack marketplace's entry under `extraKnownMarketplaces`, keeping its `source` (copy it from `~/.claude/plugins/known_marketplaces.json` when the entry is missing). `claude-plugins-official` auto-updates already.
   - Skill form: run `npx -y skills ls -g`. A pack skill listed with a `Source` is updated once a day by this plugin's SessionStart hook (so is the global `lavish-axi` npm install). `Source: untracked` or not listed: the hook skips it, so reinstall it with the README's `npx skills add … -g -y` command, which records it in the lock file, and check `skills ls -g` again.
   - Fill each row's `auto-update` cell: `on: <how>` or `off: <reason>` (a project-level skills install, no marketplace entry, a failed write).
4. **Update now** only on `update` or an explicit request: run the README's update commands; warn that a bare-skill update overwrites local edits.
5. **Finish.** Show the table again with each result. After any install or settings change: tell the user to restart the session. All rows `OK`: next step `/code:plan`, or the skill that sent the user here.
