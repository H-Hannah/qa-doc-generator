# BDD 规则（Step 3）— 唯一入口

> **治理约定**：Gherkin `.feature` 的**工作流、断言规则、产出目录、质量 Gate** 以本目录为准。  
> Step 3 的流程或规则变更 → **只改 `RULES/bdd/`**；`SKILL.md` Step 3 保留索引与项目专项补充。  
> Step 0 全流水线执行计划 → 仍在 [`../EXECUTION_PLAN_TEMPLATE.md`](../EXECUTION_PLAN_TEMPLATE.md)（**不属于**本目录）。

---

## 文件职责

| 文件 | 职责 | 保留？ |
|------|------|--------|
| **[README.md](./README.md)** | 本导航、产出路径、与 testing/figma 边界 | ✅ |
| **[BDD_CREATE.md](./BDD_CREATE.md)** | Step 3 **执行流程**（怎么做） | ✅ |
| **[rules.md](./rules.md)** | Step 3 **断言质量标准**（Then 固定文案 / 动态正则） | ✅ |

```
Step 3 = BDD_CREATE.md（流程） + rules.md（断言标准）
```

---

## 在总流水线中的位置

```text
Step 1   需求分析                                  →  01.*_需求质量检测报告.md   [RULES/prd/]
Step 2   Figma 元素提取 + data-testid             →  02.*_UI元素清单.md         [RULES/figma/]
Step 3   BDD .feature                              →  {需求目录}/BDD/*.feature  [本目录]
```

**边界**：

| 主题 | 改哪里 |
|------|--------|
| 功能用例怎么写、TC 表格列 | `RULES/testing/` |
| Story/AC 从哪来、Type C 如何规范化 | **`RULES/prd/`**（`01` §零-B） |
| Node ID / Frame、元素定位来源 | `02` + `figma/FIGMA_PIPELINE.md` |
| Gherkin 怎么写、断言正则、文件切片 | **`RULES/bdd/`** |
| 会话开始书面计划（执行前计划） | `RULES/EXECUTION_PLAN_TEMPLATE.md` |

---

## 设计追溯链（为什么 BDD 必须按 User Story）

整条流水线是**同一条 ID 链**，不能在中途换成 FM/业务域等旁路命名：

```text
Step 1 需求质量检测报告（Story/AC 可测结论）
    ↓
Step 2 UI 元素清单（关键字 + 叶子 Node ID + data-testid）
    ↓
Step 3 BDD：文件名/场景按 Story/AC；
         场景末 `# 元素定位:`（node_id + data-testid）+ `# PRD 来源`
```

| 层级 | 回答的问题 | 产物 |
|------|------------|------|
| Story | 用户要做什么、验收什么 | Step 1 需求质量检测报告 |
| Frame | 这个 Story 在哪些画板态上验证 | Step 2 元素提取结果 |
| 关键字 | 页面上点/看的具体控件 | `02` 元素清单（含 data-testid） |
| BDD case | 可执行的 Gherkin + 设计锚点 | `BDD/*.feature` |

**强制**：每个场景末须有 **`# 元素定位:`**（关键元素的 `node_id` + `data-testid`）。**禁止**在 `.feature` 中写 `# UI 元素：`、`# 03 用例：`、`# 追溯：`。

---

## 需求锚点（强制）

Step 3 以 **`01.{模块}_需求质量检测报告.md`** 的 Story/AC 结论为需求锚点：

| 来源类型 | Story / AC 来源 | BDD 命名与 `# PRD 来源` |
|-------------|-----------------|-------------------------|
| A/B/C | Step 1 报告中的需求锚点 | `{模块}_{Story名称}_日期.feature`；场景 `AC-xxx_-_…`；`# PRD 来源: {Story} AC-xxx` |

**禁止**：BDD 中以 `FM`/`TC`/`§2.x` 注释追溯；仅以 `# PRD 来源: {Story} AC-xxx` 标识需求锚点。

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
    ├─ 是否 §零-B / §3.7.1 / 02 占位 / Step 3 Gate 缺失？ → 是：先改 RULES + 重跑 Step 1~3
    └─ 否：单点笔误 → 可改当次 03/BDD，并反哺规则防复发
```

**禁止**：把「规则未要求 §3.7.1 / 未校验 get_design_context」导致的系统性偏差，用批量手改 `.feature` 掩盖。

## Step 3 执行顺序（摘要）

1. 通过 [`BDD_CREATE.md`](./BDD_CREATE.md) Step 3 Gate（须有 Step 1 报告 + Step 2 元素清单）
2. 读取 Step 1 需求锚点 + Step 2 元素清单（node_id + data-testid）
3. 按 Story 拆分/命名 `.feature`（一 Story 一文件，&gt;15 AC 切片）
4. 按 [`BDD_CREATE.md`](./BDD_CREATE.md)：逐 AC 转 Scenario；场景自包含；含参数表时使用场景大纲
5. 断言遵循 [`rules.md`](./rules.md)；场景末含 `# 元素定位:` + `# PRD 来源`
6. **场景完整性门禁**（PM + 老用户四类 + P0/P1 模式，见 [`BDD_CREATE.md` §场景完整性门禁](./BDD_CREATE.md#场景完整性门禁pm--老用户视角step-3-强制自检)）
7. 质量验证 → 人工确认

---

## 与 SKILL.md Step 3 的关系

| 内容 | 以谁为准 |
|------|----------|
| 流程、标签、定位注释、Background | `SKILL.md` Step 3 与 `BDD_CREATE.md`；冲突以 **本目录最新版** 为准 |
| 动态数值正则 | **`rules.md`** |
| Story/AC 命名与 PRD 来源 | **本 README** + **`RULES/prd/` §零-B** |

---

## 快速跳转

| 我要… | 打开 |
|--------|------|
| 写 .feature 全流程 | [BDD_CREATE.md](./BDD_CREATE.md) |
| P0/P1 缺口自检（四类门禁） | [BDD_CREATE.md §场景完整性门禁](./BDD_CREATE.md#场景完整性门禁pm--老用户视角step-3-强制自检) |
| Then 用正则还是固定文案 | [rules.md](./rules.md) |
| 写 `01` 测试规范 Story | [../prd/README.md](../prd/README.md) · [../prd/rules.md](../prd/rules.md) §3.7 |
| 写功能用例 | [../testing/README.md](../testing/README.md) |
| Step 0 执行计划 | [../EXECUTION_PLAN_TEMPLATE.md](../EXECUTION_PLAN_TEMPLATE.md) |
