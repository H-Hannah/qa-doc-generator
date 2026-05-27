# BDD 规则（Step 4）— 唯一入口

> **治理约定**：Gherkin `.feature` 的**工作流、断言规则、产出目录、质量 Gate** 以本目录为准。  
> Step 4 的流程或规则变更 → **只改 `RULES/bdd/`**；`SKILL.md` Step 4 保留索引与 Claim Center 专项补充。  
> Step 0 全流水线执行计划 → 仍在 [`../EXECUTION_PLAN_TEMPLATE.md`](../EXECUTION_PLAN_TEMPLATE.md)（**不属于**本目录）。

---

## 文件职责

| 文件 | 职责 | 保留？ |
|------|------|--------|
| **[README.md](./README.md)** | 本导航、产出路径、与 testing/figma 边界 | ✅ |
| **[BDD_CREATE.md](./BDD_CREATE.md)** | Step 4 **执行流程**（怎么做） | ✅ |
| **[rules.md](./rules.md)** | Step 4 **断言质量标准**（Then 固定文案 / 动态正则） | ✅ |

```
Step 4 = BDD_CREATE.md（流程） + rules.md（断言标准）
```

---

## 在总流水线中的位置

```text
Step 1   PRD 规范分析（含 §零-B 测试规范 Story）  →  01.*_PRD 规范分析.md   [RULES/prd/] ★ User Story 核心
Step 3   功能测试用例                              →  03.*_功能测试用例.md    [RULES/testing/]
Step 4   BDD .feature                              →  {需求目录}/BDD/*.feature  [本目录]
```

**边界**：

| 主题 | 改哪里 |
|------|--------|
| 功能用例怎么写、TC 表格列 | `RULES/testing/` |
| Story/AC 从哪来、Type C 如何规范化 | **`RULES/prd/`**（`01` §零-B） |
| Node ID / Frame、设计参考 LINK 来源 | `03` + `02` + `figma/FIGMA_PIPELINE.md` §六 |
| Gherkin 怎么写、断言正则、文件切片 | **`RULES/bdd/`** |
| 会话开始书面计划（Step 0） | `RULES/EXECUTION_PLAN_TEMPLATE.md` |

---

## 设计追溯链（为什么 BDD 必须按 User Story）

整条流水线是**同一条 ID 链**，不能在中途换成 FM/业务域等旁路命名：

```text
01 §零-B  User Story（CC-xx）+ AC
    ↓ 01_2 表 C
Figma 顶层 Frame（01_1）←→ Story
    ↓ Step 2 逐 Frame 解析
02 子元素 INVENTORY_ID（关键字）+ 叶子 Node ID
    ↓ Step 3
03 用例步骤：Story/AC → INVENTORY_ID → Node ID → Frame Node
    ↓ Step 4
BDD：文件名/场景 = Story + AC；步骤关键字 = 03 文案；
     可定位关键字后附 `# 设计参考 LINK`（叶子 Node）；场景末 `# PRD 来源`
```

| 层级 | 回答的问题 | 产物 |
|------|------------|------|
| Story | 用户要做什么、验收什么 | `01` §零-B |
| Frame | 这个 Story 在哪些画板态上验证 | `01_2` Story ↔ Frame |
| 关键字 | 页面上点/看的具体控件 | `02` `CLAIM_Fxx_*` |
| BDD case | 可执行的 Gherkin + 设计锚点 | `BDD/*.feature` |

**强制**：涉及具体 UI 关键字（按钮、文案、输入框等）的 Then/When 断言后须有 **`# 设计参考 LINK`**（来自 `03`→`02` 的**叶子 Node**）。**禁止**在 `.feature` 中写 `# UI 元素：`、`# 03 用例：`、`# 追溯：`。

---

## User Story 核心：`01` 规范分析（强制）

Step 4 **不以** raw `prd.md` 是否通过 §零 格式验证决定命名方式，而以 **`01.{模块}_PRD 规范分析.md`** 为 User Story 核心：

| 源 PRD 类型 | Story / AC 来源 | BDD 命名与 `# PRD 来源` |
|-------------|-----------------|-------------------------|
| **A/B** | 源 PRD Story + `01` 映射校验 | `{模块}_{Story名称}_日期.feature`；场景 `AC-xxx_-_…`；`# PRD 来源：E1-2 AC-003` |
| **C** | **`01` §零-B 测试规范 Story**（如 `CC-01`） | 同上；`# PRD 来源：CC-01 AC-002` |

**禁止**：BDD 中以 `FM`/`TC`/`§2.x` 注释追溯；仅以 `# PRD 来源：{Story} AC-xxx` 标识需求锚点。

---

## 产出目录约定（`.feature` 文件）

```text
{需求工作目录}/BDD/
├── {模块}_{01零-B_Story名称}_YYYY_MM_DD.feature
├── {模块}_{Story名称}_YYYY_MM_DD_01.feature    # 单 Story >15 场景时
└── ...
```

**命名**（强制）：

- 文件名 = `01` §零-B 表中的 **Story 名称**（与 BDD 文件名列一致）
- **禁止空格**，用 `_`；日期 `YYYY_MM_DD`
- 示例：`个人奖励中心_查看_Claim_Center_首页与资产_2026_05_26.feature`
- 参考（英文模块）：`project/trex-website/bdd/ClaimCenter/ClaimCenter_Home_2026_05_21.feature`

**场景**（强制）：

- 标题：`AC-{序号} - {场景简述}`（序号在**该 Story 内**从 001 起）
- Feature 块：`作为` / `我希望` / `以便于` 与 `01` §零-B 该 Story 行一致

**语言**：`# language: zh-CN`（见 `BDD_CREATE.md`）

---

## 缺陷修复优先级（治理，强制）

```text
发现 LINK/文案/摘要不一致
    ├─ 是否 §零-B / §3.7.1 / 02 占位 / Step 4 Gate 缺失？ → 是：先改 RULES + 重跑 Step 1~4
    └─ 否：单点笔误 → 可改当次 03/BDD，并反哺规则防复发
```

**禁止**：把「规则未要求 §3.7.1 / 未校验 get_design_context」导致的系统性偏差，用批量手改 `.feature` 掩盖。

## Step 4 执行顺序（摘要）

1. 通过 [`BDD_CREATE.md`](./BDD_CREATE.md) **Step 4 入口 Gate**（**须有 `03` + 附录 A 全 ✅**；§3.7.1、`02` 无占位；Background 无跨项目照抄）
2. 读 **`01` §零-B + §3.7.1** + `03`（含附录 A、模块 Background 前置）+ `02`（Node ID + 文案列）
3. 按 Story 拆分/命名 `.feature`（一 Story 一文件，&gt;15 AC 切片）
4. 按 [`BDD_CREATE.md`](./BDD_CREATE.md)：逐 AC 转 Scenario；**场景自包含**；**`03` §6.5 / §6.6 参数表 → 场景大纲**（展示格式档位 / MAX 等计算型数值）；禁止 BDD `min(...)` 公式句；每条引号文案做 **LINK ↔ get_design_context** Gate
5. 断言遵循 [`rules.md`](./rules.md)；`# PRD 来源` = `{Story ID} AC-xxx`
6. 8 轮质量验证 → 人工确认（含出口标准：无规则号草稿、无分步润色）

---

## 与 SKILL.md Step 4 的关系

| 内容 | 以谁为准 |
|------|----------|
| 流程、标签、Link、Background | `SKILL.md` Step 4 与 `BDD_CREATE.md`；冲突以 **本目录最新版** 为准 |
| 动态数值正则 | **`rules.md`** |
| Story/AC 命名与 PRD 来源 | **本 README** + **`RULES/prd/` §零-B** |

---

## 快速跳转

| 我要… | 打开 |
|--------|------|
| 写 .feature 全流程 | [BDD_CREATE.md](./BDD_CREATE.md) |
| Then 用正则还是固定文案 | [rules.md](./rules.md) |
| 写 `01` 测试规范 Story | [../prd/README.md](../prd/README.md) · [../prd/rules.md](../prd/rules.md) §3.7 |
| 写功能用例 | [../testing/README.md](../testing/README.md) |
| Step 0 执行计划 | [../EXECUTION_PLAN_TEMPLATE.md](../EXECUTION_PLAN_TEMPLATE.md) |
