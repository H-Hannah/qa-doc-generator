# 功能测试用例规则（Step 3）— 唯一入口

> **治理约定**：功能测试用例的**工作流、产出目录、用例格式、质量标准、Gate** 以本目录为准。  
> 若 Step 3 的流程或规则需调整，**只改这里**（及本目录下文件），再在 `SKILL.md` 中保留简短索引即可。  
> Figma 侧（`01_1` / `01_2` / `02`、Node/Frame 引用）见 [`../figma/README.md`](../figma/README.md)。

---

## 文件职责

| 文件 | 职责 |
|------|------|
| **[README.md](./README.md)**（本文件） | 导航、目录约定、与上下游步骤边界 |
| **[TESTING.md](./TESTING.md)** | Step 3 **执行流程**（业务流程 → 场景清单 → 详细用例 → 覆盖率） |
| **[rules.md](./rules.md)** | Step 3 **质量标准**（模板、字段、设计方法、**§6.5 数值展示档位参数化**、状态机/规则覆盖、检查表） |

```
Step 3 生成 = TESTING.md（怎么做） + rules.md（合不合格）
```

---

## 在总流水线中的位置

```text
Step 1   PRD 规范分析          → 01.*_PRD 规范分析.md     [RULES/prd/README.md](../prd/README.md)
Step 1.1 Figma 顶层 Frame       → 01_1.Figma_list.md       [RULES/figma/]
Step 1.2 Frame ↔ Story/FM       → 01_2.*_关联映射.md        [RULES/figma/]
Step 2   UI 元素清单（逐 Frame） → 02.*_UI元素清单.md        [RULES/figma/]  ← 不在 testing 重复写 02
Step 3   功能测试用例            → 03.*_功能测试用例.md      [本目录] ★
Step 4   BDD .feature           → BDD/*.feature             [RULES/bdd/](../bdd/README.md)
```

**边界**：

| 主题 | 改哪里 |
|------|--------|
| 怎么从 Figma 抽元素、INVENTORY 表结构、禁止跨 Frame 借 Node | `RULES/figma/` |
| 怎么写功能用例、场景命名、PRD 规则覆盖、用例 Gate | **`RULES/testing/`（本目录）** |
| 怎么从 03 转 Gherkin、设计参考 LINK | `RULES/bdd/BDD_CREATE.md` |

---

## 产出目录约定

与 `SKILL.md` 会话目录一致；**功能用例文件固定为 Step 3 产出**：

```text
{需求工作目录}/                    # 例：project/dipbit_test/trex/领奖中心/
├── 01.{模块}_PRD 规范分析.md      # Step 1（输入）
├── 01_1.Figma_list.md             # Step 1.1（输入，有 Figma 时）
├── 01_2.Figma_Frame_*_关联映射.md  # Step 1.2（输入，有 Figma 时）
├── 02.{模块}_UI元素清单.md         # Step 2（输入；禁止在 03 里另造一份元素清单）
├── 03.{模块}_功能测试用例.md       # Step 3 ★ 本目录规则产出
└── BDD/
    └── {模块}_{功能}_YYYY_MM_DD.feature   # Step 4
```

**命名**：`03.` + 模块中文名/英文名 + `_功能测试用例.md`。

**不要**在 Step 3 再输出独立的 `03.UI_ELEMENT_INVENTORY.md`（Frame-First 流程下元素清单仅 `02` 一份）。

---

## Step 3 执行顺序（摘要）

完整步骤见 [TESTING.md](./TESTING.md)；质量标准见 [rules.md](./rules.md)。

1. **读输入**：`01` **§零-B**（Story/AC 唯一需求锚）、`01_2` **表 C**、`02`
2. **PRD 业务规则提取清单**（`01` §四；规则编号 ↔ Story/AC 映射）
3. **业务流程梳理**（主流程 / 分支 / 状态机；服务于 Story 验收）
4. **测试场景清单**（每行 **Story ID + AC**；含关联 Frame）
5. **详细用例**（`## {Story ID}` + `### AC-xxx`；步骤表含 `INVENTORY_ID` + Node + **Frame Node**）
6. **附录 A：AC 追溯总表** + Story 覆盖统计（**Gate 以附录 A 全 ✅ 为准**）
7. **Step 3 出口 Gate**（见 [TESTING.md](./TESTING.md) §5.2）→ 人工确认 → 通过后进入 Step 4

---

## User Story 为核心（全 PRD 类型统一，强制）

| 层级 | 说明 |
|------|------|
| **规范来源** | `01` §零-B 的 `{Story ID}` + `{AC-xxx}`（Type A/B：源 Story；Type C：测试规范 Story，如 `CC-01`） |
| **测试化** | 用例是对 AC 的可执行展开：**1 Story → 1..n 条用例**；通常 **1 AC → 1 条**，复杂 AC 可拆边界/状态多条 |
| **数值/计算参数化** | 展示格式 → [`rules.md`](./rules.md) **§6.5**；MAX/公式算出的 UI 数值 → **§6.6**（禁止预期列只写 `min(...)`） |
| **Figma** | 经 `01_2` **表 C**：Story → 要打开的 Frame → `02` INVENTORY → `03` 步骤 |
| **PRD 追溯** | 字段 **`PRD 追溯`**：raw `§2.x`、`FM-xx`、`01` 规则号（NR/WR…）；**禁止**把 `§2.x` 写成唯一「规范来源」 |
| **执行编号** | 可选 `TC-xxx` 台账；**禁止**以 `TC` 或 `FM` 作为 `03` 一级分章 |

```text
01 §零-B → 01_2 表 C → 02 → 03（规范来源=Story+AC）→ BDD
```

与 [`../bdd/README.md`](../bdd/README.md) 追溯链、`../prd/README.md` Type C §零-B 一致。

---

## Figma 相关（只引用，不重复）

写 `03` 时 **Node ID / INVENTORY_ID 必须来自当前场景对应 Frame 在 `02` 中的小节**：

- 表头增加 **Frame Node**（推荐）：`32401-9281`
- 禁止用其他 Frame 的 Node；禁止用 Frame 根代替错误文案叶子节点  
- **Tooltip/Hover**：步骤表须含触发 `HELP_ICON` 与浮层 `TOOLTIP_TITLE`/`BODY` 的叶子 Node（`02` 须先按 figma **EXTRACT §0.6** 入库）  
- 细则：[`../figma/FIGMA_PIPELINE.md`](../figma/FIGMA_PIPELINE.md) §五、§6.1

`INVENTORY_ID` 在 Frame-First 下前缀为 `{模块}_F{01_1序号}_`（例 `CLAIM_F10_ERR_MSG_001`），与 figma §4.4 一致；页面/区域命名见 [rules.md](./rules.md) §4.5（旧项目可并存）。

---

## 修改本目录时的检查清单

- [ ] `TESTING.md` 与 `rules.md` 无矛盾（流程 vs 标准）
- [ ] `SKILL.md` Step 3 仅保留索引，不复制大段正文
- [ ] `figma/FIGMA_PIPELINE.md` §六 仍指向本目录（不重复 Step 3 全文）
- [ ] 产出路径仍为 `03.{模块}_功能测试用例.md`，元素清单仍指 `02`
- [ ] Step 3 与 `prd`/`bdd`/`figma` 对 Story 核心的表述一致（无「Type C 用 FM」旧句）

---

## 快速跳转

| 我要… | 打开 |
|--------|------|
| 跑 Step 3 全流程 | [TESTING.md](./TESTING.md) |
| 用例表格列、优先级、状态机检查表 | [rules.md](./rules.md) |
| 抽 Figma / 写 02 | [../figma/README.md](../figma/README.md) |
| 写 BDD | [../bdd/README.md](../bdd/README.md) |
