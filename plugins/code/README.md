# code

A coding pipeline of thin skills over four packs: [superpowers](https://github.com/obra/superpowers), [andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills), [ponytail](https://github.com/DietrichGebert/ponytail) and [lavish-axi](https://github.com/kunchenguid/lavish-axi). The skills only route work to those packs; the packs do the work.

```
/code:setup  →  /code:plan              →  /code:write
 packs ready     superpowers plan          code from the plan → MR →
                 + lavish visual you        2 fresh reviewers → fixes,
                 correct in the browser     at most 3 rounds
```

| Skill | What it does |
|---|---|
| `code:setup` | Checks the four packs, installs the missing ones and turns on auto-update, all without asking |
| `code:plan` | superpowers brainstorming and plan, drawn as a compact lavish visual; your notes rewrite the plan, then the picture |
| `code:write` | superpowers executes the plan with karpathy, ponytail and [`rules.md`](skills/write/rules.md); runs only the tests covering each change; opens a draft MR; two independent reviewers and the MR's CI pipeline check it and a fixer answers them, at most 3 rounds |

## Installation

```shell
/plugin marketplace add https://github.com/kshvyryaev/constantine-loves-you-plugins
/plugin install code@constantine-loves-you-plugins
/code:setup
```

## Usage

```
/code:plan add rate limiting to the public API
/code:write
спланируй задачу: добавить лимит запросов в публичный API
напиши код по плану
```

The skills are written in English, trigger on English and Russian requests and reply in your language.

## Evals

```shell
bash plugins/code/evals/sync-packs.sh
claude plugin eval plugins/code --scaffold --allow-tools Bash Write Edit WebFetch
```

