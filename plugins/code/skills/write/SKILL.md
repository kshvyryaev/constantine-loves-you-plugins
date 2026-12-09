---
name: write
description: >
  Use when an approved implementation plan should become code, a merge request and an independently
  reviewed result. Triggers: "write the code from the plan", "code write", "build it from the plan",
  "напиши код по плану", "закодь по плану", "пиши по плану", "реализуй план".
argument-hint: "[plan path]"
---

# code:write

Thin layer: superpowers runs the plan, karpathy, ponytail and `rules.md` shape the code, fresh reviewers check it, at most 3 rounds. Reply in the user's language.

**You only dispatch and check; subagents write the code.** A subagent that returns nothing usable: re-dispatch it once, then stop and report.

**Coding skills:** every implementer and fixer loads `karpathy-guidelines` and `ponytail` and reads `rules.md` from this skill's directory (pass the absolute path). A missing skill: stop, point to `/code:setup`. Names are today's; if a pack renamed a skill, take the one whose description matches the purpose.

## Steps

1. **Plan.** The argument, else the plan `code:plan` produced in this conversation. None: say `Run /code:plan first` and stop.
2. **Implement** with `superpowers:subagent-driven-development`, adding the coding skills to every implementer brief. Run it through the last task; skip its final whole-branch review (step 4 replaces it). Keep its `Ruling:` lines for the report.
3. **Open the MR** with `superpowers:finishing-a-development-branch`: take its push-and-open-PR option without asking, as a draft MR.
4. **Review, at most 3 rounds.** Each round, in parallel and with fresh context (only the MR diff range, the plan path and findings already disputed):
   - **R1:** a reviewer dispatched per `superpowers:requesting-code-review`, its brief extended with `rules.md`: plan coverage, correctness, every rule.
   - **R2:** a subagent with `ponytail-review` and `karpathy-guidelines`: needless code, safety, overcomplication.

   Each returns lines `Blocker | Should fix | Nit — file:line — problem — fix`, or `NO FINDINGS`; drop a finding without `file:line`.
   Every Blocker and Should fix is fixed or disputed: done. Otherwise, in rounds 1–2, one fixer with `superpowers:receiving-code-review` and the coding skills fixes them or disputes one with a reason, runs the tests, commits and pushes. After round 3's review, fix nothing more.
5. **Report:** MR link, tasks built, test result, rounds used, rulings, findings still open or disputed, Nits.

Never merge, and never post review comments to the MR unless the user asks.
