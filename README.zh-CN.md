# RepoOmni

> **一个语言无关的 Agent Skill，帮你既快又透彻地看懂任何陌生开源仓库——从架构与构建逻辑直达核心执行流程。**

[English](./README.md) | 简体中文

大多数 AI 在解读陌生代码仓库时，往往会落入两种极端：要么浅层复述 `README`，要么堆砌一堆逐文件流水账，看完五分钟就忘。

**RepoOmni** 将资深工程师上手陌生仓库的方法论固化为一套可复用、证据驱动的 Agent 工作流（兼容 Antigravity、Claude Code、Cursor、Codex 等主流 AI 编程助手），由零依赖侦察脚本与面向记忆的产出设计驱动：**2 张高价值核心图 + 5 个认知加速器**。

---

## 为什么选择 RepoOmni？

- **100% 语言无关**：不依赖特定语言 AST 解析器，基于所有开源项目共通的结构化信号（构建清单、CI 工作流、装配根、接口契约与 Git 历史），无缝适配 Go、Rust、Python、TypeScript/JS、Java、C/C++ 及多语言 Monorepo。
- **快且省 Token**：Phase 0 通过零依赖的 `recon.sh` 脚本在数秒内采集目录骨架、构建/CI 清单、候选入口、最大源文件与 Git 考古信息，把上下文预算全部留给真正的核心源码阅读。
- **严格证据驱动**：每一条构建步骤、架构判断与核心调用链都必须附带已验证的 `file:line` 源码位置；拒绝复读 `README`，拒绝幻觉符号。
- **专为人类记忆与立刻上手而设计**：
  - **严格 2 张精准 Mermaid 图**（系统架构与边界图 + 核心执行主流程图）——克制画图，拒绝冗余图表刷屏。
  - **5 个认知加速器**：
    1. *类比锚定 + 反目标边界* —— 30 秒建立全局心智模型。
    2. *20/80 骨架白名单 +「改 X 去哪」场景路由表* —— 标出最关键的 5–10 个核心文件，并直接给出常见修改意图的精确落点。
    3. *易混术语辨析 + 核心主角的一生* —— 消除概念串味，用一条连贯故事线讲透核心数据流转。
    4. *「为什么不用更笨的办法？」反事实权衡* —— 讲清复杂设计背后的工程因果，看一遍就记得住。
    5. *Git 考古与新人避坑* —— 串联创世初心与近期高频变更热点（Churn），提前排雷。
- **三层渐进深度（`L1 → L2 → L3`）**：
  - **L1**：3 分钟心智模型与最小可运行闭环。
  - **L2** *（默认完整交付）*：完整架构拆解、核心链路追踪、设计权衡与场景修改路由表。
  - **L3** *（按需交互深挖）*：针对指定模块启用*预测-验证导读（Predict-Then-Read）*与失败模式分析。

---

## 安装方式

### 方式一：通过 `skills` CLI 安装（推荐）

```bash
npx skills add jeffrey-labs/repo-omni
```

### 方式二：手动克隆安装

将本仓库克隆到你所用 Agent 的 skills 目录：

```bash
# Antigravity / Gemini
git clone https://github.com/jeffrey-labs/repo-omni.git ~/.gemini/config/skills/repo-omni

# Claude Code
git clone https://github.com/jeffrey-labs/repo-omni.git ~/.claude/skills/repo-omni

# Codex / 通用目录 (.agents)
git clone https://github.com/jeffrey-labs/repo-omni.git ~/.agents/skills/repo-omni
```

---

## 使用方式

在你的 AI 编程助手中打开任意陌生开源仓库，直接自然提问即可：

- *“带我看懂这个开源项目，讲清楚架构、构建逻辑和核心流程。”*
- *“帮我快速上手这个代码库，告诉我应该先看哪些文件、改功能去哪找。”*
- *“给我一份这个项目的 3 分钟速览。”* *（触发 L1 快速模式）*
- *“源码导读：剖析这个仓库的核心实现原理和设计权衡。”*
- *“梳理一下这个仓库的端到端主流程和常见坑。”*

拿到默认的 **L1 + L2** 报告后，你可以直接点选结尾推荐的任意主题，进入 **L3 交互式深挖**。

---

## 仓库结构

```text
repo-omni/
├── SKILL.md                        # 核心 Agent Skill 指令与分阶段工作流
├── scripts/
│   └── recon.sh                    # 零依赖 Phase-0 仓库指纹采集与 Git 考古脚本
├── references/
│   ├── report-template.md          # L1 / L2 结构化报告模板与 L3 交互导读规范
│   └── heuristics.md               # 语言无关的仓库原型、构建真相与 20/80 精读启发式
├── README.md                       # 英文文档
├── README.zh-CN.md                 # 简体中文文档
└── LICENSE
```

你也可以在本地单独运行侦察脚本，快速查看任意仓库的结构指纹与 Git 热点：

```bash
bash scripts/recon.sh /path/to/any-repo
```

---

## 开源协议

[MIT](./LICENSE)
