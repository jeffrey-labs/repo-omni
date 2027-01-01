# RepoOmni

> **A language-agnostic Agent Skill to understand any unfamiliar open-source repo fast and thoroughly — from architecture & build logic to core flows.**

English | [简体中文](./README.zh-CN.md)

Most AI summaries of an unfamiliar repository fail in one of two ways: they either parrot the `README` superficially, or dump a wall of file-by-file descriptions you forget five minutes later.

**RepoOmni** encodes a repeatable, evidence-grounded onboarding workflow for coding agents (Antigravity, Claude Code, Cursor, Codex, etc.) powered by a zero-dependency reconnaissance script and a cognitive-memory-first output design: **2 High-Value Diagrams + 5 Memory Accelerators**.

---

## Why RepoOmni?

- **100% Language-Agnostic**: Works on Go, Rust, Python, TypeScript/JS, Java, C/C++, and polyglot monorepos using universal structural signals (manifests, CI workflows, composition roots, contracts, and git history).
- **Fast & Token-Efficient**: Phase 0 runs a zero-dependency `recon.sh` script to capture directory topology, build/CI manifests, candidate entrypoints, largest files, and git archaeology in seconds — saving context budget for reading real core source code.
- **Evidence-Grounded**: Every build step, architectural claim, and execution flow must cite verified `file:line` references. No README parroting, no hallucinated symbols.
- **Built for Human Memory & Action**:
  - **2 Precise Diagrams** (Architecture & Boundaries + Core Execution Flow) — never bloated diagram spam.
  - **5 Cognitive Accelerators**:
    1. *Analogy & Non-Goals* — 30-second mental anchor.
    2. *20/80 Skeleton + "If I Want to Change X" Routing Table* — know the 5–10 files that matter and exactly where to edit.
    3. *Confusing-Term Contrast + Protagonist Entity Biography* — eliminate concept overlap and follow one clear narrative.
    4. *"Why Not Simpler?" Counterfactual Trade-offs* — understand *why* complexity exists so it actually sticks.
    5. *Git Archaeology* — genesis blueprint + recent churn hotspots + newcomer gotchas.
- **Progressive Depth (`L1 → L2 → L3`)**:
  - **L1**: 3-minute mental model & quick start.
  - **L2** *(default)*: Full architecture, core flow trace, design trade-offs, and change-routing map.
  - **L3** *(on-demand)*: Interactive deep dive into any specific module using *Predict-Then-Read* and failure-mode analysis.

---

## Installation

### Option 1: Via `skills` CLI (Recommended)

```bash
npx skills add jeffrey-labs/repo-omni
```

### Option 2: Manual Installation

Clone this repository into your agent's skills directory:

```bash
# Antigravity / Gemini
git clone https://github.com/jeffrey-labs/repo-omni.git ~/.gemini/config/skills/repo-omni

# Claude Code
git clone https://github.com/jeffrey-labs/repo-omni.git ~/.claude/skills/repo-omni

# Codex / Universal (.agents)
git clone https://github.com/jeffrey-labs/repo-omni.git ~/.agents/skills/repo-omni
```

---

## Usage

Open any unfamiliar open-source repository in your AI coding agent and ask naturally:

- *"Explain this repo from architecture & build logic to core flows."*
- *"Onboard me to this codebase."*
- *"Give me a 3-minute overview of this project."* *(triggers L1 quick mode)*
- *"Walk me through the architecture, build pipeline, and core execution paths of this repo."*
- *"Deep dive into this repository and show me where to start making changes."*

After receiving the default **L1 + L2** report, pick any suggested thread to enter **L3 Interactive Deep Dive**.

---

## Repository Structure

```text
repo-omni/
├── SKILL.md                        # Core Agent Skill instructions & phased workflow
├── scripts/
│   └── recon.sh                    # Zero-dependency Phase-0 repo fingerprinting & git archaeology
├── references/
│   ├── report-template.md          # L1 / L2 structured report blueprint & L3 interactive guide
│   └── heuristics.md               # Language-agnostic archetype, build-truth & 20/80 reading heuristics
├── README.md
├── README.zh-CN.md
└── LICENSE
```

You can also run the reconnaissance script standalone on any local repository:

```bash
bash scripts/recon.sh /path/to/any-repo
```

---

## License

[MIT](./LICENSE)
