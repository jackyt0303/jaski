---
name: openspec-testing-policy
description: >-
  Deterministic, low-bloat testing policy for OpenSpec (spec-driven development)
  repositories. Use when configuring `openspec/config.yaml` or `AGENTS.md`,
  authoring `openspec/changes/*/tasks.md`, implementing OpenSpec changes, or
  refactoring over-specified unit test suites so tests verify core feature
  contracts without breaking on routine implementation tweaks.
license: MIT
---

# OpenSpec Testing Policy

Prevent test bloat and churn across iterative OpenSpec feature progression by anchoring tests to **spec-level behavior** instead of **function-level implementation**.

## Core Principle: Unit of Behavior, Not Unit of Code

- **Specs (`openspec/specs/*/spec.md`)** define the durable behavioral contract (`Requirement` + `WHEN / THEN` `Scenario:`). Tests belong here.
- **Design & Tasks (`design.md`, `tasks.md`)** define internal implementation details. Do **not** mirror internal functions, DTOs, or helper seams 1-to-1 with solitary unit tests.
- **Delta Progression (`ADDED` / `MODIFIED` / `REMOVED`)**:
  - `ADDED` scenario -> add 1 deterministic test (or 1 parametrized case).
  - `MODIFIED` scenario -> update *only* the test owning that scenario.
  - `REMOVED` scenario -> delete its test.
  - If an unrelated test breaks during a feature delta, that test was **over-specified**—loosen or re-home it rather than patching brittle assertions.

## 1. Deterministic Test Budget (1-to-1 Scenario Ownership)

1. **One Scenario, One Owning Layer:** Every testable `Scenario:` in an OpenSpec spec maps to **1 deterministic test** (or 1 parametrized case) in **1 owning test file**. Never test the same behavior across schema, unit, API, and E2E files.
2. **Task-Level Traceability:** In `openspec/changes/*/tasks.md`, **never** generate per-layer test checklists (`test_schemas` + `test_service` + `test_api` + `test_e2e`) for a single capability. Every test task MUST specify:
   - The exact `Scenario:` name(s) from `specs/` it verifies.
   - The **single owning test file**.
3. **Update Before Appending:** When extending an existing capability, prefer adding a parametrized case or updating the existing feature test over appending near-duplicate test functions.

## 2. Standard Non-Overlapping Test Boundaries

Assign every repo's backend/core tests to clear, non-overlapping layers:

| Layer | Owns | Keeps Real | Fakes / Mocks |
| --- | --- | --- | --- |
| **Feature / Boundary Suite** *(Primary — bulk of suite)* | Public contracts (HTTP routes, CLI commands, service entry points), orchestration flows, permissions, error status codes, multi-step invariants | App routing, validation, domain services, orchestration pipeline | External I/O boundaries **only** (network/LLM/3P APIs, clock, env vars, ephemeral/in-memory DB) via a shared **boundary fake** that captures outbound payloads |
| **Domain Engine Suite** *(Targeted)* | High-complexity pure/local logic (parsers, document heuristics, pricing/scoring formulas, state machines, security classifiers) | Public domain entry points + real in-memory inputs | None (except malformed inputs) |
| **External Adapter Suite** *(Small)* | Provider/client config resolution, protocol fallback, retries, response parsing, error normalization | Public adapter methods | Fake transport client injected at the outer SDK/HTTP boundary |
| **Scale / Wiring Smoke Suite** *(1–3 tests max)* | End-to-end wiring or large-payload smoke path | Full stack wiring | Offline/stub external transport only — **never** duplicate feature-suite permutations here |

### Boundary Fakes Over Canned Demo Mocks
Do not rely on static "demo/mock key" short-circuits to test feature logic—they ignore request inputs and produce false confidence. Use a small, reusable boundary fake (e.g., `FakeOpenAIClient` in `conftest.py`) that:
- Records outbound requests/messages so tests can assert what was actually sent or omitted.
- Returns scripted structured responses or raises scripted external errors (e.g., 400 unsupported capability, 429 rate limit) deterministically.

## 3. Explicit Do-Not-Test Guardrails

Reject or delete tests that violate any of these rules:

1. **No DTO / Type-System Boilerplate:** Do not test model instantiation, default values, required-field validation errors, or `Literal`/enum acceptance in Pydantic/Zod/TypeScript/Go structs unless the model implements a **custom validator** with non-trivial business logic.
2. **No Multi-Layer Duplication:** Never assert the same rule in both a lower-level unit test and a boundary/API test. Pick the highest deterministic boundary that catches regressions cleanly.
3. **No White-Box / Private Coupling:** Never call `_private` methods, assert internal helper call counts, assert exact prompt/SQL strings via `call_args`, or assert `caplog`/logger prose and human-readable progress/error copy. Assert **structured outcomes**: HTTP status, response fields, domain flags, emitted event types, persisted state, or captured external payload invariants.
4. **No Over-Specified Payloads or Magic Numbers in Boundary Tests:** Use partial/subset matching for evolving objects so additive fields do not break older tests. Test exact heuristic math once in the Domain Engine suite; assert relational invariants (e.g., `after < before`) at the API boundary.
5. **Parametrize Equivalent Transport Variants:** Use `@pytest.mark.parametrize` (or table-driven tests) for equivalent input channels (e.g., form field vs. HTTP header) instead of copy-pasting test bodies.

## 4. Reusable `openspec/config.yaml` Template

Drop and adapt this into any repository's `openspec/config.yaml`:

```yaml
schema: spec-driven

context: |
  Testing philosophy:
  - Test Units of Behavior (OpenSpec Scenarios), not Units of Code (individual functions/DTOs).
  - Each backend/core OpenSpec Scenario maps to 1 deterministic test (or 1 parametrized case) in 1 owning layer.
  - Mock only external I/O boundaries (third-party APIs, LLM clients, env vars, clock) using reusable boundary fakes that capture outbound payloads. Keep internal modules real.

rules:
  tasks:
    - Never emit per-layer test tasks (e.g., schema + unit + api + e2e) for the same behavior.
    - Every test task MUST name the exact OpenSpec Scenario(s) it covers and its single owning test file.
    - Do not schedule tests for plain DTOs, type annotations, defaults, or pass-through wrappers.

operations:
  apply:
    guidance: |
      Testing guardrails:
      1. Map each ADDED/MODIFIED OpenSpec Scenario to 1 deterministic test (or parametrized case) in its single owning layer.
      2. Update or parametrize existing tests instead of appending duplicate variants.
      3. Do NOT write boilerplate DTO/type-system tests (Pydantic/Zod/enum/default checks without custom validator logic).
      4. Do NOT call private methods, assert log prose, assert exact human-readable UI/error copy, or assert internal helper call counts; assert structured fields, status codes, flags, and captured boundary payloads.
      5. Avoid full-object equality or hardcoded heuristic magic constants in API tests; prefer partial assertions and relational invariants so additive feature deltas do not break unrelated tests.
```
