---
name: jaski-openspec
description: >-
  Bootstrap or update a repository's OpenSpec configuration using Jaski's
  opinionated defaults (`openspec/config.yaml`, optional `AGENTS.md`, and an
  optional forked `jaski` workflow schema preserving the standard
  proposal -> specs -> design -> tasks flow). Use when setting up OpenSpec in a
  new repo, updating `openspec/config.yaml` with deterministic testing rules, or
  installing the custom `jaski` OpenSpec schema.
license: MIT
---

# Jaski OpenSpec Kit

Applies Jaski's OpenSpec configuration and deterministic, 1-to-1 `Scenario:`-mapped testing policy without changing the familiar `proposal -> specs -> design -> tasks` workflow.

## Modes

### Mode A — Config Update on Standard `spec-driven` (Default)

Use when you want the built-in `spec-driven` schema with Jaski's `context`, `rules.tasks`, and `operations.apply.guidance`:

1. Copy (or merge if `openspec/config.yaml` already exists) [config.yaml](./assets/config.yaml) into `<repo>/openspec/config.yaml`.
2. Preserve any existing repo-specific context and replace placeholder test-boundary paths with the target repository's actual test layout.
3. Optionally scaffold `<repo>/AGENTS.md` from [AGENTS.md](./assets/AGENTS.md) and fill in `<test-command>` and the suite file placeholders.

### Mode B — Forked `jaski` Schema

Use when you want the deterministic testing rules baked directly into the OpenSpec schema instructions themselves (all 4 artifacts and dependencies remain identical to `spec-driven`):

1. Copy [assets/schemas/jaski/](./assets/schemas/jaski/) into `<repo>/openspec/schemas/jaski/`.
2. Set `schema: jaski` in `<repo>/openspec/config.yaml`.
3. Optionally scaffold `<repo>/AGENTS.md` from [AGENTS.md](./assets/AGENTS.md) and adapt placeholders to the target repository.

> Note: Project-local OpenSpec schemas are marked experimental in OpenSpec CLI 2.x.

## Helper Script

Use [apply-jaski-openspec.sh](./scripts/apply-jaski-openspec.sh) to apply either mode safely (refuses to overwrite existing files unless `--force` is passed):

```bash
# Mode A: config.yaml only
./scripts/apply-jaski-openspec.sh --target /path/to/repo

# Mode A + AGENTS.md
./scripts/apply-jaski-openspec.sh --target /path/to/repo --with-agents-md

# Mode B: forked jaski schema + config.yaml (schema: jaski) + AGENTS.md
./scripts/apply-jaski-openspec.sh --target /path/to/repo --with-schema --with-agents-md

# Overwrite existing config.yaml, AGENTS.md, or openspec/schemas/jaski
./scripts/apply-jaski-openspec.sh --target /path/to/repo --with-schema --with-agents-md --force
```

## Verification

After applying to a target repository:

1. Validate `openspec/config.yaml` parses cleanly as YAML:
   ```bash
   python3 -c "import yaml; yaml.safe_load(open('openspec/config.yaml')); print('OK')"
   ```
2. If Mode B (`--with-schema`) was used, validate the project-local schema:
   ```bash
   openspec schema validate jaski
   ```
3. Customize placeholders (`<test-command>`, suite file names, and repo-specific notes) in `openspec/config.yaml` and `AGENTS.md` before committing.
