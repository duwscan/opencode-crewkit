---
name: change-impact-analysis
description: Analyze a requested change without modifying code. Use when planning a behavior change, API change, or bounded change request before proposing the fix. Produces current state, requested state, delta, dependencies, impact, risks, and a proposed change with a verification plan. Use ONLY when a change request needs impact analysis before approval - not for bug reproduction or open-ended feature design.
---

# Change Impact Analysis

Analyze a requested change WITHOUT modifying any code. This skill produces understanding, not edits.

This skill does NOT ask for approval and does NOT implement anything. The calling agent owns approval policy and execution.

## When to Use

- A bounded change request exists (change X to Y, switch format, alter response shape)
- The current behavior and requested behavior can both be stated concretely
- You need to know what breaks before proposing the change

Do not use for: bug investigation with an unknown cause (use systematic debugging), or open-ended feature design (use brainstorming).

## Procedure

1. **Establish current state.** Search the repository for everything that implements or consumes the behavior in question. Use parallel searches: definition sites, call sites, tests, configs, docs.
2. **Establish requested state.** Restate it precisely enough that both states could be expressed as assertions or examples.
3. **Compute the delta.** The exact difference between the two states - not the implementation steps, the semantic difference.
4. **Trace dependencies.** Everything that touches the affected surface: direct consumers, indirect consumers (via API/schema/serialization), tests, migrations, documentation, external contracts.
5. **Assess impact and risks.** Breaking changes first. Then behavioral drift, stale consumers, migration burden, rollback difficulty.
6. **Propose the change.** The smallest correct set of edits. Explicitly out-of-scope items listed separately.

## Output Format

Produce this structure:

```yaml
current_state:
  # behavior + where it lives (files/symbols as evidence)

requested_state:
  # precise target behavior

delta:
  # the semantic difference

direct_impact:
  # modules/APIs/behaviors that must change

indirect_consumers:
  # what consumes the affected surface without changing itself

compatibility:
  breaking: true|false
  notes: ...

risks:
  # ordered by severity

proposed_change:
  # smallest correct edit set, in order

out_of_scope:
  # adjacent issues noticed but not addressed

verification_plan:
  # tests to run/update, checks to execute
```

## Rules

- Every claim about current behavior must cite a file/symbol you actually saw. If you did not see it, mark it as assumption.
- If the delta is ambiguous (multiple interpretations of the request), surface that at the top of the output - the calling agent needs it before approval.
- Never edit files during this analysis.
