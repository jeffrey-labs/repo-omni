---
name: repo-omni
description: >-
  RepoOmni: A language-agnostic Agent Skill to understand any unfamiliar
  open-source repository fast and thoroughly — from architecture & build logic
  to core execution flows, design trade-offs, and actionable change-routing
  maps. Activate whenever the user opens an unfamiliar repo/codebase and wants
  a comprehensive onboarding, architectural breakdown, build/runtime walkthrough,
  or end-to-end flow trace (e.g., "explain this repo", "onboard me to this
  codebase", "how does this project work", "deep dive this repository",
  "带我看懂这个项目", "剖析这个开源仓库", "源码导读", "梳理项目架构和核心流程").
  Do NOT activate for isolated bug fixes, single-function questions, or routine
  code edits when project-level understanding is not requested.
---

# RepoOmni — Language-Agnostic Repository Deep Dive

Understand any unfamiliar open-source repository **fast and thoroughly**, without relying on language-specific parsers or brute-force reading.

RepoOmni combines **deterministic Phase-0 reconnaissance** with a cognitive-science-backed delivery formula (**2 High-Value Diagrams + 5 Memory Accelerators**) across three progressive depths (**L1 → L2 → L3**).

---

## Operating Modes

- **Default (`L1 + L2`)**: Deliver the complete structured deep dive in one cohesive response (3-minute mental model + build/runtime + architecture + core flows + trade-offs + change-routing table), then offer 2–3 tailored `L3` drill-down threads.
- **Quick (`L1` only)**: Use when the user explicitly asks for a brief/high-level overview ("quick summary", "3分钟速览").
- **Deep Dive (`L3` interactive)**: Activate when the user picks a module, flow, or follow-up topic to investigate deeply. Switch to interactive **Predict-Then-Read** walkthroughs, failure-mode analysis, and optional 15-minute hands-on exercises.

---

## Phased Workflow

### Phase 0: Fast Language-Agnostic Reconnaissance
Goal: Capture objective repository facts in seconds and save token budget for reading real core code.

1. Run the bundled zero-dependency reconnaissance script against the target repository:
   ```bash
   bash <skill-dir>/scripts/recon.sh <target-repo-path>
   ```
   *(Replace `<skill-dir>` with the directory containing this `SKILL.md`.)*
2. **Graceful Fallback**: If running the script is blocked or unavailable, run these lightweight equivalents directly:
   - Directory skeleton (depth 2, excluding `.git`, `node_modules`, `vendor`, `dist`, `build`, `target`, `.venv`).
   - Locate manifests (`Makefile`, `Dockerfile`, `package.json`, `Cargo.toml`, `go.mod`, `pyproject.toml`, `CMakeLists.txt`, `.github/workflows/*`).
   - Git archaeology (if `.git` exists):
     - Genesis commits: `git log --reverse --oneline -n 5`
     - Recent pulse: `git log --oneline -n 10`
     - Churn hotspots: `git log -n 200 --name-only --pretty=format: | grep -v '^$' | sort | uniq -c | sort -rn | head -n 12`

---

### Phase 1: Targeted Reading (20/80 Principle)
Consult `references/heuristics.md` for archetype-specific reading strategies. Follow this strict reading order:

1. **Verify Build & Runtime Truth**:
   - Inspect CI workflows (`.github/workflows/*`), task runners (`Makefile`/`Justfile`), `Dockerfile`, and primary language manifests **before** trusting `README.md`.
   - Identify any code-generation step and its source of truth.
2. **Locate the Composition Root & Entrypoints**:
   - Open the main entrypoint (`main.*`, `app.*`, `cli.*`, `index.*`, `lib.rs`, etc.) to see how config, storage, and core components are wired together.
3. **Trace One Complete Vertical Slice**:
   - Identify the **Protagonist Entity** (the central data structure) and trace the **#1 Happy Path** end-to-end from ingress → core processing → side effects/output → error handling.
   - Read 1–2 E2E or integration tests to confirm real inputs, mocks (external boundaries), and expected behavior.
4. **Extract Design Rationale ("Why Not Simpler?")**:
   - Look for non-trivial abstractions, concurrency primitives, magic numbers, `NOTE:`/`HACK:`/`WARNING:`/`INVARIANT:` comments, and watershed refactor commits.
5. **Scale Discipline (Large Repos / Monorepos)**:
   - Do not try to read every package. Map the workspace dependency graph first, identify the shared core vs. leaf apps, and trace **one flagship vertical slice** deeply rather than summarizing 30 directories superficially.

---

### Phase 2: Grounded Synthesis & Delivery
Follow the exact structure in `references/report-template.md`. Every default (`L1 + L2`) report must include **2 Diagrams + 5 Cognitive Accelerators**:

- **2 Precise Mermaid Diagrams (No More, No Less)**:
  1. **System Architecture & Boundaries** (`flowchart LR`, 6–12 nodes max, showing dependency direction and external I/O).
  2. **Core Execution Flow** (`sequenceDiagram` or `flowchart`, 4–7 participants max, tracing the #1 happy path).
- **5 Memory & Actionability Accelerators**:
  1. **Analogy + Non-Goals**: Anchor to a familiar system and state what this repo deliberately refuses to do.
  2. **20/80 Skeleton + Change-Routing Table**: List the 5–10 load-bearing files to read first, plus a practical `"If I want to change X → Start here / Core logic / Tests"` table.
  3. **Confusing-Term Contrast + Protagonist Biography**: Disambiguate lookalike domain terms and narrate the core entity's lifecycle.
  4. **Counterfactual Trade-offs ("Why Not Simpler?")**: For 2–3 key designs, explain `naive approach → where it breaks → repo's solution & cost`.
  5. **Git Archaeology & Gotchas**: Connect genesis intent with current churn hotspots and call out non-obvious traps (generated files, hidden global state, counterintuitive names).

End with **2–3 concrete L3 deep-dive options** tailored to what you discovered in the repo.

---

## Hard Rules & Anti-Patterns

- **Read-Only by Default**: Never modify, format, or commit anything in the target repository during analysis.
- **Evidence Over Assumptions**: Every architectural claim, config chain, and execution step must cite verified file paths and line ranges (e.g., `src/engine.go:L42-L88`). Never cite files or symbols you did not actually read. If something is inferred rather than explicit, label it clearly as inferred.
- **No README Parroting**: `README.md` explains intent; source code and CI workflows define reality. Highlight discrepancies if the README is outdated.
- **No Directory-Tree Dumping**: Never write a mechanical file-by-file listing of the repo. Use the **20/80 Skeleton** and **Change-Routing Table** instead.
- **Valid Mermaid Syntax**: Always quote node labels containing parentheses, brackets, or special characters (e.g., `A["Parser (AST)"]`). Avoid HTML tags inside Mermaid labels.
- **Match User Language**: Write the analysis in the same language the user used (e.g., Chinese if the user asked in Chinese, English if in English), while keeping exact code identifiers and file paths verbatim.
