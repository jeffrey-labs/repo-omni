# RepoOmni Language-Agnostic Investigation Heuristics

Use these heuristics during Phase 1 (Targeted Inspection) and Phase 2 (Synthesis) to cut through repository noise regardless of programming language.

---

## 1. Archetype Detection & Reading Priority

Classify the repo into one (or a hybrid) of these archetypes after Phase 0, then prioritize reading accordingly:

| Archetype | Strong Signals | What to Trace First |
| :--- | :--- | :--- |
| **CLI Tool** | `cmd/`, `cli/`, `bin/`, `clap`/`cobra`/`click`/`commander` | Argument parser → Command dispatch table → Top 1–2 subcommands |
| **Library / SDK** | `src/index.*`, `lib.rs`, `__init__.py`, public exports, `examples/` | Public API surface + 1–2 `examples/` or E2E tests → Core internal abstraction |
| **Web / API Service** | `routes/`, `handlers/`, `controllers/`, OpenAPI/Proto/GraphQL, `Dockerfile` | Composition root (`main`/`app`) → Middleware chain → 1 representative request from router to DB |
| **Data / Infra / Engine** | `engine/`, `storage/`, `scheduler/`, `wal/`, `consensus/`, benchmarks | Core data structures + storage/persistence boundary + main event/reconcile loop |
| **Monorepo / Workspace** | `packages/`, `apps/`, `crates/`, `pnpm-workspace.yaml`, `go.work`, `Cargo.toml` `[workspace]` | Workspace graph (which packages are shared core vs. leaf apps) → Trace 1 flagship app + 1 core package |

---

## 2. Build & Runtime Truth Hierarchy

When `README.md` disagrees with actual automation, trust sources in this order:
1. **CI Workflows** (`.github/workflows/*.yml`, `.gitlab-ci.yml`) — the most honest, continuously verified build & test recipe.
2. **Task Runners & Containers** (`Makefile`, `Justfile`, `Taskfile.yml`, `Dockerfile`, `compose.yml`).
3. **Language Manifests** (`package.json` scripts, `Cargo.toml`, `pyproject.toml`, `go.mod`, `CMakeLists.txt`, `BUILD.bazel`).
4. **`README.md` / `CONTRIBUTING.md`** — great for intent and mental model, but verify every command against (1)–(3).

Always check for **code generation** (`buf`, `protoc`, `sqlc`, `ent`, `prisma`, `openapi-generator`, `go generate`, `build.rs`): identify the *source schema* and mark generated files as "do not edit by hand" in Gotchas.

---

## 3. Finding the 20/80 Skeleton Fast

Never read a repo alphabetically. Locate the ~5–10 load-bearing files using these universal anchors:
1. **Composition Root**: Where dependencies, config, stores, and servers are wired (`main.*`, `app.*`, `server.*`, `bootstrap.*`).
2. **Schema / Contract / Types**: Central domain structs, traits/interfaces, protobuf/OpenAPI/SQL schemas.
3. **Top Churn Files** (from `recon.sh` Section 6.3): Files touched repeatedly in recent commits are almost always the active heart of the system.
4. **High Fan-In / High Fan-Out**: Files imported everywhere (foundational primitives) and files importing many modules (orchestrators).
5. **E2E / Integration Tests**: Read 1–2 integration test files to see real inputs, mocks (external boundaries), and expected outputs without wading through boilerplate.

Skip or skim as black boxes during L1+L2:
- Vendored dependencies, lockfiles, generated code (`*.pb.go`, `*.generated.*`, `dist/`).
- Exhaustive adapter/provider lists (inspect 1 representative adapter + the interface it implements).
- Repetitive unit tests (scan test names/descriptions for behavioral specs instead of reading every assertion).

---

## 4. Extracting "Why Not Simpler?" Trade-offs

To produce genuine architectural insight (not surface summaries), actively look for:
- **Comments with signal keywords**: `NOTE:`, `HACK:`, `WARNING:`, `IMPORTANT:`, `FIXME:`, `INVARIANT:`, `WHY:`.
- **Non-trivial concurrency / state machinery**: Custom queues, locks, channels, retries, leases, caches, WALs, state machines.
- **Magic numbers & limits**: Buffer sizes, batch thresholds, timeouts, retry counts.
- **Watershed commits** (from `recon.sh` Section 6.4): Refactors/rewrites often explain in their commit message why the simpler v1 approach broke.

For every trade-off included in Section 7, verify all three parts against code/history:
1. What the simpler/naive alternative would be.
2. What concrete failure or limitation triggers under the naive approach.
3. How this repo solves it (with `file:line` citation) and what complexity/cost it pays.

---

## 5. Grounding & Anti-Hallucination Checklist

Before delivering the report:
- [ ] Every file path and symbol cited was actually opened and verified in this session.
- [ ] Every Mermaid diagram uses valid syntax (quoted labels when containing parentheses/brackets, no HTML tags, <= 12 nodes).
- [ ] Exactly 2 Mermaid diagrams in L1+L2 (Architecture + Core Flow).
- [ ] Any inference not explicitly stated in code or docs (e.g., inferred Non-Goals) is clearly labeled as inferred.
- [ ] No files in the target repo were modified (read-only analysis).
