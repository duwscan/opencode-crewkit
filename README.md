<div align="center">

# 🧭 OpenCode CrewKit

**A minimal, native-first agent crew for [OpenCode](https://opencode.ai)**

Three primaries, one knowledge governor. Four specialists. Two deterministic plugins. Zero orchestration bloat.

[![License: MIT](https://img.shields.io/badge/License-MIT-2ea44f.svg)](LICENSE)
[![OpenCode](https://img.shields.io/badge/for-OpenCode-8A2BE2.svg)](https://opencode.ai)
[![Superpowers](https://img.shields.io/badge/process-Superpowers-FF6B35.svg)](https://github.com/obra/superpowers)
[![Platform](https://img.shields.io/badge/platform-macOS%20%7C%20Linux-6c757d.svg)](#status)

*Built on prompt patterns from [oh-my-openagent](https://github.com/code-yeongyu/oh-my-openagent) — the tooling quality, not the orchestration weight.*

</div>

---

## Why

Most agent frameworks solve problems you don't have by adding layers you have to maintain. CrewKit goes the other way:

- **Native-first** — OpenCode agents, permissions, skills, and commands. No plugin runtime, no scheduler, no router.
- **Few agents, strong identities** — every agent has one job, one approval policy, and a completion contract.
- **Borrowed prompt quality** — role prompts descend from battle-tested OMO prompts (Sisyphus, Hephaestus, Explore, Librarian, Oracle), stripped of their runtime machinery and rewritten for native OpenCode.
- **Evidence before completion** — nothing is "done" without verification output from the same turn.

## Status

**Beta · personal project turning OSS.** CrewKit is usable today on macOS and
Linux with [OpenCode](https://opencode.ai) and the
[Superpowers](https://github.com/obra/superpowers) plugin. Expect rough edges,
prompt-level breaking changes between releases, and a small commit history.
Windows is untested. Issues and PRs welcome — see **Contributing** below.

This is a CLI/agent kit, not a visual app, so the "screenshot" is a transcript:
the end-to-end walkthroughs in **Flows in action** below are the demo.

## The Crew

```mermaid
graph TD
    USER([User])

    USER --> BM["BuildMate<br/>feature engineer<br/>collaborative · approval: design gates"]
    USER --> PG["PatchGuy<br/>maintenance engineer<br/>change-controlled · approval: proposed change"]
    USER --> LC["LemmeCook<br/>autonomous executor<br/>owns the outcome · approval: none"]
    USER --> WG["WikiGuy<br/>knowledge governor<br/>.ai/docs · owns PROJECT TRUTH"]

    BM & PG -->|Superpowers| SP["process skills:<br/>brainstorming → plans → TDD → verification"]
    LC -->|own loop| OL["execute → verify → recover"]

    BM & PG & LC --> SL["Sherlock 🔍<br/>CODE TRUTH · read-only"]
    BM & PG & LC --> GG["GoogleGuy 🌐<br/>EXTERNAL TRUTH · Context7 · Exa · GitHub"]
    BM & PG & LC --> OM["OldMan 🦉<br/>JUDGEMENT · one recommendation"]
    BM & PG -.dispatch.-> CR["CodeReviewer ⚖️<br/>spec + quality gate"]
    WG -.verify claims.-> SL
    PG -.knowledge sync.-> WG

    style USER fill:#2d3142,color:#fff
    style BM fill:#2ea44f,color:#fff
    style PG fill:#d29922,color:#000
    style LC fill:#da3633,color:#fff
    style WG fill:#bf8700,color:#000
    style SL fill:#0969da,color:#fff
    style GG fill:#0969da,color:#fff
    style OM fill:#8250df,color:#fff
    style CR fill:#8250df,color:#fff
```

| Agent | Role | Human relationship | Approval contract |
|---|---|---|---|
| **BuildMate** | Feature builder — idea → design → approval → verified implementation | *"Build this with me."* | Material design decisions |
| **PatchGuy** | Bug fixer / bounded changes — smallest correct change, no renovation | *"Fix this, don't get creative."* | Proposed change before any edit |
| **LemmeCook** | Autonomous execution — owns the goal end-to-end, recovers from failures | *"Take this goal off my hands."* | None during execution; exactly two post-completion knowledge gates |
| **WikiGuy** | Project knowledge governor — `.ai/docs` specs/architecture/ADRs, drift detection, source-of-truth reconciliation | *"What does the project officially say — and is it still true?"* | Direct: user picks the source of truth; subagent: evidence only |
| **Sherlock** | Where/how it currently works — file & symbol evidence | investigates | — |
| **GoogleGuy** | Official docs, upstream source, real-world usage — labeled evidence | researches | — |
| **OldMan** | Architecture trade-offs, failure modes, one concrete recommendation | advises | — |
| **CodeReviewer** | Dispatched review gate: spec compliance + quality verdicts | reviews | — |

## Quick start

```bash
git clone https://github.com/duwscan/opencode-crewkit.git
cd opencode-crewkit
./install.sh
```

`install.sh` is idempotent: it symlinks agents, commands, and skills into
`~/.config/opencode/` (available in **every project**) and pre-flights your
environment:

```
✓ Superpowers plugin configured and cached
✓ AST-Grep working (ast-grep 0.42.1)
✓ Context7 MCP configured
△ Exa MCP — set EXA_API_KEY to enable
```

Then **restart opencode** (config is not hot-reloaded) and pick your entry point:

| Command | Routes to | Use for |
|---|---|---|
| `/build <feature>` | BuildMate | New features, subsystems, creative work |
| `/patch <bug or change>` | PatchGuy | Bugs, regressions, bounded behavior changes |
| `/cook <goal>` | LemmeCook | Migrations, upgrades, "make CI pass" |
| `/wiki-guy-save-it` | WikiGuy | Persist this conversation's knowledge into `.ai/docs` (verified, normalized, linked — not chat dumps) |

With the native `build`/`plan` agents disabled, the default agent is **BuildMate**.

## Tooling layer

Agents get tools by responsibility — the cheapest precise tool wins.

| Capability | BuildMate | PatchGuy | LemmeCook | WikiGuy | Sherlock | GoogleGuy | OldMan | Reviewer |
|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| Read / Glob / Grep / LSP | ✅ | ✅ | ✅ | docs+git | ✅ | 📄 | ✅ | ✅ |
| AST-Grep (`sg`) | ✅ | ✅ | ✅ | ❌ | 🔍 no-rewrite | ❌ | optional | ✅ |
| Context7 (official docs) | light | via GoogleGuy | ✅ | ❌ | ❌ | ✅ | ❌ | ❌ |
| Exa (broad web) | via GoogleGuy | via GoogleGuy | ✅ | ❌ | ❌ | ✅ | ❌ | ❌ |
| Public/GitHub code search | via GoogleGuy | via GoogleGuy | ✅ | ❌ | ❌ | ✅ | ❌ | ❌ |
| Wiki tools (`.ai/docs`) | via WikiGuy | via WikiGuy | via WikiGuy | ✅ | ❌ | ❌ | ❌ | ❌ |
| Edit | approval-gated | approval-gated | ✅ | ❌ (wiki tools only) | ❌ | ❌ | ❌ | ❌ |
| Run tests / typecheck | ✅ | ✅ | ✅ | git read-only | git/sg only | ❌ | git/sg only | ✅ |

**Search escalation policy** (shared across agents): exact text → `grep` · files →
`glob` · symbols/references → `LSP` · code shape → `AST-Grep` · official docs →
`Context7` · real-world usage → GitHub code search · broad discovery → `Exa`.

Every scoping rule is **enforced by OpenCode permission patterns**, not just
prompt suggestions — e.g. Sherlock's `edit: deny`, `task: deny`, MCP denials, and
a hard block on `sg --update-all` (no rewrites from a read-only investigator).

## Skills

| Skill | Type | Purpose |
|---|---|---|
| [`ast-grep`](.opencode/skill/ast-grep/SKILL.md) | domain | Structural search & safe rewrite via `sg`; falls back to grep+LSP when the binary is missing — and never fakes a structural search |
| [`change-impact-analysis`](.opencode/skill/change-impact-analysis/SKILL.md) | analysis | Change contract without touching code: current → requested → delta → dependencies → risks → verification plan |
| [Superpowers](https://github.com/obra/superpowers) | process | BuildMate & PatchGuy's engine: brainstorming → writing-plans → TDD → verification-before-completion |

LemmeCook deliberately **denies** Superpowers *process* skills (enforced via
`permission.skill` patterns) while keeping domain skills — autonomy is the point;
ceremony is not. CodeReviewer is scoped the inverse way: skill access is
default-deny with exactly two allows — `requesting-code-review` and
`receiving-code-review` — since it is the dispatch target of the Superpowers
review flow.

## Design principles

```text
Agent prompt  = identity · authority · boundaries · delegation · approval · completion contract
Skill         = reusable procedure
Command       = user entrypoint (routing only)
AGENTS.md     = repository specifics
```

- **No agent-of-agents.** Subagents never spawn subagents (`task: deny`).
- **Approval gates where they matter.** BuildMate stops at design decisions,
  PatchGuy stops before the diff, LemmeCook stops for nothing except true blockers.
- **Evidence before completion.** "Should pass" means unverified. LemmeCook's
  turn cannot end without an audit-style outcome report.
- **Adding a behavior rarely adds an agent.** Behavior that is always-on lives in
  prompts; reusable procedure lives in skills; advice lives in subagents.

## Flows in action

### `/build` — BuildMate (collaborative feature, approval at design gates)

```text
You: /build organization-level API keys with expiration and revocation

BuildMate:  I read this as implementation: feature request → explore → design → approve → build.

  ├─ sherlock     "existing auth model, key storage patterns, similar features"
  │               → /src/auth/api-keys.ts exists? no. token table + middleware found
  ├─ oldman       "single table vs reuse sessions schema — trade-offs?"
  │               → recommendation: separate `api_keys` table, effort Medium, confidence high
  ├─ Superpowers  brainstorming → design doc
  └─ ⏸ APPROVAL GATE — material decisions:
       1. New `api_keys` table + migration (schema change)     ← needs you
       2. Revocation = hard delete vs soft revoke flag         ← needs you

You:   separate table, soft revoke flag. Approved.

BuildMate:  plan (Superpowers writing-plans) → TDD implementation
           → tests green, typecheck clean → code-reviewer dispatch
           → VERDICT: APPROVED_WITH_NITS (2 nits, fixed)
           Done. Migrations in /db/migrations/0042_api_keys.sql, tests in /tests/auth/.
```

Note the gate: BuildMate investigates freely but stops at **material design
decisions** (schema, API shape, dependencies) and never asks about trivia.

### `/patch` — PatchGuy (bug: root cause before any edit)

```text
You: /patch users occasionally get logged out during concurrent API requests

PatchGuy:   I read this as a bug: sherlock → evidence → root cause → propose → approve → fix.

  ├─ sherlock    session refresh flow, middleware, token rotation
  │              → 3 refresh paths found, /src/auth/refresh.ts:41 suspicious
  ├─ reproduce   concurrent curl -j 2 refreshes → one 401 reproduced ✓
  ├─ Superpowers systematic-debugging
  │              root cause: double refresh race — second request revokes the
  │              token pair the first request just wrote (no lock, check-then-act)
  └─ ⏸ APPROVAL GATE — proposed minimal fix:
       add per-user mutex in refresh handler + regression test
       (NOT a session-subsystem rewrite)

You:   approved.

PatchGuy:   regression test (red: reproduced race) → implement lock → test green
           → auth suite 34/34 → typecheck ✓
           Fixed. Root cause: check-then-act race at refresh.ts:41. Touched 2 files.
           Pre-existing unrelated flake in /tests/mail noted, not touched.
```

### `/patch` — PatchGuy (change request: impact analysis before approval)

```text
You: /patch change SessionResponse from "userId" to "user.id" (nested)

PatchGuy:   I read this as a change request: current state → delta → impact → contract → approve.

  ├─ sherlock               consumers of SessionResponse: serializer, 2 frontends,
  │                         6 integration tests, mobile client (external)
  ├─ skill: change-impact-analysis
  │    current_state:  { userId: string }          — serializer.ts, 11 references
  │    requested_state: { user: { id: string } }
  │    compatibility:  breaking: true  (mobile client pinned to old shape)
  │    risks: stale consumers, contract tests, API docs
  │    proposed_change: serializer → contract test → frontends → API docs → version header
  └─ ⏸ APPROVAL GATE — breaking change, mobile needs a release note

You:   approved, add X-API-Version header.

PatchGuy:   implements exactly the contract → all consumers migrated → verify → done.
            PatchGuy fixes the thing. It does not renovate the neighborhood.
```

### `/cook` — LemmeCook (autonomous: no ceremony, mandatory outcome report)

```text
You: /cook migrate this package to the new SDK version and make CI pass

LemmeCook:  goal understood: bump sdk v2 → v3, all checks green. Stopping condition: CI ✓

  ├─ local survey        grep + LSP: 47 call sites, 12 use removed API
  ├─ AST-Grep            sg run -p '$SDK.createClient($$$A)' — repository-wide shape migration
  ├─ Context7 (direct)   v3 migration guide: createClient → initClient, auth moved to options
  ├─ code search (direct) how 3 major OSS repos handle the auth move
  ├─ implement           47 sites migrated, no delegation ceremony for small lookups
  ├─ recover             build fails → read error → peer dep conflict → different approach ✓
  └─ verify              build ✓ · typecheck ✓ · 61/61 tests ✓ · CI green ✓

  ## Goal        migrate sdk v2→v3, CI passing (unchanged after investigation)
  ## Changed     14 files, sdk ^3.1.0, config/auth wiring
  ## Decisions   kept compat shim for initClient (removed in 2 call sites only);
  ##             upstream pattern C chosen over A (smaller diff, same behavior)
  ## Verified    build, typecheck, 61/61 tests, CI run #1842 green — this turn
  ## Remaining   shim removable after Q3 deprecation; flagged in CHANGELOG
```

No approval stops, no "should I proceed?" — and the turn **cannot end** without
that report or with a claimed-but-unrun verification.

### Sherlock — delegated internal investigation (structural)

```text
BuildMate → sherlock: "find every handler that catches an error and returns a 401.
                       thoroughness: very thorough."

sherlock:
  <analysis> literal: catch→401 handlers · actual: auth-error surface for the
             new middleware · success: complete call-site list to wrap </analysis>
  tools:     grep 'catch' + LSP references + sg run -p 'catch ($E) { $$$R.status(401)$$$ }' -l ts
  <results>
    <files>
    - /src/api/session.ts - catch → 401 (session expired), 2 sites
    - /src/api/oauth.ts   - catch → 401 (token validation), 1 site
    </files>
    <answer> three 401 catch sites, all inside authMiddleware error path;
             note: 2 more handlers return 403 — included since intent analysis
             suggests you want the auth-failure surface, not literally 401 </answer>
    <next_steps> wrap all three in the new middleware; 403s need a decision </next_steps>
  </results>
```

Sherlock never edits (`edit: deny`), never spawns agents (`task: deny`), never
opines — evidence only, absolute paths always.

### GoogleGuy — delegated external research (labeled evidence)

```text
PatchGuy → googleguy: "official retry/timeout API for ky — started failing
                       after upgrading to 1.x"

googleguy:
  classify: TYPE A (conceptual/docs) → Context7 first
  tools:   Context7 resolve /sindresorhus/ky → query retry + timeout

  **retry** [official docs]: RetryOptions { limit: 2, methods: [...], statusCodes:
  [408,413,429,500,502,503,504], backoff: exponential, retryOnTimeout: false }
  **timeout** [official docs]: 10s per attempt, throws TimeoutError; v1 changed
  per-attempt → separate totalTimeout option  ← likely your regression
  **cross-check** [real-world implementation] ky repo test suite confirms v1
  breaking change (github.com/sindresorhus/ky/blob/<sha>/…#L88-L96)
```

Local-code questions bounce back to Sherlock; every claim carries a source link
and an evidence label — `[official docs]`, `[real-world implementation]`, or
`[community discussion]`.

### OldMan — consulted judgement (evidence in, one recommendation out)

```text
LemmeCook → oldman: "cache invalidation: event-bus push vs TTL sweep?
                      evidence: 3 services, Redis, p95 read 40ms, attached schema"

oldman:
  Bottom line: TTL sweep (60s) + write-through now; the event bus buys you
  nothing until service C stops writing around the cache. Effort: Short.
  Confidence: high.
  Action plan: 1) TTL 60s on all three keys 2) write-through on service A/B
               mutation paths 3) load test p95 4) revisit trigger below
  Watch out for: service C's dual writes — stale window up to TTL, acceptable?
  Escalation trigger: if p99 freshness matters later, add the event bus for
  service C's keys only.

  Why not the bus now: 2x infra, ordering problems, and your p95 target doesn't
  need it. "You can do that... here's what you'll regret later."
```

OldMan consumes provided evidence, never fetches docs (MCP denied), never edits,
returns exactly one primary recommendation.

### CodeReviewer — dispatched review gate

```text
BuildMate → code-reviewer (Superpowers requesting-code-review):
  "Review Task 2: install.sh hardening. Requirements: safe re-runs,
   --force confirmation, nullglob. Range: a1b2c3..d4e5f6"

code-reviewer:
  VERDICT: REQUEST_CHANGES

  [BLOCKER]   install.sh:38 — set -e aborts mid-install if a target is a
              directory; --force rm fails → half-installed state. Fix: type check
              + explicit refuse before rm.
  [SHOULD-FIX] install.sh:12 — no nullglob; empty source dir creates a literal
              '*.md' symlink. Fix: shopt -s nullglob + source-dir guard.
  [NIT]       install.sh:5 — comment promises "after confirmation", none exists.

  Verification performed: bash -n ✓, ran installer in a temp HOME ✓ (failed at
  case 1, confirming the blocker), shellcheck 3 warnings.
  Residual risk: exotic pre-existing states (symlink loops) untested.
```

Read-only on the checkout (all mutating git commands denied at the permission
layer), runs the tests itself, verdict-first output, severity-gated findings.

**Dispatch pinning.** Superpowers skills hardcode `general-purpose` as the
reviewer `subagent_type`. This kit has no `general-purpose` agent, so
BuildMate/PatchGuy carry a Review Dispatch Rule that overrides the skill text
and dispatches `subagent_type: "code-reviewer"` directly. The skill's template
content (brief, report, diff package, SHAs) is preserved; only the
`subagent_type` changes. `code-reviewer`'s description is keyword-rich for the
match, and `sherlock`'s description leads with "NOT a code reviewer" so
description-similarity dispatch no longer falls back to Sherlock.

### WikiGuy — project truth, drift detection, reconciliation

```text
You: @wikiguy does the current implementation satisfy the accepted auth spec?

WikiGuy:   PROJECT TRUTH query → wiki_search/wiki_read .ai/docs
  ├─ spec found      .ai/docs/specs/auth-session.md — normative, accepted,
  │                  verified_commit b06768c, covers src/auth/**
  ├─ claim check     dispatch Sherlock: "verify: sessions stored in Redis
  │                  via RedisSessionStore" → DRIFT (store = postgres)
  └─ wiki_freshness  STALE_CANDIDATES (src/auth/session.ts changed after
                     verified_commit)

  ⏸ SOURCE-OF-TRUTH RECONCILIATION (direct mode — never silently picks a side):
    Project knowledge: sessions in Redis
    Verified implementation: sessions in PostgreSQL
    [Implementation is correct — update project knowledge]
    [Specification is correct — mark IMPLEMENTATION_DRIFT]
    [Do not reconcile yet]

You:   implementation is correct.

WikiGuy:   Wiki Update Plan → wiki_save_concept (spec updated, verified_commit
           refreshed, ADR-006 superseded + ADR-014 created rather than
           rewriting decision history) → wiki_sync → wiki_validate
           → Knowledge Updated report. Git recency was freshness evidence,
           never authority — your choice was.
```

Dispatched as subagent (PatchGuy/LemmeCook/BuildMate), the same conflict
returns as structured YAML (`status: CONFLICT`, documented/implemented,
freshness commits, `requires_reconciliation: true`, options) — never a
question to the user, never an autonomous authority pick.

## Verification scenarios

The flows above were exercised live during development:

```text
Sherlock + AST-Grep        structural "async function containing try" search in a real monorepo
                           → real sg run, 0 matches returned as evidence + pattern caveats
GoogleGuy + Context7       ky retry/timeout API → [official docs]-labeled answer
BuildMate→CodeReviewer     dispatched review → VERDICT + severity findings (caught 3 real installer bugs)
BuildMate→Sherlock         delegation round-trip with structured <results> evidence
```

## Repository layout

```text
.opencode/
├── agent/
│   ├── buildmate.md        # primary — collaborative feature engineer
│   ├── patchguy.md         # primary — change-controlled maintenance
│   ├── lemmecook.md        # primary — autonomous executor
│   ├── wikiguy.md          # all — project knowledge governor (.ai/docs)
│   ├── sherlock.md         # subagent — internal code investigator
│   ├── googleguy.md        # subagent — external researcher
│   ├── oldman.md           # subagent — technical advisor
│   ├── code-reviewer.md    # subagent — dispatched review gate
│   ├── build.md            # disable stub (native build agent off)
│   ├── plan.md             # disable stub (native plan agent off)
│   └── explore.md          # disable stub (native explore agent off; Sherlock owns the role)
├── command/                # /build /patch /cook /wiki-guy-save-it — routing only
├── plugin/
│   ├── wiki-guy.ts         # wiki_search/read/freshness/save_concept/validate/sync
│   └── superpowers-gate.ts # strips superpowers bootstrap from non-superpowers agents
└── skill/
    ├── ast-grep/
    └── change-impact-analysis/
install.sh                  # idempotent installer + environment pre-flight
AGENTS.md                   # kit conventions for agents working on this repo
```

Deeper design lives in the knowledge corpus:
[`.ai/docs/architecture/crewkit-architecture.md`](.ai/docs/architecture/crewkit-architecture.md)
(the authoritative architecture doc, kept in sync with the code via WikiGuy) and
the [ADR set](.ai/docs/decisions).

## FAQ

**Do I have to use all the agents?**
No. The default agent is BuildMate; pick `/build`, `/patch`, `/cook`, or
`/wiki-guy-save-it` as needed. The subagents (Sherlock, GoogleGuy, OldMan,
CodeReviewer) are dispatched for you — you never invoke them directly.

**Does it work without Superpowers?**
BuildMate and PatchGuy depend on Superpowers process skills (brainstorming,
plans, TDD, review). LemmeCook, WikiGuy, and the four subagents do not — they
run with Superpowers *denied*. `install.sh` pre-flights Superpowers and warns
if it is missing.

**What is `.ai/docs`?**
The project-knowledge corpus (specs, architecture, ADRs, workflows) that WikiGuy
governs. Optional — the kit works without it — but recommended for any repo
where you want accepted decisions to survive chat compaction. See
[`wiki-guy-save-it`](.opencode/command/wiki-guy-save-it.md).

**Can I use a different model per agent?**
Yes. Each agent declares `model:` in its frontmatter (provider-prefixed, e.g.
`ollama-cloud/glm-5.2`). Change it freely — see `opencode models` for IDs.

**Does it phone home?**
No telemetry. The installer checks your local environment (Superpowers cache,
ast-grep binary, MCP config) and prints warnings; nothing is reported anywhere.
External research tools (Context7, Exa, GitHub search) only run when an agent
dispatches them.

## Contributing

Issues and pull requests welcome at
[github.com/duwscan/opencode-crewkit/issues](https://github.com/duwscan/opencode-crewkit/issues).
There is no formal `CONTRIBUTING.md` yet — keep changes aligned with the kit's
core separation (agent prompt = identity/authority/boundaries/delegation/
approval/completion; skill = reusable procedure; command = routing only) and
run `./install.sh` to verify your changes load. Agent-prompt authoring rules
live in [AGENTS.md](AGENTS.md) and
[`.ai/docs/specs/agent-prompt-contract.md`](.ai/docs/specs/agent-prompt-contract.md).

## Security

To report a security vulnerability, use
[GitHub private security advisories](https://github.com/duwscan/opencode-crewkit/security/advisories/new)
rather than a public issue. This kit runs locally and makes no network calls of
its own; its only external surface is the MCP servers and plugins you configure
in your own `~/.config/opencode/opencode.json`.

## Credits

- **[oh-my-openagent](https://github.com/code-yeongyu/oh-my-openagent)** — role
  prompts descend from its Sisyphus (GLM variant), Hephaestus, Explore, Librarian,
  and Oracle prompts. See [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
- **[Superpowers](https://github.com/obra/superpowers)** — the process engine
  (brainstorming, planning, TDD, review, verification skills).
- **[OpenWiki](https://github.com/google/openwiki)** — OKF lifecycle, docs-only
  write guard, index synchronization, and no-op change detection concepts
  behind WikiGuy's knowledge runtime.
- **[OpenCode](https://opencode.ai)** — the harness this is native to.

## License

[MIT](LICENSE) for this repository's original content, with attribution notices
for OMO-derived prompt content preserved in [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md)
(OMO content: free non-commercial distribution per its Sustainable Use License).

<div align="center">

**[Report a bug](https://github.com/duwscan/opencode-crewkit/issues)** ·
**[Request an agent](https://github.com/duwscan/opencode-crewkit/issues)** ·
Made with ☕ and too many agent frameworks

</div>
