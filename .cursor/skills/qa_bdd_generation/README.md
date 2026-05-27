# dipbit_test — PRD → Figma → 测试用例 → BDD 工作流

本仓库用于**需求分析、Figma 对齐、功能测试用例与 BDD** 的产出与样例。  
**执行细节以技能与规则目录为准**；本文是总览与导航，不替代正文规则。

---

## 核心原则（必读）

**全链路以 User Story + AC 为唯一需求锚点**（写在 `01` 规范分析中；Type C 见 **§零-B 测试规范 Story**）。

| 层级 | 回答的问题 | 典型产物 |
|------|------------|----------|
| **User Story** | 用户要做什么、验收什么 | `01` §零-B：`CC-01` + `AC-001`… |
| **Figma Frame** | 在哪些画板态上验证 | `01_2` **表 C**：Story → Frame |
| **UI 元素** | 点哪个控件、看哪段文案 | `02`：`INVENTORY_ID` + 叶子 Node |
| **功能用例** | 怎么测（步骤、数据、方法） | `03`：对 Story/AC 的**测试化** |
| **BDD** | 可执行 Gherkin + 设计锚点 | `BDD/*.feature` |

```text
raw PRD（可为 Type C 功能列表）
    ↓ Step 1（§零 格式审计 + §零-B 测试规范 Story）
01 §零-B  Story + AC
    ↓ Step 1.2 表 C
01_1 Frame 清单  →  01_2 Story ↔ Frame
    ↓ Step 2（逐 Frame，Frame-First）
02  INVENTORY + Node
    ↓ Step 3（规范来源 = Story+AC；PRD/FM 仅追溯）
03  功能测试用例
    ↓ Step 4（内容来自 03；命名来自 01 §零-B）
BDD  .feature
```

**禁止**：Step 3/4 以 `FM-xx` 或 `TC-xxx` 作为一级组织/主键；`FM`、`§2.x` 只作 **PRD 追溯** 列。

---

## 权威文档（改规则只改这里）

| 用途 | 路径 |
|------|------|
| **Agent 技能（流程 + 人工 Gate）** | [`test_bdd_generation/SKILL.md`](test_bdd_generation/SKILL.md) |
| **Step 0 执行计划模板** | [`test_bdd_generation/RULES/EXECUTION_PLAN_TEMPLATE.md`](test_bdd_generation/RULES/EXECUTION_PLAN_TEMPLATE.md) |
| **Step 1 PRD** | [`test_bdd_generation/RULES/prd/README.md`](test_bdd_generation/RULES/prd/README.md) |
| **Step 1.1–2 Figma** | [`test_bdd_generation/RULES/figma/README.md`](test_bdd_generation/RULES/figma/README.md) |
| **Step 3 功能用例** | [`test_bdd_generation/RULES/testing/README.md`](test_bdd_generation/RULES/testing/README.md) |
| **Step 4 BDD** | [`test_bdd_generation/RULES/bdd/README.md`](test_bdd_generation/RULES/bdd/README.md) |

**治理约定**：流程/格式变更 → 先改 `RULES/**`，`SKILL.md` 只保留索引与 Gate 话术。

---

## 步骤总览

| Step | 名称 | 产出 | 人工 Gate |
|------|------|------|-----------|
| **0** | 执行前计划 | 书面计划 + 任务追踪 | 开始前 |
| **1** | PRD 规范分析 | `01.{模块}_PRD 规范分析.md` | ✅ |
| **1.1** | Figma Frame 清单 | `01_1.Figma_list.md` | ✅ |
| **1.2** | Story ↔ Frame 映射 | `01_2.Figma_Frame_UserStory_关联映射.md`（**含表 C**） | ✅ |
| **2** | UI 元素清单 | `02.{模块}_UI元素清单.md` | ✅ |
| **3** | 功能测试用例 | `03.{模块}_功能测试用例.md` | ✅ |
| **4** | BDD | `BDD/{模块}_{Story名}_YYYY_MM_DD.feature` | ✅ |

每步完成后须通过 **环节交接检查清单**（见 `SKILL.md`），再进入下一步。

### Step 1：PRD 与 User Story

- **§零**：审计**源 PRD** 是否为标准 User Story（Type A/B/C）。
- **Type A/B**：源 PRD 自带 Story/AC → `01` 校验与映射。
- **Type C**（传统功能列表）：§零 可记「未通过」；用户确认继续后，必须在 `01` 写入 **§零-B 测试规范 Story 清单**（如 `CC-01`…`CC-09` + `AC-xxx` + 计划 BDD 文件名）。**Step 3/4 只认 §零-B**。

### Step 1.2：Figma 与 Story 绑在一起

`01_2` 须含三张表（见 `FIGMA_PIPELINE.md` §二）：

| 表 | 用途 |
|----|------|
| **表 A** | Frame → Story（+ 可选 FM 追溯） |
| **表 B** | FM → Frame（源 PRD 反查，**非** Step 3/4 主锚） |
| **表 C** | **Story（§零-B）→ 测试时要打开的 Frame** ← Step 3/4 主用 |

### Step 2：Frame-First 抽元素

- 对 `01_1` 中**每个业务 Frame** 各建一节；`INVENTORY_ID` 形如 `{模块}_F{序号}_*`。
- Hover/Tooltip：按 `FIGMA_EXTRACT.md` **§0.6** 扫描 Frame **根下并列浮层**，禁止只读 metadata 前 100 行。
- 元素须能追溯到 **§零-B Story/AC**，禁止 YY。

### Step 3：功能测试用例 = 对 Story 的测试化

- 分章：`## {Story ID}` + `### AC-xxx`（**禁止** `## FM-0x`）。
- 每条用例：**规范来源** = `CC-xx AC-xxx`；**PRD 追溯** = `§2.x` / `FM` / 规则号；**执行编号** = 可选 `TC-xxx`。
- 1 Story → 1..n 条用例；步骤表引用 `02` 的 `INVENTORY_ID` + 叶子 Node + **Frame Node**。

### Step 4：BDD 来自 03

- **场景与步骤**：严格对齐 `03`，不增删场景。
- **命名与来源**：与 `01` §零-B 一致（一 Story 一 `.feature`；场景名 `AC-xxx_-_…`）。
- **注释**：`@ui @function` 同一行；可断言处 `# 设计参考 LINK`；场景末 `# PRD 来源：CC-xx AC-xxx`。**禁止** `# UI 元素` / `# 03 用例` / `# 追溯`（留在 `03`）。

---

## 需求工作目录结构（标准）

```text
{需求工作目录}/                    # 例：trex/领奖中心/
├── prd.md                         # 源 PRD（可选，也可仅钉钉/外链）
├── 01.{模块}_PRD 规范分析.md       # Step 1（含 §零-B）
├── 01_1.Figma_list.md
├── 01_2.Figma_Frame_UserStory_关联映射.md
├── 02.{模块}_UI元素清单.md
├── 03.{模块}_功能测试用例.md       # Step 3（Story/AC 分章）
└── BDD/
    ├── {模块}_{Story名称}_2026_05_26.feature
    └── …                            # 单 Story 场景 >15 可切片 _01.feature
```

**不再使用**：独立 `UserStory_PRD/` 目录作为 Step 3/4 输入（Story 统一在 `01` §零-B）。  
**不再产出**：`03.UI_ELEMENT_INVENTORY.md`（元素清单仅 `02` 一份）。

---

## 意图识别（单步 / 全流程）

| 用户说法 | 执行 |
|----------|------|
| 完整流程 / 从 PRD 到 BDD | Step 0 → 1 → 1.1 → 1.2 → 2 → 3 → 4 |
| 只分析 PRD | Step 1 |
| 只提 Frame / Figma 清单 | Step 1.1 |
| 关联 Frame 和 Story | Step 1.2（需 `01` §零-B + `01_1`） |
| 提取 UI 元素 | Step 2（需 `01_2` 表 C） |
| 功能测试用例 | Step 3（需 `01` §零-B + `01_2` + `02`） |
| 转 BDD / 生成 feature | Step 4（需 `01` §零-B + `03`） |

触发技能：在 Cursor 中引用 **`test_bdd_generation/SKILL.md`**（或项目已配置的 `bdd-test-generator` 技能）。

---

## 本仓库样例

| 目录 | 说明 | PRD 类型 |
|------|------|----------|
| [`trex/领奖中心/`](trex/领奖中心/) | Claim Center 全链路样例（01～03 + 9 个 BDD） | Type C → `01` **§零-B** `CC-01~09` |
| [`edgen/`](edgen/) | Edgen Tracker；`01` 为 Type A/B 风格 Story PRD 样例 | User Story |
| [`trex/远征/`](trex/远征/) | 远征 PRD 原文（可跑完整流水线） | — |

领奖中心自检链：`01 §零-B` → `01_2` 表 C → `02`（按 `01_1` Frame 编号）→ `03`（`CC`/`AC`）→ `BDD`。

---

## 相关子项目

| 目录 | 用途 |
|------|------|
| [`test_bdd_generation/`](test_bdd_generation/) | BDD 生成技能 + `RULES/` 规则库 |
| [`test_playwright_skill/`](test_playwright_skill/) | Playwright 执行 BDD/自动化（与上游产出解耦） |

---

## PRD 类型速查

| 类型 | 源 PRD | `01` 中 Story 从哪来 | Step 3 分章依据 |
|------|--------|----------------------|-----------------|
| **A/B** | 已有 User Story + AC | 源 PRD + `01` 映射 | Story ID + AC |
| **C** | 功能模块 + §2.x | **`01` §零-B**（测试规范 Story） | **`CC-xx` + `AC-xxx`** |

---

## 关键 Gate 检查（摘要）

**Step 1 后**：§零-B 已产出（Type C 强制）；待确认项已列出。  
**Step 1.2 后**：`01_2` 行数 = `01_1` 业务 Frame 数；**表 C** 覆盖全部 Story。  
**Step 2 后**：每元素有叶子 Node；Tooltip 未漏；无跨 Frame 借 Node。  
**Step 3 后**：35/35 AC 有对应用例（按项目）；规则清单映射到 Story/AC。  
**Step 4 后**：场景数 = `03` 条数；步骤为可执行 Gherkin（双引号文案、无 `WR-xx` 草稿）；`# PRD 来源` 为 `CC-xx AC-xxx`；LINK 非 Frame 根（见 `RULES/bdd/BDD_CREATE.md` 出口标准）。

---

## 问题修复（BDD / 用例不准时）

按 `SKILL.md`「问题修复流程」：提供 **PRD 原文 → `01` → `03` → 有问题的 BDD → 修复建议**；先改 `03` 再同步 BDD，保持 Story/AC 追溯不断链。

---

## 版本与维护

| 文档 | 版本参考 |
|------|----------|
| 本 README | 2026-05-26 — Story 为核心、§零-B、表 C、03/BDD 对齐 |
| `SKILL.md` | 与 `RULES/` 同步更新 |
| 领奖中心 `03` | v2.0（Story/AC 分章） |

规则冲突时：**以 `test_bdd_generation/RULES/` 为准**。
