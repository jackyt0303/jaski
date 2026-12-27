# Agent & Testing Guide

This repository uses **OpenSpec** (`openspec/`) for spec-driven development.

## Quick Commands

```bash
# Run test suite (replace with this repository's command)
<test-command>
```

## OpenSpec Testing Policy

Anchor tests to **Units of Behavior** (`Scenario:` blocks in `openspec/specs/*/spec.md`), not individual functions or plain DTOs:

- **1-to-1 Scenario Ownership:** Every testable `Scenario:` maps to **1 deterministic test** (or 1 parametrized case) in **1 owning file**.
- **Task Traceability:** Every test task in `openspec/changes/*/tasks.md` MUST cite the exact `Scenario:` name(s) and its single owning test file. Never create per-layer test tasks (e.g., schema + unit + api + e2e) for one capability.
- **Delta Hygiene:** `ADDED` scenario -> add 1 test/case; `MODIFIED` -> update the owning test; `REMOVED` -> delete its test. Update or parametrize existing tests instead of appending duplicates.

## Test Boundary Map

Adapt the filenames below to this repository's stack. Each test belongs in exactly one layer:

| File | Owns | Keeps Real | Fakes / Mocks |
| --- | --- | --- | --- |
| `<feature-suite-file>` *(Primary feature suite)* | Public contracts (HTTP routes, CLI commands, entry points), orchestration flows, auth/permissions, error statuses, multi-step invariants | App routing, validation, domain logic, pipeline orchestration | External I/O boundaries only (network/LLM/3P APIs, env vars, clock, ephemeral DB) via a shared boundary fake |
| `<domain-suite-file>` *(Domain engine)* | Complex pure/local logic (parsers, heuristics, scoring/pricing math, state machines, security classifiers) | Public domain entry points + real in-memory inputs | None (except malformed inputs) |
| `<adapter-suite-file>` *(External adapter)* | Config resolution, protocol fallback, retries, response parsing, error normalization | Public adapter API | Fake transport injected at the outer SDK/HTTP boundary |
| `<smoke-suite-file>` *(Scale / wiring smoke — 1–3 tests max)* | End-to-end wiring or large-payload smoke path | Full stack wiring | Offline stub transport only — never duplicate feature permutations here |

## Boundary Fakes Over Canned Demo Mocks

Prefer a shared boundary fake (recording outbound requests/payloads and returning scripted responses or errors) over static "demo/mock key" short-circuits that ignore request inputs.

## Explicit Do-Not-Test Guardrails

1. **No DTO / type-system boilerplate:** Never test model instantiation, default values, required-field validation errors, or enum/literal acceptance unless the model implements custom non-trivial validation logic.
2. **No multi-layer duplication:** Never test the same scenario in both a lower-level unit test and a boundary/API test (or both API and smoke/E2E). Pick ONE owning layer.
3. **No white-box / private coupling:** Never call private methods, assert internal helper call counts, assert exact prompt/SQL strings via mock call args, or assert logger prose or human-readable UI/progress/error copy. Assert structured outcomes (status codes, response fields, domain flags, event types, persisted state, and captured external payloads).
4. **No over-specified payloads or magic numbers in boundary tests:** Test exact math formulas once in the Domain Engine suite; assert partial matches and relational invariants (e.g., `after < before`) in boundary/API tests.
5. **Parametrize transport variants:** Use parametrized/table-driven tests for equivalent input channels (e.g., form field vs. HTTP header) instead of copying test bodies.
