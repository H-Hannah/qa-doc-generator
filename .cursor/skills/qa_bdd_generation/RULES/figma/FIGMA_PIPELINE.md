# Figma 流水线与产出规范

> **版本**: 2.1（方案 A 合并）  
> **更新日期**: 2026-05-26（§3.3/§3.5 + EXTRACT §0.6 防 Tooltip 遗漏）  
> **取代**: `FRAME_FIRST_PIPELINE.md`、`UI_ELEMENT_INVENTORY.md`  
> **配套技术手册**: [FIGMA_EXTRACT.md](./FIGMA_EXTRACT.md)（MCP / Sub Agent / 提取深度）  
> **入口**: [README.md](./README.md)

---

## 一、四层数据模型（不可打乱顺序）

| 层级 | 产出文件 | 粒度 | 职责 |
|------|----------|------|------|
| L1 | `01_1.Figma_list.md` | **顶层 Frame** | Canvas 下业务 Frame 索引（过滤 H5/Group） |
| L2 | `01_2.Figma_Frame_UserStory_关联映射.md` | **Frame ↔ User Story/AC** | 每个 Frame 关联 Story；Story 反查 Frame 列表 |
| L3 | `02.{模块}_UI元素清单.md` | **Frame 内子元素** | **仅**从 L1 每个 Frame 解析子节点，禁止跨 Frame 借 Node |
| L4 | `03.*功能测试用例.md` | **用例步骤** | Story → Frame → INVENTORY_ID → Node |

```text
User Story (PRD)
    ↓ 01_2
01_1 顶层 Frame 列表
    ↓ 逐 Frame（见 FIGMA_EXTRACT Part 2）
02 子元素清单（N 个 Frame = N 个小节）
    ↓
03 用例 / 04 BDD
```

| 步骤 | 读本文档 | 读 EXTRACT |
|------|----------|------------|
| 1.1 | — | Part 1 |
| 1.2 | §二 | — |
| 2 | §三–§五 | Part 2 |
| 3–4 | §六 | Part 2 §七（BDD LINK） |

---

## 二、Step 1.2 — Frame 与 User Story 关联映射

### 2.1 输入 / 输出

| 项 | 说明 |
|----|------|
| **输入** | `01_1.Figma_list.md` + **`01` §零-B 测试规范 Story**（Type C 源 PRD 亦在此；`FM` 仅追溯列） |
| **输出** | `01_2.Figma_Frame_UserStory_关联映射.md` |

### 2.2 强制规则

1. **Frame 全集**：`01_2` 总表行数 = `01_1` 业务 Frame 行数（不得遗漏变体 Frame，如 `19115`）。
2. **禁止替代表**：`17913` 与 `19115` 必须各占一行，不得合并为「代表 Frame」。
3. **双向索引**（三张表必选）：
   - **表 A** `Frame → Story`（+ 可选 FM 追溯列）
   - **表 B** `FM → Frame`（源 PRD 追溯，**不作** Step 3/4 主锚）
   - **表 C** `Story（01 §零-B）→ Frame 列表` — **Step 3/4 / BDD 主锚**（领奖中心见 `01_2` 一-C）
4. **无 Story 的 Frame**：标 `❌ 无对应`，进待确认；**不得在 Step 2 编造元素**。
5. **不合格即删**：缺 Frame、无表 C、仅用 FM 代替 Story 主表 → **删除 `01_2` 全文重写**。

### 2.3 关联映射总表格式

| 序号 | Figma Frame Name | Node ID | 业务功能理解 | 关联的 User Story | 关联强度 | Figma URL |
|------|------------------|---------|-------------|-------------------|----------|-----------|

**关联强度**：🔗 直接对应 | 🔗 间接对应 | ❌ 无对应

### 2.4 覆盖状态（按 Story 分组）

| 状态 | 定义 |
|------|------|
| ✅ 完整覆盖 | Story 全部 AC 有对应 Frame |
| ⚠️ 部分覆盖 | 部分 AC 有 Frame |
| ❌ Figma 缺失 | 无 Frame（用户确认） |

### 2.5 人工确认 Gate

关联映射完成后 **必须** 用户确认，方可执行 Step 2。详见 `SKILL.md` Step 1.2 询问话术。

---

## 三、Step 2 — UI 元素清单（Frame-First）

### 3.1 输入 / 输出

**输入（顺序强制）**：

1. `01_1.Figma_list.md`
2. `01_2.Figma_Frame_UserStory_关联映射.md`
3. User Story PRD

**禁止**：仅用 PRD 反查几个 Node（旧「稀疏解析」已废止）。

**输出**：`02.{模块}_UI元素清单.md`

**MCP 操作**：见 [FIGMA_EXTRACT.md](./FIGMA_EXTRACT.md) Part 2。

### 3.2 文档结构（强制）

```markdown
# UI 元素清单 - {模块}

## 零、Frame 索引（来自 01_1）
| 01_1 # | Frame Name | Frame Node ID | 关联 Story |

## Frame 01: {name}
**Frame Node ID**: ...
**关联 Story / AC**: ...
**根级子 Frame 清单（Gate，Hover/浮层画板必填）**：
| # | 子 Frame 名称 | Node ID | 提取状态 |
| 1 | … | … | ✅ / ⏳ |

| INVENTORY_ID | 元素类型 | 分组/层名 | 文案(实际显示) | Node ID | Figma URL | 可断言 |
...

（共 N 节，N = 01_1 业务 Frame 数）
```

### 3.3 逐 Frame 解析（强制）

对 `01_1` 中**每一个**顶层 Frame：

0. **`get_metadata(Frame 根)` 完整树**（禁止只读前 100 行；超大落盘 `_figma_meta/`）→ 列出 **Frame 根下所有一级子 Frame**（EXTRACT **§0.6**）
1. `get_screenshot` → 判断整页 / 弹窗 / **整页+Hover 浮层** / 状态页（EXTRACT §零）
2. **对每个根级子 Frame 各做一遍** `get_metadata` / `get_design_context` → 叶子可断言节点（EXTRACT §一–§六）
3. 输入区：容器与 value/error **TEXT 分行**
4. 错误态：错误文案单独 Node（例 `10455`），**禁止**只写 Frame 根（例 `9281`）
5. **Tooltip/Hover**：触发 `ICON_BUTTON` + 浮层 `TOOLTIP_TITLE` / `TOOLTIP_BODY` **分行**（禁止仅 `FRAME_ROOT`）
6. **INVENTORY_ID**：`{模块}_F{01_1序号}_{角色}`，如 `CLAIM_F10_ERR_MIN_MSG_001`、`CLAIM_F04_TOOLTIP_BODY_001`
7. **禁止跨 Frame 复用 Node**

### 3.4 Step 2 与 Sub Agent（工作量大时的标准做法）

> **原则**：Step 2 的「逐 Frame」是**产出结构**要求；**执行方式**应对 `01_1` 中每个 Frame **并行委派 Sub Agent**，由主 Agent 汇总写入 `02`。技术细节见 [FIGMA_EXTRACT.md](./FIGMA_EXTRACT.md) Part 2 §八；`SKILL.md` Step 2 第二步与之对齐。

#### 何时必须用 Sub Agent

| 条件 | 要求 |
|------|------|
| `01_1` 业务 Frame 数 **≥ 5** | **必须**按 Frame 拆分 Sub Agent，禁止主 Agent 单线程串行解析全部 Frame |
| 单次 `get_metadata` 超大 / 写入临时文件 | **必须**用 Sub Agent 读完整元数据（Part 1 同样适用） |
| 单个 Frame 子树仍超大 | 该 Frame 再拆 Explore（结构）+ generalPurpose（弹窗内容区） |

#### 推荐编排（以 17 Frame 为例）

```text
主 Agent
  ├─ 读 01_1 / 01_2 / PRD，写 02 骨架（§零 Frame 索引）
  ├─ 按批并行 Task（每批 3～5 个 Frame）
  │    └─ 每个 Sub Agent：仅 1 个 01_1 # 的 Frame
  │         · get_metadata(nodeId=该 Frame)
  │         · 输出 ## Frame NN 表格（FRAME_ROOT、ERR_MSG…）
  │         · INVENTORY_ID：{模块}_F{NN}_
  └─ 主 Agent 合并 → §3.5 Gate → 完整 02
```

| 批次 | 领奖中心建议范围 | 并行上限 |
|------|------------------|----------|
| 1 | #1～#5 | 5 |
| 2 | #6～#10 | 5 |
| 3 | #11～#15 | 5 |
| 4 | #16～#17 | 2 |

**Sub Agent 类型**：默认 `generalPurpose`；超大 metadata 用 `explore`。

**任务描述须含**：fileKey、Frame nodeId、`01_1 #`、输出表头、**EXTRACT §0.6 根级子 Frame 双遍扫描**、§1.4 叶子 Node 规则、**`get_metadata` 读全文（禁止截断前 100 行）**、**仅回传该 Frame 小节**。

**主 Agent 汇总**：检查小节数 = `01_1` 行数；禁止只抽 P0 Frame 却声称 02 已完成（若做样板须在文首标「进行中 x/17」）。

### 3.5 完成标准（Gate）

| 检查项 | 标准 |
|--------|------|
| Frame 小节数 | = `01_1` 业务 Frame 数 |
| 每 Frame | ≥1 叶子可断言节点（纯装饰标 `SKIP`） |
| **根级子 Frame 清单** | Hover/解释类画板：表内行数 = `get_metadata` 根下一级子 Frame 数；**无「仅主内容、无浮层」假完成** |
| **Tooltip 行** | 截图或 Story 有 Tooltip/悬停说明时，必有 `TOOLTIP_*` / `HELP_ICON_*` 叶子行，且 Node ≠ 仅 Frame 根 |
| 错误态 Frame | 除 `FRAME_ROOT` 外有 ERR_MSG / INPUT 等 |
| Link 抽检 | 每 Frame 抽 1 个，高亮叶子非整屏；**另抽 1 个 Tooltip 正文 Node** |
| Sub Agent | Frame ≥5 时已按 §3.4 分批并行，非主 Agent 单线程硬扛 |
| metadata | 未使用「只读前 100 行」捷径；超大已用 `_figma_meta/` 全文 |

**不合格 → 删除 `02.*` 全文重写。**

#### `_figma_meta/` 临时缓存（Gate 通过后清理）

| 项 | 说明 |
|----|------|
| **用途** | Step 2 解析时落盘的 `get_metadata` 原始树（按 Frame 一个 `{nodeId}.txt`），供 Sub Agent 读取 |
| **非交付物** | `03`、BDD 只引用 `02` 中的 INVENTORY_ID / Node ID，**不依赖**此目录 |
| **何时删** | `02` 通过 §3.5 Gate 后，**删除**模块目录下整个 `_figma_meta/` |
| **版本库** | 勿提交；可在模块或仓库 `.gitignore` 增加 `_figma_meta/` |
| **重跑** | 设计变更或单 Frame 补扫时，可再建目录并重新 `get_metadata` |

---

## 四、INVENTORY_ID 与表格列（原 UI_ELEMENT_INVENTORY）

### 4.1 使用说明

- 清单在功能测试用例 **之前** 完成。
- 元素经 Figma MCP 提取（或 PRD 仅作文案对照，Node 仍来自 Figma）。
- 用例通过 **INVENTORY_ID** 引用，不直接写模糊中文名。
- 命名：**ENGLISH_UPPER_SNAKE_CASE**。

### 4.2 推荐列（Frame 小节内）

| INVENTORY_ID | 元素类型 | 分组/层名 | 文案(实际显示) | Node ID | Figma URL | PRD/AC | 可断言 |
|--------------|----------|-----------|----------------|---------|-----------|--------|--------|

**Figma URL**：`https://www.figma.com/design/{fileKey}?node-id={NodeID}`（横线格式，**不含文件名**）。

**Node 格式**：API 用 `32401:7895`；清单 URL 用 `32401-7895`。

### 4.3 元素类型分类

| 类别 | 元素类型 |
|------|----------|
| **表单类** | INPUT, TEXTAREA, RADIO, CHECKBOX, SELECT, DROPDOWN, DATE_PICKER, SWITCH, SLIDER |
| **操作类** | BUTTON, LINK, ICON_BUTTON |
| **展示类** | TEXT, HEADING, LABEL, BADGE, TAG, ICON, IMAGE, CARD |
| **反馈类** | MODAL, ALERT, TOAST, EMPTY_STATE, LOADING |
| **导航类** | TABS, NAVBAR, PAGINATION |

### 4.4 命名规则

1. Frame 内前缀：`{模块}_F{01_1序号}_` + 角色（如 `ERR_MIN_MSG`）。
2. 可追溯：每行有 Node ID + PRD/AC。
3. Figma 变更时同步更新对应 Frame 小节。

### 4.5 用例引用示例

```markdown
| 步骤 | 操作 | 预期结果 | UI 元素 | Node ID | Frame Node |
|------|------|----------|---------|---------|------------|
| 1 | 输入 5 USDC | 框变红；minimum... | CLAIM_F10_ERR_MIN_MSG_001 | 32401-10455 | 32401-9281 |
```

---

## 五、同类文案多 Frame（勿混 Node）

| 文案语义 | 主页面 Frame | Node | 弹窗错误 Frame | Node |
|----------|--------------|------|----------------|------|
| 最低提现说明（长句 + Guardian） | `17913` 等 | `18370` | — | — |
| 输入 &lt;10 校验（短句红字） | — | — | `9281` | `10455` |

**不得**用 `18370` 断言弹窗校验，**不得**用 `9281` 代替 `10455`。

---

## 六、Step 3 / 4 — 用例与 BDD

> **Step 3 工作流、产出路径、用例正文结构** → 以 [`../testing/README.md`](../testing/README.md) 为准（`TESTING.md` + `rules.md`）。本节仅保留 **Figma 与 Node 引用** 约束。

### 6.1 功能测试 `03`（Figma 引用）

| 列 | 规则 |
|----|------|
| UI 元素 | `INVENTORY_ID`（来自 `02`） |
| Node ID | 来自**本步骤场景 Frame** 在 `02` 中的小节 |
| Frame Node | 建议增加，便于审查 |
| 禁止 | 其他 Frame 的 Node；用 Frame 根代替错误文案 |

### 6.2 BDD `.feature`

- **组织**：一 Story 一 `.feature`（`01` §零-B 文件名）；场景 `AC-xxx`，`# PRD 来源：CC-xx AC-xxx`。
- **关键字 → Figma**：与 `03` 一致——可定位 UI 关键字在断言后附 `# 设计参考 LINK: …`（**仅**来自 `03` 的**叶子** Node ID）。`INVENTORY_ID` 留在 `03` 表格，**不**写入 `.feature`。
- 无 Figma：Toast、纯后端轮询 → `# 设计参考：缺失（…）`。
- 详见 [`../bdd/README.md`](../bdd/README.md) 追溯链与 `SKILL.md` Step 4。

---

## 七、维护约定

1. 流程变更只改 **本文档**；MCP/工具变更只改 **FIGMA_EXTRACT.md**。
2. 禁止新增第 3 个平级 Figma 正文；例外须更新 README。
3. Step 2 前自检：`01_2` 行数 = `01_1` 业务 Frame 行数。

---

**文档结束**
