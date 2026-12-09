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

## 3. One concern, one owner

**Logic is not smeared across places.**
- Never give an existing class or interface a second job.
- Storage, HTTP clients and controllers hold no logic.
- A check, together with its feature flag, lives in the class that owns it.

## 4. Do it the way this repo already does

**Look before you build.**
- Data access, cache, serializers and contracts follow the existing pattern, here or in sibling repos.
- A hand-written copy of existing infrastructure is a defect.

## 5. Explicit only: fail loudly

**No stubs, no fallbacks.**
- A missing required value throws.
- No `??` to another source, no swallowed exception, no "skip if empty", no nullable for required data.

## 6. Put each thing next to its owner

**Layout mirrors ownership.**
- A single-use type lives in its owner's file.
- A feature's files share one folder named after the concern.
- A constant used in one place stays inline; one used across classes goes to the shared constants type.

## 7. Parameters go broad to narrow

**Same order everywhere.**
- Tenant, then entity, then detail: in every signature, DTO and call.
- Drop a parameter another one already implies.

## 8. Duplicate a little rather than abstract early

**Share only logic that is really shared.**
- No base class, shared DTO or pass-through service to save a few lines across two or three call sites.
