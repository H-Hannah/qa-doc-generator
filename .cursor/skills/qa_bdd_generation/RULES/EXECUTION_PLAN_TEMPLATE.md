# 执行计划模板

**版本**: 1.1
**最后更新**: 2026-05-26

**用途**：在开始任何步骤之前，输出书面执行计划（**Step 0，全流水线**）。

> **原则**：无计划 = 无执行，必须先输出计划，方可开始执行。  
> **位置**：本文件留在 `RULES/` 根目录，**不**放入 `RULES/bdd/`（bdd 目录仅 Step 4 Gherkin 规则）。

**追溯链（计划须写明）**：`01` §零-B Story/AC → `01_2` 表 C → `02` → `03`（规范来源=Story+AC）→ BDD。Type C 须在 Step 1 完成 §零-B 后方可列 Step 3/4。

---

## 模板格式

```markdown
## 执行计划

**当前会话目标**：[例如：Rexy 远征 BDD 测试用例生成]

**前置条件检查**：
- [ ] PRD 文档路径/URL: [路径]
- [ ] Figma URL: [URL]
- [ ] 已完成步骤及输出文件:
  - Step 1: [文件路径] (已完成/待执行)
  - Step 1.1: [文件路径] (已完成/待执行)
  - Step 2: [文件路径] (已完成/待执行)

**当前执行**：Step X - [步骤名称]
**输出文件**：[文件路径]

**后续步骤**：
1. Step X 完成后 → 等待用户确认
2. Step X+1: [步骤名称]
3. Step X+2: [步骤名称]
```

---

## 字段说明

| 字段 | 说明 | 示例 |
|------|------|------|
| 当前会话目标 | 明确告知用户本次会话要完成什么 | Rexy 远征 BDD 测试用例生成 |
| PRD 文档路径/URL | PRD 文档的完整路径或 URL | `/Users/visionhsu/Documents/.../prd.md` |
| Figma URL | Figma 设计稿的完整 URL | `https://www.figma.com/design/cdLnaGaisTnutAaEikGCi8...` |
| 已完成步骤及输出文件 | 列出之前会话已完成的步骤和输出文件 | Step 1: `01.PRD 规范分析.md` (已完成) |
| 当前执行 | 明确当前要执行的 Step 编号及名称 | Step 3 - 功能测试用例生成 |
| 输出文件 | 当前 Step 的输出文件路径 | `03.{模块名称}_功能测试用例.md` 或 `BDD/*.feature` |
| 后续步骤 | 列出剩余的步骤 | Step 4: BDD → `{需求目录}/BDD/`（规则见 `RULES/bdd/`） |

---

## 示例

### 示例 1：完整流程开始

```markdown
## 执行计划

**当前会话目标**：Rexy 远征 BDD 测试用例生成

**前置条件检查**：
- [x] PRD 文档路径：`/Users/visionhsu/Documents/ai_agent_demo/project/dipbit_test/trex/远征/prd.md`
- [x] Figma URL: `https://www.figma.com/design/cdLnaGaisTnutAaEikGCi8/T-Rex-开发文档`
- [ ] 已完成步骤及输出文件:
  - Step 1: `01.PRD 规范分析.md` (待执行)
  - Step 1.1: `01_1.Figma_list.md` (待执行)
  - Step 2: `02.UI 元素清单.md` (待执行)

**当前执行**：Step 1 - PRD 需求分析
**输出文件**：`01.PRD 规范分析.md`

**后续步骤**：
1. Step 1 完成后 → 等待用户确认
2. Step 1.1: Figma 覆盖分析
3. Step 2: Figma 元素提取
4. Step 3: 功能测试用例生成
5. Step 4: BDD 场景生成
```

### 示例 2：中途继续（Step 3）

```markdown
## 执行计划

**当前会话目标**：Rexy 远征 BDD 测试用例生成

**前置条件检查**：
- [x] PRD 文档路径：`/Users/visionhsu/Documents/ai_agent_demo/project/dipbit_test/trex/远征/prd.md`
- [x] Figma URL: `https://www.figma.com/design/cdLnaGaisTnutAaEikGCi8/T-Rex-开发文档`
- [x] 已完成步骤及输出文件:
  - Step 1: `01.PRD 规范分析.md` (已完成)
  - Step 1.1: `01_1.Figma_list.md` (已完成)
  - Step 2: `02.UI 元素清单.md` (已完成)

**当前执行**：Step 3 - 功能测试用例生成
**输出文件**：`03.{模块名称}_功能测试用例.md`

**后续步骤**：
1. Step 3 完成后 → 等待用户确认
2. Step 4: BDD 场景生成
```

---

## 强制规则

> **【强制】只有输出书面执行计划后，方可开始执行任何步骤。**

> **【强制】每个步骤完成后，必须使用 `TaskUpdate` 标记任务状态。**

> **【强制】人工确认后、下一步开始前，必须执行环节交接检查。**

---

## 环节交接检查清单

**在人工确认后、下一步开始前，必须逐项回答**：

- [ ] 上一个 Step 的输出文件路径是什么？
- [ ] 上一个 Step 的输出是否已通过用户确认？
- [ ] 当前 Step 的输入是否就是上一个 Step 的输出？
- [ ] 当前 Step 的输出文件格式是否符合模板要求？
- [ ] 当前 Step 的质量检查清单是否已逐项勾选？

**只有全部回答为"是"后，方可开始执行下一步。**

---

## 任务追踪规则

1. **会话开始时**：使用 `TaskCreate` 为每个待执行步骤创建任务卡片
2. **Step 开始前**：使用 `TaskUpdate` 标记为 `in_progress`
3. **Step 完成后**：使用 `TaskUpdate` 标记为 `completed`，并输出文件路径
4. **人工确认后**：读取下一个任务状态，确认是否可执行（检查 `blockedBy`）

### 任务创建示例

```
TaskCreate:
- subject: "Step 1: PRD 需求分析"
- description: "验证 PRD 质量，输出《PRD 规范分析文档》"
- activeForm: "分析 PRD 需求"

TaskCreate:
- subject: "Step 1.1: Figma 覆盖分析"
- description: "分析 Figma Frame 与 PRD 需求的覆盖关系"
- activeForm: "分析 Figma 覆盖"

TaskCreate:
- subject: "Step 2: Figma 元素提取"
- description: "调用 Figma MCP 获取元素，生成 UI 元素清单"
- activeForm: "提取 Figma 元素"

TaskCreate:
- subject: "Step 3: 功能测试用例生成"
- description: "基于 PRD 和 UI 元素，生成详细测试用例"
- activeForm: "生成测试用例"

TaskCreate:
- subject: "Step 4: BDD 场景生成"
- description: "转换为 Gherkin 格式的 BDD 用例"
- activeForm: "生成 BDD 场景"
```

### 任务状态更新示例

```
# Step 1 开始
TaskUpdate:
- taskId: "1"
- status: "in_progress"

# Step 1 完成
TaskUpdate:
- taskId: "1"
- status: "completed"
```

---

## 输出文件

`./RULES/EXECUTION_PLAN_TEMPLATE.md`
