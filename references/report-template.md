# RepoOmni Output Templates (L1 / L2 / L3)

Use this template to keep RepoOmni outputs razor-sharp, evidence-grounded, and effortless to remember.
Adapt language (Chinese / English) to match the user's request. Keep **exactly 2 high-value Mermaid diagrams** in the default L1+L2 delivery—do not pad with redundant diagrams.

---

## Default Delivery: L1 + L2 Structured Deep Dive

```markdown
# <Repo Name> — RepoOmni Deep Dive

## L1 · 3-Minute Mental Model (Fast)

### 1. One-Liner, Analogy & Non-Goals
- **What it is**: <One crisp sentence explaining the real-world problem it solves and its core abstraction.>
- **Mental Anchor**: <"Think of it as [familiar system X], except [key difference Y].">
- **Non-Goals (What it deliberately does NOT do)**:
  - <Boundary 1 — cite docs/code if explicit, or state clearly as inferred>
  - <Boundary 2>

### 2. Build, Runtime & Minimal Quick Start
- **Tech Stack & Runtime**: <Languages, runtimes, key third-party engines (skip trivial utility deps)>
- **Build / Codegen Pipeline**: <How source becomes runnable artifact; call out any code generation step and its source of truth>
- **Config Precedence**: `<defaults> → <config file> → <env vars> → <CLI flags>` (cite `path/to/config:L10-L45`)
- **Minimal Loop**:
  ```bash
  # Install / Build
  ...
  # Run
  ...
  # Test
  ...
  ```

### 3. System Architecture & Boundaries (Diagram 1 of 2)
```mermaid
flowchart LR
  %% Keep to 6–12 nodes max. Show entrypoints, core modules, dependency direction, and external I/O boundaries.
```
- **Composition Root**: `path/to/main_or_bootstrap:L1-L50` — where components are wired together.
- **External I/O Boundaries**: <Network, DB, filesystem, subprocesses — separated from pure core logic.>

### 4. The 20/80 Skeleton (Read These 5–10 Files First)
> Master these files to understand ~80% of the repo; treat everything else as black-box detail until needed.

| Priority | File | Role in the System |
| :--- | :--- | :--- |
| 1 | `path/to/entry` | Entrypoint & wiring |
| 2 | `path/to/core_model` | Core data types / state |
| 3 | `path/to/engine` | Main execution loop / planner |
| ... | ... | ... |

---

## L2 · Core Mechanics, Flows & Actionable Maps (Thorough)

### 5. Ubiquitous Lexicon & Confusing-Term Contrast
> Disambiguating terms that look similar but mean very different things in this codebase.

| Term A vs. Term B | Core Difference | Where Defined |
| :--- | :--- | :--- |
| `Foo` vs. `Bar` | <Crisp 1-line distinction> | `path/a:L12`, `path/b:L34` |
| ... | ... | ... |

### 6. Protagonist Entity & Core Execution Flow (Diagram 2 of 2)
- **Protagonist Entity**: `<CoreType>` (`path/to/type:L10-L40`)
- **Lifecycle Biography**: <Birth → Validation/Transform → Core Execution → Persistence/Output → Cleanup>

```mermaid
sequenceDiagram
  %% Trace the #1 happy-path flow end-to-end. Keep participants to 4–7 max.
```

**Step-by-step trace (grounded in source):**
1. **Ingress / Trigger** — `path/to/entry:L20-L45`: <What enters and how it is parsed/validated>
2. **Core Processing** — `path/to/core:L80-L140`: <Key transformation, scheduling, or state transition>
3. **Side Effects / Output** — `path/to/store_or_out:L15-L60`: <Persistence, response, or emission>
4. **Error & Recovery Path** — `path/to/err:L10-L35`: <What happens on failure / retry / rollback>

### 7. Why Not Simpler? (Key Design Trade-offs)
> Understanding *why* complexity exists makes it unforgettable.

1. **<Design Choice 1, e.g., Custom Scheduler / Dual-Buffer / Event Sourcing>** (`path/to/file:L50-L120`)
   - *Naive approach*: <What a simpler implementation would do>
   - *Where naive breaks*: <Concrete failure mode or scale bottleneck>
   - *Repo's solution & cost*: <What the repo does instead, and the trade-off it accepts>
2. **<Design Choice 2>** (`path/to/file:L10-L80`)
   - ...

### 8. "If I Want to Change X, Go to Y" (Change-Routing Table)

| If you want to... | Start Here | Core Logic | Tests to Run / Update |
| :--- | :--- | :--- | :--- |
| Add a new CLI command / API endpoint | `path/a` | `path/b` | `path/test_a` |
| Change configuration / defaults | `path/c` | `path/d` | `path/test_c` |
| Add a new plugin / backend / adapter | `path/e` | `path/f` | `path/test_e` |
| Debug timeouts / performance / state bugs | `path/g` | `path/h` | `path/test_g` |

### 9. Git Archaeology & Newcomer Gotchas
- **Genesis Blueprint**: <What the earliest commits reveal about the original pure idea>
- **Active Hotspots (Churn)**: <Top 3–5 actively changing files and what that signals>
- **Gotchas / Non-Obvious Traps**:
  - <Trap 1 — e.g., generated files not to edit by hand, counterintuitive naming, hidden global state>
  - <Trap 2>

---

### Want to Go Deeper? (L3 Interactive Options)
Pick any thread to launch an interactive **L3 Deep Dive** (with Predict-Then-Read walkthrough & failure-mode analysis):
1. `<Suggested deep-dive topic 1, e.g., Concurrency & locking strategy in module X>`
2. `<Suggested deep-dive topic 2, e.g., Error handling, retries, and crash recovery>`
3. `<Suggested deep-dive topic 3, e.g., Extension/plugin lifecycle + a 15-minute starter exercise>`
```

---

## On-Demand Mode: L3 Interactive Deep Dive

Activate L3 only when the user asks to drill into a specific module, flow, bug surface, or contribution area.

Structure each L3 turn around:
1. **Predict-Then-Read Hook**: Before revealing the implementation of a non-obvious mechanism, frame the engineering constraint and invite (or contrast against) the intuitive guess:
   - *"Given constraint X, the intuitive implementation would be A — what actually happens in `file:L10-L60` is B, because..."*
2. **Failure Modes & Invariants**: What breaks under network jitter, partial writes, concurrency races, or `SIGKILL`? Which invariants (`mutex`, `atomic`, `transaction`, `idempotency key`) guard them?
3. **Optional 15-Minute Hands-On Exercise (Read-Only Suggestion)**: Suggest one concrete, tiny modification (e.g., adding a flag, a custom adapter, or a targeted test) with exact files to touch so the user cements understanding by doing.
