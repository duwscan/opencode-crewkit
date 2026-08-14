# OpenCode Agent Kit

A minimal, native-first agent system for OpenCode: three primary agents
(BuildMate, PatchGuy, LemmeCook), three intelligence subagents (Sherlock,
GoogleGuy, OldMan), one custom skill (`change-impact-analysis`), and three
routing commands (`/build`, `/patch`, `/cook`).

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
│   ├── build.md        disable stub — native build agent off (BuildMate owns this role)
│   └── plan.md         disable stub — native plan agent off (BuildMate's Superpowers flow owns planning)
├── command/
│   ├── build.md        → buildmate
│   ├── patch.md        → patchguy
│   └── cook.md         → lemmecook
└── skill/
    └── change-impact-analysis/SKILL.md
```

Native `build` and `plan` are disabled via stub files (`disable: true`). With `build`
disabled, the default agent resolves to `buildmate`. install.sh also verifies the
Superpowers plugin (required by BuildMate/PatchGuy) is configured and cached.

## Core separation (do not violate)

- **Agent prompt** = identity, authority, boundaries, delegation policy, approval policy, completion contract
- **Skill** = reusable procedure
- **Command** = user-facing entrypoint (routing only)
- **Repository specifics** = project's own AGENTS.md, never these prompts

Never duplicate the same workflow in an agent prompt and a skill or command.

## Editing conventions

- No explicit `model` in frontmatter — agents inherit the session default.
- Permission objects use pattern rules where the LAST matching rule wins:
  broad `"*"` first, narrow rules after.
- Subagents never spawn further agents (`task: deny`) and never edit (`edit: deny`).
- Agents intentionally have no OMO runtime references; prompt lineage comes from
  OMO (Sisyphus/Hephaestus/Explore/Librarian/Oracle) but all text here is adapted
  for this architecture. Internal use only — do not republish.
- LemmeCook denies Superpowers process skills via `permission.skill` patterns;
  domain skills remain allowed.

## Install / update

```
./install.sh          # idempotent; re-points existing symlinks
./install.sh --force  # replaces conflicting regular files with symlinks
```

After installing, **quit and restart opencode** — config is not hot-reloaded.

## Kit commands

- `git -C ~/opencode-agent-kit status` — check drift from installed state
- Installed files are symlinks; edit them here, changes apply everywhere.
