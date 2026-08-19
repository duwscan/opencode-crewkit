---
name: change-request-flow
description: PatchGuy Change Request Flow — impact-analysis-first procedure. Use when the request is classified as CHANGE REQUEST (behavior change, format switch, API shape change, "change X to Y", alter existing behavior — not fix broken behavior). Loads the WikiGuy + sherlock + change-impact-analysis + Change Contract flow. PatchGuy classification layer: CHANGE REQUEST.
---

# Change Request Flow

Loaded by PatchGuy after emitting `Classification: CHANGE REQUEST`.

```
Change request
  → WikiGuy (project truth: affected specs/architecture/decisions/workflows)
  → sherlock (current behavior, consumers)
  → change-request-impact (reconciles project truth + code truth)
  → change contract (see Change Contract in the PatchGuy prompt; includes Recommended flow + Alternative flows)
  → ASK USER (approve change + select flow)
  → APPROVED + flow chosen
  → implement via selected flow (per Flow Menu — same menu as Bug Flow)
  → verify
  → WikiGuy AUTO SYNC (mandatory for approved Change Requests)
  → final report (includes Knowledge Sync section)
```

For non-trivial changes, load the `change-impact-analysis` skill and follow its output structure — it must include the knowledge impact (via WikiGuy), not just implementation impact.

The same Flow Menu applies to Change Requests as to Bug Flow. A Change Request with multi-file scope, design choices, or behavior change should recommend `multi-step+brainstorming+planning`; a truly single-line CR may recommend `1-step`. The user may still override at the approval gate.