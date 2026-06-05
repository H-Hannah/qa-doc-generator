# PRD 规则（Step 1）— 唯一入口

> **治理约定**：PRD 规范分析的**工作流、产出目录、文档结构、质量标准** 以本目录为准。  
> Step 1 的流程或规则变更 → **只改 `RULES/prd/`**；`SKILL.md` Step 1 保留索引即可。

---

## 文件职责

| 文件 | 职责 |
|------|------|
| **[README.md](./README.md)**（本文件） | 导航、目录约定、与上下游步骤边界 |
| **[PRD.md](./PRD.md)** | Step 1 **执行流程**（类型识别、User Story 验证、两轮分析、待确认项） |
| **[rules.md](./rules.md)** | PRD **质量标准** + **Step 1 产出《PRD 规范分析》文档结构（第三章，强制）** |

```
Step 1 = PRD.md（怎么做） + rules.md（合不合格 + 01 文档长什么样）
```

---

## 在总流水线中的位置

```text
Step 1   PRD 规范分析          → 01.*_PRD 规范分析.md     [本目录] ★
Step 1.1 Figma 顶层 Frame       → 01_1.Figma_list.md       [RULES/figma/]
Step 1.2 Frame ↔ Story/FM       → 01_2.*_关联映射.md        [RULES/figma/]
Step 2   UI 元素清单             → 02.*_UI元素清单.md        [RULES/figma/]
Step 3   功能测试用例            → 03.*_功能测试用例.md      [RULES/testing/]
Step 4   BDD .feature            → BDD/*.feature             [RULES/bdd/]
```

**边界**：

| 主题 | 改哪里 |
|------|--------|
| PRD 是否 User Story、规范分析章节零~十 | **`RULES/prd/`** |
| Figma Frame、UI 清单、Node 引用 | `RULES/figma/` |
| 功能测试用例 | `RULES/testing/` |
| Gherkin / 断言 | `RULES/bdd/` |
| 会话 Step 0 书面计划 | `RULES/EXECUTION_PLAN_TEMPLATE.md` |

---

## 产出目录约定

```text
{需求工作目录}/
└── 01.{模块名称}_PRD 规范分析.md    # Step 1 ★
```

**命名示例**：`01.个人奖励中心_Claim_Center_PRD 规范分析.md`

**正文结构（强制）**：见 [rules.md 第三章](./rules.md)（章节零~十 + 附录；**禁止**把 Step 0 执行计划写入分析正文）。

---

## PRD 类型与后续步骤

| PRD 类型 | 说明 | Step 1 后 |
|----------|------|-----------|
| **A/B User Story** | 源 PRD 含 Story ID + 作为/我想要/以便于 + Story 级 AC | `01` 验证与映射；Step 3/4 以源 Story/AC 为准 |
| **C 传统功能列表** | 源 PRD 为功能模块 + 章节验收 | **§零 仅审计源格式**；必须在 `01` **§零-B（测试规范 Story 清单）** 产出 `CC-xx`（或项目约定前缀）+ `AC-xxx`；**Step 3/4/BDD 只认 `01`，不认 raw PRD 形态** |

**测试规范源（强制）**：无论 A/B/C，`01.{模块}_PRD 规范分析.md` 是测试链路的 **User Story 核心**。Type C 时 `FM-xxx` 仅写入规则表「对应 Story」列作追溯，**禁止**在 BDD 场景名或 `# PRD 来源` 中仅以 `FM-xx` 作为唯一锚点。

---

## Step 1 执行顺序（摘要）

1. 读源 PRD（路径或钉钉文档）
2. **User Story 格式验证**（[PRD.md](./PRD.md) 零之一）→ 记录源 PRD 格式结论；Type C 须在 `01` 完成 **§零-B 测试规范 Story** 后方可进入 Step 3/4
3. 按 [rules.md](./rules.md) 衡量质量；输出结构按 **第三章**
4. 业务规则提取清单、两轮分析、待确认项、Figma 覆盖占位（后续 Step 1.1 填）
5. **人工确认 Gate** → 通过后进入 Step 1.1 / 1.2 或 Step 2

---

## 修改本目录时的检查清单

- [ ] `PRD.md` 与 `rules.md` 无矛盾
- [ ] `SKILL.md` Step 1 指向 `./RULES/prd/README.md`
- [ ] 第三章结构与现有 `01.*_PRD 规范分析.md` 样例一致

---

## 快速跳转

| 我要… | 打开 |
|--------|------|
| 跑 Step 1 全流程 | [PRD.md](./PRD.md) |
| `01` 文档要有哪些章节 | [rules.md](./rules.md) **§三** |
| User Story / AC 怎么写才算合格 | [rules.md](./rules.md) **§一** |
| 接 Figma | [../figma/README.md](../figma/README.md) |
