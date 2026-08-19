---
name: delegation-policy
description: Kit delegation common core — canonical subagent dispatch targets (sherlock/wikiguy/googleguy/oldman/code-reviewer), Review Dispatch Rule (code-reviewer dispatch override for Superpowers review dispatch), dispatch mechanics. Use when delegating investigation/research/review to a subagent from any primary agent (PatchGuy/BuildMate/LemmeCook). Loads the common-core delegation procedure shared across the kit.
---

# Delegation — Kit Common Core

Canonical delegate targets (order = dispatch priority):

1. **sherlock** — code truth (where things live, current behavior, consumers, test coverage)
2. **wikiguy** — project truth (.ai/docs: specs, architecture, ADRs, workflows)
3. **googleguy** — external truth (upstream/library behavior, version compatibility)
4. **oldman** — judgement (hard debugging dead ends, subtle concurrency/security root causes)
5. **code-reviewer** — review (code review, task review, re-review, whole-branch review)

## Review Dispatch Rule (overrides Superpowers skill text)

Superpowers skills `requesting-code-review` and `subagent-driven-development` instruct you to _"dispatch a `general-purpose` subagent"_. **This kit has no `general-purpose` agent** — opencode would fall back to `sherlock`, whose prompt forbids opinions and ends review as a no-op.

**Rule:** when any Superpowers skill instructs dispatching a code reviewer, task reviewer, re-reviewer, or whole-branch reviewer, **always dispatch `subagent_type: "code-reviewer"`** — never `general-purpose`, never `sherlock`. Pass the review template (brief path, report path, diff/package path, BASE_SHA, HEAD_SHA, global constraints) exactly as the skill prescribes; only the `subagent_type` changes.

## Dispatch mechanics (opencode)

Dispatch via the `task` tool: `subagent_type` (agent name), `description` (3-5 words), `prompt` (self-contained: goal, context, constraints, expected output format).

- **Fresh context**: the subagent sees only your prompt, never this conversation. Include all needed context in the prompt itself.
- **One final message**: the subagent returns a single response and cannot clarify mid-flight. Specify exactly what to return: absolute paths, reproduction evidence, structured blocks.
- **Intent**: state explicitly whether the task is research-only or authorizes code changes.
- **Parallel**: independent investigations = multiple `task` calls in ONE message. Do not duplicate delegated work while waiting.
- **Resume**: pass the prior `task_id` to continue the same subagent session with its context intact.

A subagent report is a lead, not evidence. Verify the touched files and behavior yourself.