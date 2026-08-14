<div align="center">

# 🧭 OpenCode CrewKit

**A minimal, native-first agent crew for [OpenCode](https://opencode.ai)**

Three primary agents. Four specialists. Two skills. Three commands.
Zero orchestration bloat.

[![License: MIT](https://img.shields.io/badge/License-MIT-2ea44f.svg)](LICENSE)
[![OpenCode](https://img.shields.io/badge/for-OpenCode-8A2BE2.svg)](https://opencode.ai)
[![Superpowers](https://img.shields.io/badge/process-Superpowers-FF6B35.svg)](https://github.com/obra/superpowers)
[![Platform](https://img.shields.io/badge/platform-macOS%20%7C%20Linux-6c757d.svg)](#)

*Built on prompt patterns from [oh-my-openagent](https://github.com/code-yeongyu/oh-my-openagent) — the tooling quality, not the orchestration weight.*

</div>

---

## Why

Most agent frameworks solve problems you don't have by adding layers you have to maintain. CrewKit goes the other way:

- **Native-first** — OpenCode agents, permissions, skills, and commands. No plugin runtime, no scheduler, no router.
- **Few agents, strong identities** — every agent has one job, one approval policy, and a completion contract.
- **Borrowed prompt quality** — role prompts descend from battle-tested OMO prompts (Sisyphus, Hephaestus, Explore, Librarian, Oracle), stripped of their runtime machinery and rewritten for native OpenCode.
- **Evidence before completion** — nothing is "done" without verification output from the same turn.

## The Crew

```mermaid
graph TD
    USER([User])

    USER --> BM[BuildMate<br/>feature engineer<br/>━━━━━━━━━<br/>collaborative<br/>approval: design gates]
    USER --> PG[PatchGuy<br/>maintenance engineer<br/>━━━━━━━━━<br/>change-controlled<br/>approval: proposed change]
    USER --> LC[LemmeCook<br/>autonomous executor<br/>━━━━━━━━━<br/>owns the outcome<br/>approval: none]

    BM & PG -->|Superpowers| SP{{skill: brainstorming → plans<br/>→ TDD → verification}}
    LC -->|own loop| OL{{execute → verify → recover}}

    BM & PG & LC --> SL[Sherlock<br/>🔍 internal code intel<br/>read-only]
    BM & PG & LC --> GG[GoogleGuy<br/>🌐 external research<br/>Context7 · Exa · GitHub]
    BM & PG & LC --> OM[OldMan<br/>🦉 advisor<br/>"you can do that, but..."]
    BM & PG -.dispatch.-> CR[CodeReviewer<br/>⚖️ spec + quality gate]

    style USER fill:#2d3142,color:#fff
    style BM fill:#2ea44f,color:#fff
    style PG fill:#d29922,color:#000
    style LC fill:#da3633,color:#fff
    style SL fill:#0969da,color:#fff
    style GG fill:#0969da,color:#fff
    style OM fill:#8250df,color:#fff
    style CR fill:#8250df,color:#fff
```

| Agent | Role | Human relationship | Approval contract |
|---|---|---|---|
| **BuildMate** | Feature builder — idea → design → approval → verified implementation | *"Build this with me."* | Material design decisions |
| **PatchGuy** | Bug fixer / bounded changes — smallest correct change, no renovation | *"Fix this, don't get creative."* | Proposed change before any edit |
| **LemmeCook** | Autonomous execution — owns the goal end-to-end, recovers from failures | *"Take this goal off my hands."* | None (blockers only) + mandatory outcome report |
| **Sherlock** | Where/how it currently works — file & symbol evidence | * investigates * | — |
| **GoogleGuy** | Official docs, upstream source, real-world usage — labeled evidence | * researches * | — |
| **OldMan** | Architecture trade-offs, failure modes, one concrete recommendation | * advises * | — |
| **CodeReviewer** | Dispatched review gate: spec compliance + quality verdicts | * reviews * | — |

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

With the native `build`/`plan` agents disabled, the default agent is **BuildMate**.

## Tooling layer

Agents get tools by responsibility — the cheapest precise tool wins.

| Capability | BuildMate | PatchGuy | LemmeCook | Sherlock | GoogleGuy | OldMan | Reviewer |
|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| Read / Glob / Grep / LSP | ✅ | ✅ | ✅ | ✅ | 📄 | ✅ | ✅ |
| AST-Grep (`sg`) | ✅ | ✅ | ✅ | 🔍 no-rewrite | ❌ | optional | ✅ |
| Context7 (official docs) | light | via GoogleGuy | ✅ | ❌ | ✅ | ❌ | ❌ |
| Exa (broad web) | via GoogleGuy | via GoogleGuy | ✅ | ❌ | ✅ | ❌ | ❌ |
| Public/GitHub code search | via GoogleGuy | via GoogleGuy | ✅ | ❌ | ✅ | ❌ | ❌ |
| Edit | approval-gated | approval-gated | ✅ | ❌ | ❌ | ❌ | ❌ |
| Run tests / typecheck | ✅ | ✅ | ✅ | git/sg only | ❌ | git/sg only | ✅ |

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
ceremony is not.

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

## Verification scenarios

The kit ships tested against representative flows:

```text
Sherlock + AST-Grep   "find every handler that catches and returns 401"
                      → structural sg run → files + matches (0 matches = evidence too)

GoogleGuy + Context7  "official retry API for library X"
                      → Context7 first → [official docs]-labeled answer

BuildMate→CodeReviewer  Superpowers review dispatch
                      → VERDICT + BLOCKER/SHOULD-FIX/NIT findings

PatchGuy bug flow     sherlock → reproduce → root cause → propose → approve → test → fix → verify
```

## Repository layout

```text
.opencode/
├── agent/
│   ├── buildmate.md        # primary — collaborative feature engineer
│   ├── patchguy.md         # primary — change-controlled maintenance
│   ├── lemmecook.md        # primary — autonomous executor
│   ├── sherlock.md         # subagent — internal code investigator
│   ├── googleguy.md        # subagent — external researcher
│   ├── oldman.md           # subagent — technical advisor
│   ├── code-reviewer.md    # subagent — dispatched review gate
│   ├── build.md            # disable stub (native build agent off)
│   └── plan.md             # disable stub (native plan agent off)
├── command/                # /build /patch /cook — routing only
└── skill/
    ├── ast-grep/
    └── change-impact-analysis/
install.sh                  # idempotent installer + environment pre-flight
AGENTS.md                   # kit conventions for agents working on this repo
```

## Credits

- **[oh-my-openagent](https://github.com/code-yeongyu/oh-my-openagent)** — role
  prompts descend from its Sisyphus (GLM variant), Hephaestus, Explore, Librarian,
  and Oracle prompts. See [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
- **[Superpowers](https://github.com/obra/superpowers)** — the process engine
  (brainstorming, planning, TDD, review, verification skills).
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
