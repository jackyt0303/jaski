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

### Fresh vs. Existing Repos

- **Fresh repo (no `openspec/specs/` or `openspec/changes/`):** Initialize OpenSpec first (`openspec init --tools <tools> --no-animation --no-copilot-cloud`), or let [apply-jaski-openspec.sh](./scripts/apply-jaski-openspec.sh) run it automatically before layering Jaski's config/schema on top.
- **Existing OpenSpec repo:** Preserve existing `openspec/specs/`, `openspec/changes/`, and repo-specific `context` in `openspec/config.yaml` while merging Jaski's testing rules and optional `jaski` schema.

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

Use [apply-jaski-openspec.sh](./scripts/apply-jaski-openspec.sh) to apply either mode safely. On fresh repositories (no `openspec/specs/` or `openspec/changes/`), it automatically runs `openspec init --tools <tools> --no-animation --no-copilot-cloud` (default `--tools none`; falls back to creating `openspec/{specs,changes}` with a warning if `openspec` is not on `PATH`). Existing `config.yaml`, `AGENTS.md`, and `openspec/schemas/jaski` are never overwritten unless `--force` is passed:

```bash
# Fresh repo: auto-init OpenSpec (with tool slash commands) + config + jaski schema + AGENTS.md
./scripts/apply-jaski-openspec.sh --target /path/to/repo --tools antigravity,claude --with-schema --with-agents-md

# Mode A: config.yaml only (auto-inits OpenSpec with --tools none if fresh)
./scripts/apply-jaski-openspec.sh --target /path/to/repo

# Mode A + AGENTS.md
./scripts/apply-jaski-openspec.sh --target /path/to/repo --with-agents-md

# Mode B: forked jaski schema + config.yaml (schema: jaski) + AGENTS.md
./scripts/apply-jaski-openspec.sh --target /path/to/repo --with-schema --with-agents-md

# Skip automatic `openspec init` on a fresh repo
./scripts/apply-jaski-openspec.sh --target /path/to/repo --no-init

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
