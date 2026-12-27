# jaski

Personal cross-agent skill collection and opinionated [OpenSpec](https://github.com/Fission-AI/OpenSpec) configuration/schema kit. Installable via `npx skills` (works with Antigravity, Claude Code, Codex, Cursor, and other Agent Skills-compatible tools) or directly as an Antigravity plugin.

## Included Skills

| Skill                                                                  | Description                                                                                                                                                                               |
| ---------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [`jaski-openspec`](./skills/jaski-openspec/SKILL.md)                   | Applies Jaski's OpenSpec defaults (`openspec/config.yaml`, `AGENTS.md`, and optional forked `jaski` workflow schema preserving standard `proposal -> specs -> design -> tasks`). |
| [`openspec-testing-policy`](./skills/openspec-testing-policy/SKILL.md) | Deterministic, low-bloat testing policy for OpenSpec repositories anchored to 1-to-1 `Scenario:` ownership.                                                                               |

## Install

Preview all skills detected in this repository:

```bash
npx skills add <your-github-username>/jaski --list
```

Install all skills globally across your coding agents:

```bash
npx skills add <your-github-username>/jaski -g
```

Install a single skill:

```bash
npx skills add <your-github-username>/jaski -g --skill jaski-openspec
```

Update installed skills later:

```bash
npx skills update
```

## Fallback Install (Corporate Networks Blocking `npx`)

Clone the repo locally and register the `skills/` directory in Antigravity's global config (`~/.gemini/config/skills.json`):

```bash
git clone https://github.com/<your-github-username>/jaski.git ~/jaski
```

```json
{
  "entries": [
    { "path": "~/jaski/skills" }
  ]
}
```

### Antigravity Native Plugin Option

Because this repo includes a root [`plugin.json`](./plugin.json), you can also register the repo directory directly in `~/.gemini/config/plugins.json`:

```json
{
  "entries": [
    { "path": "~/jaski" }
  ]
}
```

## Quick Usage (OpenSpec Bootstrap)

After installing `jaski-openspec`, run the bundled script from inside your target repository (or ask your agent to apply the `jaski-openspec` skill). It automatically updates `openspec/config.yaml` and `AGENTS.md`, validates required skill files and assets upfront, and on fresh repos without `openspec/specs/` or `openspec/changes/` runs `openspec init` first (`--tools` defaults to `none`; pass `--no-init` to skip):

```bash
cd /path/to/repo

# Mode A: auto-init (if fresh) + config.yaml + AGENTS.md using standard spec-driven schema
/path/to/jaski/skills/jaski-openspec/scripts/apply-jaski-openspec.sh

# Mode B: auto-init (if fresh) + config.yaml + AGENTS.md + forked jaski schema
/path/to/jaski/skills/jaski-openspec/scripts/apply-jaski-openspec.sh --with-schema

# Fresh repo with tool-specific OpenSpec slash commands generated too
/path/to/jaski/skills/jaski-openspec/scripts/apply-jaski-openspec.sh --tools antigravity,claude --with-schema
```

## Adding New Personal Skills

1. Create a new directory: `skills/<skill-name>/`.
2. Add `skills/<skill-name>/SKILL.md` with YAML frontmatter:
   ```markdown
   ---
   name: <skill-name>
   description: >-
     Clearly describe what this skill does and when an agent should trigger it.
   license: MIT
   ---
   ```
   - `name` must match the directory name (lowercase alphanumeric and hyphens only).
   - `description` must be concise (<= 1024 characters) and trigger-focused.
3. Put supporting files under optional subdirectories:
   - `assets/` — templates, starter configs, schemas
   - `references/` — detailed docs or checklists loaded on demand
   - `scripts/` — executable helper scripts
4. Commit and push to `main`, then run `npx skills update` on your other machines.

## License

MIT
