# OpenCode CrewKit

A minimal, native-first agent system for OpenCode: three primary agents
(BuildMate, PatchGuy, LemmeCook), four intelligence subagents
(Sherlock, GoogleGuy, OldMan, CodeReviewer), two custom skills (`ast-grep`,
`change-impact-analysis`), three routing commands (`/build`, `/patch`,
`/cook`), and one deterministic plugin (`superpowers-gate.ts`).

Three truths: CODE → Sherlock · EXTERNAL → GoogleGuy · JUDGEMENT → OldMan.

Source of truth: this repo. Installed into `~/.config/opencode/` via
per-file symlinks (run `./install.sh`).

## Layout

```
.opencode/
├── agent/
│   ├── buildmate.md    primary — collaborative feature engineer (Superpowers + approval gates)
│   ├── patchguy.md     primary — change-controlled maintenance (investigate → propose → approve → fix)
│   ├── lemmecook.md    primary — autonomous executor (goal ownership + outcome report)
│   ├── sherlock.md     subagent — read-only internal code investigator
│   ├── googleguy.md    subagent — external docs/source researcher
│   ├── oldman.md       subagent — read-only technical advisor
│   ├── code-reviewer.md subagent — dispatched review specialist (target for Superpowers review dispatch)
│   ├── build.md        disable stub — native build agent off (BuildMate owns this role)
│   ├── plan.md         disable stub — native plan agent off (BuildMate's Superpowers flow owns planning)
│   └── explore.md      disable stub — native explore agent off (Sherlock owns this role; general kept for Superpowers subagent dispatch)
├── command/
│   ├── build.md        → buildmate
│   ├── patch.md        → patchguy
│   └── cook.md         → lemmecook
├── plugin/
│   └── superpowers-gate.ts strips superpowers bootstrap from non-superpowers agents (strip-list, allow-by-default)
└── skill/
    ├── ast-grep/SKILL.md
    ├── bug-flow/SKILL.md
    ├── change-impact-analysis/SKILL.md
    ├── change-request-flow/SKILL.md
    └── delegation-policy/SKILL.md
```

Native `build` and `plan` are disabled via stub files (`disable: true`). With `build`
disabled, the default agent resolves to `buildmate`. install.sh also verifies the
Superpowers plugin (required by BuildMate/PatchGuy) is configured and cached.

`code-reviewer` is the one deliberate exception to "no agent per behavior":
Superpowers skills (`requesting-code-review`, `subagent-driven-development`)
instruct dispatching a `general-purpose` subagent — but this kit has no
`general-purpose` agent, and the model would otherwise improvise and pick
Sherlock, whose prompt forbids opinions. Three layers pin the dispatch:

1. **BuildMate & PatchGuy** carry an explicit Review Dispatch Rule that overrides
   Superpowers skill text: any code/task/re-review/whole-branch review dispatch
   must use `subagent_type: "code-reviewer"` — never `general-purpose`, never
   `sherlock`. The skill's template content (brief, report, diff package, SHAs)
   is preserved; only the `subagent_type` changes.
2. **`code-reviewer` description** is keyword-rich for the dispatch match
   ("code review", "task reviewer", "re-review", "spec compliance", "verdict",
   "BLOCKER / SHOULD-FIX / NIT", "requesting-code-review",
   "subagent-driven-development", "receiving-code-review").
3. **`sherlock` description** leads with "NOT a code reviewer and NOT a task
   reviewer" and avoids review-quality keywords, so description-similarity
   dispatch no longer favors Sherlock for review work.

## Core separation (do not violate)

- **Agent prompt** = identity, authority, boundaries, delegation policy, approval policy, completion contract
- **Skill** = reusable procedure
- **Command** = user-facing entrypoint (routing only)
- **Repository specifics** = project's own AGENTS.md, never these prompts

Never duplicate the same workflow in an agent prompt and a skill or command.

## Tooling Layer

Local intelligence: read, glob, grep, LSP, AST-Grep (`ast-grep` skill, `sg` CLI).
External intelligence: Context7 MCP (official docs), Exa MCP (broad web, needs
`EXA_API_KEY` + `enabled: true`), GitHub/public code search (`gh search code` —
vendor-neutral "public code search" in prompts; no hard-coded grep.app dependency).

| Capability | BuildMate | PatchGuy | LemmeCook | Sherlock | GoogleGuy | OldMan |
|---|---|---|---|---|---|---|
| Local tools (read/glob/grep/LSP) | yes | yes | yes | yes | read-only manifests | grep/read |
| AST-Grep | yes | yes | yes | yes (no rewrite) | no | optional (no rewrite) |
| Context7 | lightweight | via GoogleGuy | yes | no | yes | no |
| Exa / web search | via GoogleGuy | via GoogleGuy | yes | no | yes | no |
| Public code search | via GoogleGuy | via GoogleGuy | yes | no | yes | no |

MCP servers live in `~/.config/opencode/opencode.jsonc` (not symlinked from this
repo — it is the user's global config). install.sh checks they are registered.
Per-agent scoping is enforced by permission patterns (`context7_*: deny`,
`exa_*: deny` on Sherlock/OldMan).

`sg` is not auto-installed. If missing, the ast-grep skill falls back to
grep+LSP and says so. Install: `brew install ast-grep`.

## Superpowers gate

The upstream superpowers plugin injects its bootstrap into the first user
message of every session step — including subagent sessions — because its
hook receives no agent context. `superpowers-gate.ts` runs after superpowers
(auto-discovered plugins register after config-declared ones) and splices the
bootstrap out for a strip-list of agents: sherlock, googleguy, oldman,
lemmecook, code-reviewer, native general/scout/explore, and
title/summary/compaction (defense-in-depth — hidden agents currently use a
separate LLM path that bypasses the transform). Allow-by-default: unknown
agents keep the bootstrap. If upstream changes the bootstrap format, the gate
no-ops (fail-safe); install.sh greps the cached superpowers.js for the markers
and warns on drift.

Superpowers artifacts (plans/specs) are redirected to `.ai/superpowers/` by
`GLOBAL-RULES.md` (managed block appended to the global AGENTS.md);
`.superpowers/sdd` is plugin-scripted and cannot be redirected without forking.

## Editing conventions

- Every active agent declares an explicit `model:` in frontmatter (default
  `zai-coding-plan/glm-5.3`). Change per agent freely — see `opencode models`
  for available IDs; the value must carry the provider prefix.
- Permission objects use pattern rules where the LAST matching rule wins:
  broad `"*"` first, narrow rules after.
- Subagents never spawn further agents (`task: deny`) and never edit
  (`edit`/`write`/`patch` all denied — `edit` alone is not enough; `write`
  and `patch` are separate tools).
- Agents intentionally have no OMO runtime references; prompt lineage comes from
  OMO (Sisyphus/Hephaestus/Explore/Librarian/Oracle) adapted for this architecture.
  See THIRD-PARTY-NOTICES.md for attribution — OMO-derived content is distributable
  free of charge for non-commercial use under its Sustainable Use License.
- Skill loading per agent: GoogleGuy/OldMan set
  `tools: { skill: false }` (skill tool fully disabled, `<available_skills>`
  omitted from context). CodeReviewer uses `permission.skill` default-deny
  with exactly two allows — `requesting-code-review` and
  `receiving-code-review` (the Superpowers review procedure it is dispatched
  by). Sherlock/LemmeCook keep the skill tool for domain
  skills (ast-grep, docker, ...) but deny all 14 Superpowers process skills
  via `permission.skill` patterns. BuildMate/PatchGuy use Superpowers freely.

## Install / update

```
./install.sh          # idempotent; re-points existing symlinks
./install.sh --force  # replaces conflicting regular files with symlinks
```

After installing, **quit and restart opencode** — config is not hot-reloaded.

## Kit commands

- `git -C ~/opencode-crewkit status` — check drift from installed state
- Installed files are symlinks; edit them here, changes apply everywhere.
