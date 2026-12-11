# Owner's code rules

What the owner keeps rejecting in review, most frequent first. They add to karpathy-guidelines and ponytail; where they disagree, these rules win. A reviewer reports each violation as a Blocker, naming the rule number.

## 1. Name things in the codebase's words

**Copy names from the code next to it.**
- Role names, verbs and DTO names come from neighbouring code or the server contract.
- Name a variable after its type. No invented roles, no abbreviations.

## 2. One step per line, one block per named method

**Code reads top to bottom without unpacking.**
- No nested calls; put intermediate results in named variables.
- No ternary that chooses what to return; use an `if`.
- Failure check first, and the failure handling inside its `if`.
- A block that does one thing becomes a method named after that thing.
- A blank line after each finished step; none between a call and its check.

## 3. Put each thing next to its owner

**Layout mirrors ownership.**
- A single-use type lives in its owner's file, as a private nested type when only the owner uses it.
- A feature's files share one folder named after the concern (`EventLogs`, `Tenants`, `Redis`).
- Infrastructure every host needs lives in the common module.
- A constant used in one place stays inline; one used across classes goes to the shared constants type.

## 4. Every line answers to the task

**If the task did not ask for it, it is not in the diff.**
- No unrequested refactoring, renames or edits to config, Dockerfile and tests.
- No extra logs, `try/catch`, `try/finally`, converters, wrappers or new types the change can live without.
- No optimization the data does not need: five items need no `Dictionary`.
- When a reviewer asks "why is this here?", delete it and return to the simpler shape.

## 5. Do it the way this repo already does

**Look before you build.**
- Data access, cache, serializers and contracts follow the existing pattern, here or in sibling repos.
- A client takes a request and returns a response; success and error are types under one interface.
- A hand-written copy of existing infrastructure is a defect.
- User-facing text goes through localization; code, logs and tests are in English.

## 6. Explicit only: fail loudly

**No stubs, no fallbacks.**
- A missing required value throws.
- No `??` to another source, no swallowed exception, no "skip if empty".
- Required data is not nullable: use `required`, not `= null!`; a closed set is an enum, not a string.

## 7. One concern, one owner

**Logic is not smeared across places.**
- Never give an existing class or interface a second job.
- Storage, HTTP clients and controllers hold no logic.
- A check, together with its feature flag, lives in the class that owns it.
- A service sits behind an interface; no static helpers.

## 8. Parameters go broad to narrow

**Same order everywhere.**
- Tenant, then entity, then detail: in every signature, DTO, call and cache key (`tenant:endpoint:reportType`).
- Drop a parameter another one already implies.
