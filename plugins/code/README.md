# code

A coding pipeline of thin skills that drive four skill packs — [superpowers](https://github.com/obra/superpowers), [andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills), [ponytail](https://github.com/DietrichGebert/ponytail) and [lavish-axi](https://github.com/kunchenguid/lavish-axi) — through supervised subagents.

```
/code:setup  →  /code:plan  →  /code:write  →  /code:review
 packs ready     spec + plan     code from      four reviewers,
                 + visual plan   the plan       one verdict
                 you correct                    (also the final gate of write)
```

| Skill | What it does |
|---|---|
| `code:setup` | Checks that the four packs are installed and installs the missing pieces with your consent |
| `code:plan` | Brainstorms the task with you, writes a superpowers spec and plan, draws a compact visual plan in lavish-axi; your notes on the visual are written back into the plan |
| `code:write` | Implements the plan task by task in subagents that follow the karpathy guidelines, ponytail and `code:rules`, verifies, then runs `code:review` until it passes |
| `code:review` | Runs four read-only reviewers in parallel (superpowers, ponytail, karpathy, `code:rules`) and merges their findings into Blocker / Should fix / Nit with `file:line` evidence; fixes only on request |
| `code:rules` | Internal. The code rules both `write` and `review` load: one concern in one place, single responsibility, explicit behaviour only, clear names and small methods, smallest diff |

The main agent only supervises: every stage runs in subagents, so its context stays small. The skills name each pack capability by purpose and resolve the actual skill at run time, so they keep working when a pack renames or reshuffles its skills.

## Requirements

- [superpowers](https://github.com/obra/superpowers): planning, execution, verification and review skills
- [andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills): the guidelines skill
- [ponytail](https://github.com/DietrichGebert/ponytail): the coding skill and the review skill
- [lavish-axi](https://github.com/kunchenguid/lavish-axi): the `lavish` skill and the `lavish-axi` CLI

They are not declared as plugin dependencies: `code:setup` finds what is missing and installs it for you.

## Installation

```shell
/plugin marketplace add https://github.com/kshvyryaev/constantine-loves-you-plugins
/plugin install code@constantine-loves-you-plugins
```

## Usage

```
/code:setup
/code:plan add rate limiting to the public API
/code:write
/code:review
review this branch and fix what you find
настрой плагин code
спланируй задачу: добавить лимит запросов в публичный API
напиши код по плану
сделай ревью ветки
```

Skills: `code:setup`, `code:plan`, `code:write`, `code:review` (and the internal `code:rules`). The skills are written in English, trigger on English and Russian requests and reply in your language.

Start with `/code:setup` once; after it reports all four packs `OK`, use `plan → write → review` per task.
