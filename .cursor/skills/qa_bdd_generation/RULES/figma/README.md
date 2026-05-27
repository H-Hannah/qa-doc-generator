# Figma 规则索引（唯一入口）

> **方案 A（当前）**：**2 个正文** + 本 README。

---

## 用哪个文件？

| 步骤 | 产出物 | **阅读** |
|------|--------|----------|
| **1** PRD 规范分析 | `01.*_PRD 规范分析.md` | [../prd/README.md](../prd/README.md) |
| **1.1** 顶层 Frame | `01_1.Figma_list.md` | [FIGMA_EXTRACT.md](./FIGMA_EXTRACT.md) **Part 1** |
| **1.2** Frame ↔ Story | `01_2.Figma_Frame_UserStory_关联映射.md` | [FIGMA_PIPELINE.md](./FIGMA_PIPELINE.md) **§二** |
| **2** UI 子元素 | `02.*_UI元素清单.md` | [FIGMA_PIPELINE.md](./FIGMA_PIPELINE.md) **§三–§五**（**§3.4 Sub Agent 编排**）+ [FIGMA_EXTRACT.md](./FIGMA_EXTRACT.md) **Part 2** |
| **3** 功能测试用例 | `03.*_功能测试用例.md` | **[../testing/README.md](../testing/README.md)**（流程与格式）；Figma 引用见 PIPELINE **§六** |
| **4** BDD | `{需求目录}/BDD/*.feature` | [../bdd/README.md](../bdd/README.md) |

### 决策树

```text
列顶层 Frame？           → EXTRACT Part 1
Frame 挂 User Story？    → PIPELINE §二
抽某 Frame 内按钮/文案？ → PIPELINE §3.4（Sub Agent 分批）+ §三（结构）+ EXTRACT Part 2（MCP）
**Hover 画板漏 Tooltip？** → EXTRACT **§0.6** + PIPELINE §3.3 步骤 0/5 + §3.5 Gate

`02` Gate 通过后删 `_figma_meta/`？ → PIPELINE §3.5（临时缓存清理）
表格列 / INVENTORY_ID？  → PIPELINE §四
写用例怎么引用 Node？    → PIPELINE §六
```

---

## 正文文件（仅这 2 个）

| 文件 | 内容来源（已合并） |
|------|-------------------|
| **[FIGMA_PIPELINE.md](./FIGMA_PIPELINE.md)** | Frame-First 流水线、01_2/02/03 规则、INVENTORY 模板 |
| **[FIGMA_EXTRACT.md](./FIGMA_EXTRACT.md)** | Step 1.1 顶层 Frame + Step 2 MCP/Sub Agent/深度/验证 |

`SKILL.md` Step 1.1–2 为摘要 + 人工确认；与 PIPELINE 冲突时 **以 PIPELINE 为准**。

---

## 领奖中心自检

```text
01 §零-B（Story）→ 01_1 → 01_2（Story↔Frame 表 C）→ 02（Frame 内 INVENTORY）
  → 03（Story/AC + INVENTORY + Node）→ BDD（AC 场景 + LINK/INVENTORY）
```

`02` 若按 FM 模块组织而非按 `01_1` Frame 编号 → **不符合**。`03` 若按 FM 分章而非 `01` §零-B Story → **不符合**。BDD 若按业务域/FM 命名、且无关键字 LINK → **不符合**。

**元素遗漏高发**：Hover 态 Frame 只扫主内容枝、未列根级并列浮层 → 见 EXTRACT §0.6（领奖中心 `32401:4409` 类问题）。

---

**版本**: 2026-05-26 · 方案 A
