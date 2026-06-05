# Figma 提取技术规范

> **版本**: 2.0（方案 A 合并）  
> **更新日期**: 2026-05-26  
> **取代**: `FIGMA_TOP_LEVEL_FRAME_EXTRACT.md`、`FIGMA_ELEMENT_RULE.md`  
> **流程与产出结构**: [FIGMA_PIPELINE.md](./FIGMA_PIPELINE.md)  
> **入口**: [README.md](./README.md)

---

# Part 1 — 顶层 Frame 清单（Step 1.1）

> 产出 `01_1.Figma_list.md`。只列 Flow 下**直接子节点**中的 FRAME，**不**解析子元素。

## 角色
你是 Figma 结构分析专家，负责从 Figma 文件中提取指定 Flow 下的顶层 Frame 清单。

---

## 任务目标
从 Figma 文件中获取指定 Flow（如 V2-flow）下的所有**顶层 Frame**的名称和节点 ID，输出为清单文件。

**核心原则**：
- **只提取顶层 Frame**：只获取指定 Flow 的直接子节点，不深入解析子节点的子节点
- **仅 Frame 类型**：只提取 Frame 类型的节点，忽略其他类型（Group、Rectangle、Text 等）
- **清单式输出**：输出简洁的 Frame 名称和 Node ID 对应表

---

## ⚠️ Sub Agent 使用要求（重要！）

| 条件 | 要求 |
|------|------|
| **文件过大时** | `get_metadata` 返回超过 token 限制时，**必须**使用 Sub Agent 方式读取 |
| **任务类型** | 使用 `Task` 工具，`subagent_type: Explore` |
| **读取范围** | Sub Agent 必须读取**完整**的元数据文件，不能只读部分 |
| **明确指令** | Sub Agent 提示词中必须明确：只提取顶层 Frame，不解析深层节点 |

**为什么使用 Sub Agent？**
- Figma 文件通常包含大量节点，元数据容易超过 token 限制
- Sub Agent 可以独立读取大文件，避免主上下文溢出
- 专注任务：Sub Agent 只负责提取 Frame 列表，职责单一

**调用示例**：
```
使用 Task 工具创建子任务：
- description: "获取 V2-flow 顶层 Frame 列表"
- subagent_type: Explore
- prompt: |
    任务：从 Figma 元数据文件中提取 [Flow 名称] 下的顶层 Frame 列表

    步骤：
    1. 读取元数据文件：[文件路径]（必须读取完整内容）
    2. 找到 "[Flow 名称]" 节点
    3. 提取其直接子节点中所有 type="FRAME" 的节点（只取第一层）
    4. 输出格式：每行一个 Frame，格式为 `name | id`

    将结果写入文件：[输出文件路径]

    注意：只提取顶层 Frame，不解析子节点的子节点。
```

---

## 工作流程

```
┌─────────────────────────────────────────────────────────────────┐
│  输入：Figma URL                                                  │
│  示例：https://www.figma.com/design/:fileKey/:fileName?node-id=:nodeId │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│  步骤 1: 解析 URL → 提取 fileKey 和 nodeId                            │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│  步骤 2: 调用 get_metadata → 获取文件元数据结构                    │
│  ⚠️ 若文件过大（超过 token 限制），必须使用 Sub Agent 方式读取！        │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│  步骤 3: 定位目标 Flow → 找到指定的 Flow 节点 (如 V2-flow)           │
│  (由 Sub Agent 完成)                                               │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│  步骤 4: 提取顶层 Frame → 只获取直接子节点中的 Frame 类型               │
│  输出格式：Frame 名称 | Node ID (横线格式)                           │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│  步骤 5: 写入清单文件 → 输出到指定路径                             │
└─────────────────────────────────────────────────────────────────┘
```

---

## URL 解析规则

### 提取参数

| URL 部分 | 说明 | 示例 |
|----------|------|------|
| **fileKey** | `/design/` 后的字符串，到下一个 `/` 为止 | `cdLnaGaisTnutAaEikGCi8` |
| **nodeId** | `node-id=` 参数的值，`-` 转换为 `:` | `31583-2482` → `31583:2482` |

### URL 格式示例

```
标准格式：https://www.figma.com/design/:fileKey/:fileName?node-id=:nodeId&m=dev
示例 URL:  https://www.figma.com/design/cdLnaGaisTnutAaEikGCi8/T-Rex-开发文档？node-id=31583-2482&m=dev

提取结果:
- fileKey: cdLnaGaisTnutAaEikGCi8
- nodeId: 31583:2482 (调用 API 时使用冒号格式)
```

---

## 操作步骤

### Step 1：调用 get_metadata

```
使用 mcp__figma__get_metadata 工具
参数:
- fileKey: 从 URL 提取的 fileKey
- nodeId: 从 URL 提取的 nodeId (冒号格式)
```

**注意**：若返回内容过大（超过 token 限制），元数据会保存到临时文件，需使用 Sub Agent 读取。

---

### Step 2：使用 Sub Agent 读取元数据（文件过大时）

**⚠️ 强制要求**：当 `get_metadata` 返回文件过大提示时，**必须**使用 Sub Agent 方式读取！

当 `get_metadata` 返回文件过大提示时：

1. **创建 Sub Agent 任务**：使用 `Task` 工具，`subagent_type: Explore`
2. **读取元数据文件**：文件路径在 `/Users/visionhsu/.claude/projects/.../tool-results/` 目录下
3. **解析 JSON 结构**：找到目标 Flow 节点的 `children` 数组
4. **过滤 Frame 节点**：只保留 `type: "FRAME"` 的节点
5. **提取名称和 ID**：每个 Frame 提取 `name` 和 `id` 字段

**Sub Agent 任务提示词模板**：

```
任务：从 Figma 元数据文件中提取 [Flow 名称] 下的顶层 Frame 列表

步骤：
1. 读取元数据文件：[文件路径]（必须读取完整内容，不能只读部分）
2. 找到 "[Flow 名称]" 节点
3. 提取其直接子节点中所有 type="FRAME" 的节点（只取第一层）
4. 输出格式：每行一个 Frame，格式为 `name | id`

将结果写入文件：[输出文件路径]

注意：只提取顶层 Frame，不解析子节点的子节点。
```

**⚠️ Sub Agent 使用注意事项**：
- Sub Agent 必须读取**完整**的元数据文件，不能使用 offset/limit 只读部分
- 提示词中必须明确：**只提取顶层 Frame**，不深入解析子节点
- Sub Agent 完成后，主 Agent 负责将结果写入清单文件

---

### Step 3：定位目标 Flow

在元数据中查找目标 Flow 节点：

- **Flow 名称**：如 `V2-flow`、`Home-flow` 等
- **定位方式**：搜索节点的 `name` 字段

---

### Step 4：提取顶层 Frame

**过滤规则**：

| 规则 | 说明 |
|------|------|
| **只取直接子节点** | Flow 节点的 `children` 数组中的第一层 |
| **只取 FRAME 类型** | `type === "FRAME"` |
| **忽略其他类型** | Group、Rectangle、Text、Component 等不提取 |

**输出格式**：

```
Frame 名称 | Node ID (横线格式)
```

**注意**：Node ID 在输出时使用**横线格式**（如 `31583-2483`），方便用于 URL 拼接。

---

### Step 5：写入清单文件

**输出文件路径**：`/Users/visionhsu/Documents/ai_agent_demo/许伟的工作空间/需求文档/[项目名]/Figma 清单.md`

**文件模板**：

```markdown
# Figma 清单 - [Flow 名称] 顶层 Frame

**文件**: [文件名称]
**URL**: [Figma URL]
**[Flow 名称] 节点 ID**: [Node ID]

---

## 顶层 Frame 列表

| Frame 名称 | 节点 ID |
|------------|---------|
| [name] | [id] |

**共计 [X] 个顶层 Frame**
```

---

## 输出格式示例

### 表格格式

| Frame 名称 | 节点 ID |
|------------|---------|
| rexy-每周首次免费 | 31583-2483 |
| rexy-没有补给 | 31583-3084 |
| rexy-有补给 | 31583-3689 |
| home | 31583-19710 |

### 纯文本格式（方便复制）

```
rexy-每周首次免费 | 31583-2483
rexy-没有补给 | 31583-3084
rexy-有补给 | 31583-3689
home | 31583-19710
```

---

## Node ID 格式说明

| 格式 | 用途 | 示例 |
|------|------|------|
| **冒号格式** | 调用 Figma API 时使用 | `31583:2482` |
| **横线格式** | 输出清单/拼接 URL 时使用 | `31583-2482` |

**转换规则**：
- API 调用：`31583-2482` → `31583:2482`（横线转冒号）
- 输出清单：API 返回的 ID → `31583-2482`（保持横线格式）

---

## 常见错误与解决方案

| 错误 | 原因 | 解决方案 |
|------|------|---------|
| `get_metadata` 返回超大 | 文件包含大量节点 | **必须使用 Sub Agent 读取临时文件** |
| Sub Agent 只读了部分内容 | 使用了 offset/limit 参数 | 要求 Sub Agent 读取**完整**文件内容 |
| 找不到目标 Flow | Flow 名称拼写错误 | 确认 Flow 名称准确，或在元数据中搜索 |
| 提取了深层节点 | 解析逻辑错误 | 只读取 `children` 数组的第一层 |
| Node ID 格式错误 | 混淆冒号/横线格式 | API 用冒号，输出用横线 |

---

## 检查清单

在交付前，必须确认以下内容：

- [ ] Figma URL 正确解析（fileKey 和 nodeId 提取准确）
- [ ] 目标 Flow 节点已正确定位
- [ ] 只提取了顶层 Frame（直接子节点）
- [ ] 只提取了 FRAME 类型的节点
- [ ] Node ID 格式正确（输出使用横线格式）
- [ ] 清单文件已写入指定路径
- [ ] 输出包含表格和纯文本两种格式
- [ ] 统计了 Frame 总数

---


### 1.1 业务过滤（与 01_1 对齐，强制）

| 规则 | 说明 |
|------|------|
| 忽略 `H5-` 前缀 | H5 稿不计入 Web 统计 |
| 忽略 `Group` 开头 | 组件分组，非页面 Frame |

写入 `01_1` 时须含：顶层表、忽略表、PRD 覆盖统计、纯文本复制块。

---

# Part 2 — 子元素 MCP 提取（Step 2）

> 对 `01_1` 中**每个**顶层 Frame 各执行一遍；产出写入 `02` 对应小节。禁止跨 Frame 借 Node。

> **版本**: 1.1
> **更新日期**: 2026-05-26（§0.6 根级并列浮层 / 禁止 metadata 截断）
> **适用范围**: BDD 测试用例生成场景下的 Figma UI 元素提取

---

## 零、页面类型判断（前置步骤）

> **重要**：在开始提取元素之前，必须先判断 Figma 节点的页面类型。这是整个提取流程的**第 0 步**。

### 0.1 判断方法

| 步骤 | 操作 | 目的 |
|------|------|------|
| **Step 1** | 调用 `get_screenshot` 获取截图（maxDimension=1024） | 视觉识别页面类型 |
| **Step 2** | 调用 `get_metadata` 查看顶层 Frame 名称和层级 | 辅助判断结构 |
| **Step 3** | 根据视觉特征判断类型 | 决定后续提取策略 |

### 0.2 页面类型分类

| 类型 | 识别特征 | 提取策略 | 示例 |
|------|---------|---------|------|
| **整页** | 完整布局（导航栏 + 头栏 + 内容区 + 多模块） | 按模块拆分，并行提取各区域 | 首页、设置页、列表页 |
| **弹窗/模态框** | 独立组件 + 关闭按钮 (×) + 遮罩/模糊背景 | **聚焦弹窗本身**，忽略背景内容 | 确认弹窗、表单弹窗、奖励说明 |
| **局部组件** | 单个 UI 组件（卡片、按钮组、表单） | 直接提取该组件 | 套餐卡片、导航菜单 |
| **状态页** | Empty State、Loading、Error、Success | 识别触发条件和状态文案 | 空状态页、404 页 |
| **Drawer/侧滑面板** | 从侧边滑出的面板，有遮罩 | 聚焦面板内容，忽略背景 | 筛选面板、详情抽屉 |
| **整页 + Hover/Tooltip 浮层** | Frame 名含 `hover`/`悬停`/`解释`/`Tooltip`；截图见主内容 + **叠在右上/控件旁的说明框** | **主内容区 + 根级并列浮层** 均须入库（见 **§0.6**） | `rexy-奖励中心-hover-嗅觉解释` |

### 0.3 弹窗/模态框识别特征（重点）

以下特征出现任意 2 项即可判定为**弹窗**：

- [ ] 有关闭按钮（× 图标、close 按钮）
- [ ] 背景有遮罩层（overlay）或模糊效果
- [ ] Frame 名称包含"Modal"、"Popup"、"Dialog"、"弹窗"
- [ ] 内容居中，四周留白明显
- [ ] 有明确的操作按钮组（确认/取消）
- [ ] 截图显示覆盖在其他内容之上

### 0.4 提取策略决策树

```
获取 URL → get_screenshot + get_metadata(完整 Frame 树，禁止只读前 N 行)
              ↓
         视觉 + 元数据判断类型
              ↓
    ┌─────────┼─────────┬─────────────┬──────────────────┐
    ↓         ↓         ↓             ↓                  ↓
  整页      弹窗     局部组件       状态页        整页+Hover浮层
    ↓         ↓         ↓             ↓                  ↓
 拆分子     聚焦弹窗   直接提取     条件文案      §0.6 根级子树双遍扫描
 模块并行   忽略背景   单一组件                      (主内容+overlay)
```

### 0.5 错误示例与正确做法

| 错误 ❌ | 正确 ✅ |
|--------|--------|
| 拿到 URL 直接提取元素 | 先截图判断类型，再决定策略 |
| 把弹窗背景当作有效元素 | 识别弹窗后，只提取弹窗内容 |
| 对弹窗也做模块拆分 | 弹窗直接整体提取 |
| **只深挖主内容 `3699` 一枝，漏掉根级并列 Tooltip `4409`** | **`get_metadata` 先列齐 Frame 根下所有一级 `type=FRAME` 子节点，逐枝提取** |
| **Tooltip 验收只写 Frame Root `3296`** | **触发图标叶子 Node + 浮层标题/正文叶子 Node 分行入库** |

### 0.6 根级并列浮层 / Tooltip 提取（强制！防遗漏）

> **问题背景**：Hover 态画板常为「整页 + 叠层说明框」。浮层在元数据中常与主内容 **`并列`于 Frame 根下**（非嵌套在资产卡内），且层名常为 `Frame 21472xxxx`，不含 Modal/Tooltip 关键字，易被只扫主内容区的提取逻辑漏掉。

#### 0.6.1 何时启用

满足 **任一** 即必须执行本节（除常规 §一 深度提取外）：

| 条件 | 示例 |
|------|------|
| `01_1` Frame 名含 `hover` / `悬停` / `解释` / `tooltip` / `Tooltip` | `rexy-奖励中心-hover-嗅觉解释` |
| `get_screenshot` 可见主界面 + 独立说明气泡/卡片 | Persona Yield 旁「嗅觉」浮层 |
| `get_metadata` 根节点下存在 **与主内容区并列** 的较小 Frame（常位于画布右侧） | `32401:4409` 与 `32401:3699` 同级 |

#### 0.6.2 强制步骤（每个此类 Frame 必做）

1. **`get_metadata(nodeId=该 Frame 根)`**，读取**完整** XML（超大则写入 `_figma_meta/{nodeId}.txt`，Sub Agent 读全文，**禁止只读前 100 行**）。
2. **列出 Frame 根的直接子节点**（仅第一层 `type=frame` 或 `<frame>`），记入该 Frame 小节头部：

   ```markdown
   **根级子 Frame 清单（Gate）**：
   | # | 子 Frame 名称 | Node ID | 提取状态 |
   |---|---------------|---------|----------|
   | 1 | Frame 2147236841（主内容） | 32401-3699 | ✅ 已提取 |
   | 2 | Frame 2147238105（Tooltip） | 32401-4409 | ✅ 已提取 |
   ```

3. **对每个根级子 Frame 各做一遍** §1.4 叶子提取（含 `TEXT` 标题、正文、`ICON_BUTTON` 触发区）。
4. **关联写清**：`触发元素 Node` → `浮层标题/正文 Node`（同表或表下备注，供 `03`/BDD 双 LINK）。

#### 0.6.3 INVENTORY 命名约定

| 角色 | 后缀示例 | 元素类型 |
|------|----------|----------|
| 触发帮助图标 | `_HELP_ICON_00n` | `ICON_BUTTON` |
| Tooltip 容器（可选） | `_TOOLTIP_ROOT_001` | `TOOLTIP` / `MODAL` |
| Tooltip 标题 | `_TOOLTIP_TITLE_001` | `TEXT` |
| Tooltip 正文 | `_TOOLTIP_BODY_001` | `TEXT` |

#### 0.6.4 反例（领奖中心 Frame 04）

| 遗漏 | Figma 实际 | 应入库 |
|------|------------|--------|
| 只保留 `32401:3296` | 根 Frame | `FRAME_ROOT` ✅ |
| 未入库浮层 | `32401:4409` | `CLAIM_F04_TOOLTIP_ROOT_001` |
| 未入库标题「嗅觉」 | `32401:4415` | `CLAIM_F04_TOOLTIP_TITLE_001` |
| 未入库英文说明 | `32401:4414` | `CLAIM_F04_TOOLTIP_BODY_001` |
| 触发 `？` 已有 | `32401:3880` | `CLAIM_F04_HELP_ICON_003` ✅ |

---

## 一、核心原则

### 1.1 并行提取原则（使用 Sub Agent）
- [ ] 采用**多 sub agent 并行**的方式调用 Figma MCP 工具进行解析和提取
- [ ] **独立上下文**：每个 sub agent 处理独立的节点/状态，避免 token 解析混乱
- [ ] 对于复杂 Frame，由一个 sub agent 先获取 metadata 了解结构，再并行分配多个 sub agent 获取各部分的 design context

### 1.2 完整性原则
- [ ] 必须提取所有交互状态（Default / Hover / Selected / Disabled）
- [ ] **Hover 态画板**：除主内容外，必须扫描 **Frame 根下所有一级子 Frame**，提取并列 Tooltip/Popover（§0.6）
- [ ] 必须标识每个 Text 元素的 `text-transform` 属性
- [ ] 必须标注所有可点击元素（包括 Frame 容器）

### 1.3 类型优先原则
- [ ] **第一步必须调用 `get_screenshot` 判断页面类型**
- [ ] 根据页面类型选择合适的提取策略
- [ ] 弹窗类型必须聚焦弹窗本身，忽略背景

### 1.4 容器子元素提取深度要求（新增！强制！）

**问题背景**：
在过往执行中，发现对于 Alert/Card/Modal 等容器类元素，提取时只记录容器 Frame ID，未深入到内部具体 Text/Button 子元素，导致 BDD 测试用例的 Figma Link 指向容器而非具体元素。

**提取深度要求**（强制！）：

| 容器类型 | 错误示例（❌ 容器 Frame ID） | 正确示例（✅ 内部子元素 ID） | 验证方法 |
|---------|------------------------|------------------------|----------|
| Alert 横幅 | `32401:17914`（Alert Frame） | `32401:18326`（内部 Text 元素） | 打开 Link 高亮具体文本 |
| Card 卡片 | `32401:18360`（Card Frame） | `32401:18361`（内部 Text Label） | 打开 Link 高亮 Label 文本 |
| Modal 弹窗 | `32401:6728`（Modal Frame） | `32401:6729`（内部 Heading） | 打开 Link 高亮标题 |
| Badge 状态 | `32401:1244`（Badge Frame） | `32401:1245`（内部 Text） | 打开 Link 高亮状态文本 |

**执行规则**：
1. 对 Alert/Card/Modal/Badge 等容器，**必须提取内部子元素的 Node ID**
2. 容器本身的 Node ID 仅用于页面结构引用，不能作为元素的 Node ID
3. 验证方法：提取完成后，随机打开 5 个 Figma Link，确认高亮的是具体元素而非容器

**错误示例与正确做法**：

| 错误 ❌ | 正确 ✅ |
|--------|--------|
| 记录 Alert 容器的 Node ID `32401:17914` | 记录 Alert 内部 Text 的 Node ID `32401:18326` |
| 记录 Card 容器的 Node ID `32401:18360` | 记录 Card 内部 Label/Value 的 Node ID |
| 记录 Modal 容器的 Node ID `32401:6728` | 记录 Modal 内部 Heading/Text/Button 的 Node ID |
| 记录 Badge 容器的 Node ID | 记录 Badge 内部状态文本的 Node ID |
| 打开 Link 后显示整个容器高亮 | 打开 Link 后显示具体文本/按钮高亮 |

---

## 二、元素类型识别规则

### 2.1 Figma 实际类型 → 提取标记映射

| Figma 实际类型 | 提取时标记为 | 说明 | 示例 |
|---------------|-------------|------|------|
| `Frame` (带 onClick 交互) | **按钮** | 整个卡片/容器可点击 | 套餐卡片、Persona 卡片 |
| `Button` 组件 | **按钮** | 标准 Button 组件 | Submit 按钮、Login 按钮 |
| `Text` (在可点击 Frame 内) | **文案** + 标注父容器 | 需注明所属可点击容器 | 卡片内的标题文本 |
| `Instance` (组件实例) | **追溯主组件** | 获取完整交互信息 | Design System 组件实例 |
| `Group` (带交互) | **按钮/容器** | 根据交互行为判断 | 图标按钮、链接组 |

### 2.2 元素分组识别规则

**重要**：识别并标注属于同一逻辑组的元素，常见分组模式：

| 分组模式 | 组成元素 | 标注方式 |
|---------|---------|---------|
| **Label + Value + Action** | 标签 Text + 值 Text + 操作图标 | 分组列写组名，作用列写 标签/Label、值/Value、操作/Action |
| **Label + Value** | 标签 Text + 值 Text | 分组列写组名，作用列写 标签/Label、值/Value |
| **Card 容器组** | Frame 容器 + 内部 Text + 内部 Button | 分组列写 "XX 卡片"，作用列写具体角色 |
| **Badge 组** | 多个并列的 Badge 实例 | 分组列写 "XX Badge 组"，作用列写 Badge 名称 |

**表格列定义**：
- **元素类型**：Frame / Text / Button / Instance 等
- **分组**：逻辑组名称（如 "Transaction ID"、"Campaign 信息"）
- **作用**：元素在组内的角色（标签/Label、值/Value、操作/Action、容器/Container 等）

示例：
```markdown
| 元素类型 | 分组 | Node ID | 文案 | 作用 |
|----------|------|---------|------|------|
| Text | Transaction ID | 29998:1151 | "Transaction ID" | 标签/Label |
| Text | Transaction ID | 29998:1152 | "0x09c0d8...e89827" | 值/Value |
| Frame | Transaction ID | 29998:1154 | ArrowSquareOut | 操作/Action |
| Text | Campaign | 29755:105121 | "Campaign" | 标签/Label |
| Text | Campaign | 29755:105122 | "DUNE · Trial Plan" | 值/Value |
```

### 2.3 可点击元素识别清单

以下情况必须标记为 `✅ 可点击`：

| 识别特征 | 判断方法 | 标记示例 |
|---------|---------|---------|
| Frame 有 onClick 事件 | 查看 Interaction 面板 | `| Frame | 套餐卡片 | XXX:XXX | 可点击 ✅ |` |
| 元素有 Hover 状态 | 查看 Variants / Hover 变体 | `| Frame | 按钮容器 | XXX:XXX | 带 hover 状态 ✅ |` |
| 整个卡片作为选择器 | 查看设计意图 | `| Frame | Persona 卡片 | XXX:XXX | 可选择 ✅ |` |
| 导航链接 Text | 查看跳转链接 | `| Text | 导航链接 | XXX:XXX | 可点击 ✅ |` |

---

## 三、text-transform 强制检查规则

### 3.1 检查清单

对**每一个 Text 元素**必须检查以下属性：

| 检查项 | 检查方法 | 标识要求 |
|-------|---------|---------|
| `text-transform` 属性 | 查看 Figma Design 面板 / `get_design_context` | 必须标注 `uppercase` / `lowercase` / `capitalize` / `none` |
| **实际显示文案（全文）** | `get_design_context` 或视觉 | 写入 `02`「文案(实际显示)」列，**禁止**长期 `supporting text` / `Text` 占位 |
| **大小写与标点** | 与 layer 原文逐字对比 | 句首大小写、句末 `.`、货币码 `USDC` 等均须一致 |
| className 提示 | 查看代码参考 | 有 `uppercase` 类则必须全大写 |

**Step 2 出口**：凡 `03`/BDD 会出现引号断言的 `ERR_MSG` / `TOOLTIP_BODY` / 按钮固定文案，在 `02` 中必须有**非占位**的「文案(实际显示)」；否则 Step 3 **不得**开工。

### 3.2 常见遗漏场景

| 元素类型 | 常见错误 | 正确做法 |
|---------|---------|---------|
| 套餐名称 | "Trial" → 实际显示 "TRIAL" | 检查 text-transform，断言用 `"TRIAL"` |
| 推荐标签 | "Recommended" → 实际显示 "RECOMMENDED" | 检查 text-transform，断言用 `"RECOMMENDED"` |
| 按钮文案 | "submit" → 实际显示 "SUBMIT" | 检查 text-transform，断言用 `"SUBMIT"` |
| 状态标签 | "active" → 实际显示 "ACTIVE" | 检查 text-transform，断言用 `"ACTIVE"` |

### 3.3 表格标识格式

```markdown
| 元素名称 | Node ID | 文案/说明 | text-transform |
|---------|---------|----------|----------------|
| Trial 套餐名称 | 29755:55354 | "TRIAL" | `uppercase` |
| Recommended 标签 | 29755:55425 | "RECOMMENDED" | `uppercase` |
| 确认按钮 | 30500:2187 | "SUBMIT" | `uppercase` |
```

---

## 四、交互状态提取规则

### 4.1 必须提取的状态

| 状态类型 | 说明 | 提取要求 |
|---------|------|---------|
| **Default** | 默认状态 | 必须提取 |
| **Hover** | 悬停状态 | 必须提取（如有） |
| **Selected/Active** | 选中状态 | 必须提取（如有） |
| **Disabled** | 禁用状态 | 必须提取（如有） |
| **Focus** | 聚焦状态 | 输入框必须提取 |

### 4.2 状态提取示例

```markdown
### 套餐选择 - Default (Node ID: 29755-49193)
| 元素类型 | 元素名称 | Node ID | 文案/说明 | 可点击 |
|---------|---------|---------|----------|--------|
| Frame | Trial 套餐卡片 | 待补充 | 默认状态 | ✅ |

### 套餐选择 - Selected (Node ID: 29755-74123)
| 元素类型 | 元素名称 | Node ID | 文案/说明 | 可点击 |
|---------|---------|---------|----------|--------|
| Frame | Trial 套餐卡片 | 待补充 | 选中状态（高亮） | ✅ |
| Text | 确认文案 | 29755:80264 | "Approved" | - |
| Button | Continue 按钮 | 待补充 | 进入下一步 | ✅ |
```

---

## 五、动态元素提取规则

### 5.1 条件显示元素

以下元素需要特别标注：

| 元素类型 | 显示条件 | 标注方式 |
|---------|---------|---------|
| 选中后显示的按钮 | 用户选择套餐后 | `# 条件显示：选中套餐后可见` |
| 验证错误提示 | 表单提交失败后 | `# 条件显示：校验失败时显示` |
| Loading 状态 | 请求处理中 | `# 条件显示：loading 状态` |
| 空状态文案 | 无数据时 | `# 条件显示：空状态` |

### 5.2 提取方法

1. **识别所有状态**：查看 Figma Variants 和 Component Properties
2. **分别提取**：每个状态单独一个表格
3. **关联说明**：在备注中说明状态切换条件

---

## 六、提取结果验证清单

### 6.1 完整性检查

在提取完成后，主 agent 必须汇总所有 sub agent 的结果并回答以下问题：

- [ ] 所有 sub agent 的任务都已完成并汇总？
- [ ] 所有可点击元素都已标注 `✅ 可点击`？
- [ ] 所有 Text 元素都检查了 `text-transform` 属性？
- [ ] 所有交互状态（Hover/Selected/Disabled）都已提取？
- [ ] 动态显示的元素都标注了显示条件？
- [ ] 所有 Node ID 都能正确拼接到 Figma URL 访问？
- [ ] **容器子元素验证（新增！强制！）**：
  - [ ] Alert 容器是否已提取内部 Text 元素的 Node ID？
  - [ ] Card 容器是否已提取内部 Label/Value 元素的 Node ID？
  - [ ] Modal 容器是否已提取内部 Heading/Text/Button 元素的 Node ID？
  - [ ] Badge 容器是否已提取内部状态文本的 Node ID？
- [ ] **Figma Link 验证（新增！强制！）**：
  - [ ] 随机抽取 5 个 Link 打开验证，确认高亮具体元素而非容器？

### 6.2 常见遗漏检查

| 遗漏类型 | 检查方法 | 补救措施 |
|---------|---------|---------|
| **根级并列 Tooltip/浮层** | `get_metadata` 根下一级子 Frame 数 = 小节「根级子 Frame 清单」行数；截图有气泡则表内必有 `TOOLTIP_*` 行 | 对漏掉的子 Frame 补扫 §0.6 + §1.4 |
| **只读 metadata 前 100 行** | 浮层 Node 常在 XML 末尾 | 读完整文件或 `_figma_meta/*.txt` |
| **验收用例仅 Frame Root** | `03` 步骤 Node 列不应全部为 Frame 根 ID | 改为触发/标题/正文叶子 Node |
| 套餐卡片 Frame | 检查是否有可点击容器 | 手动补充 Node ID |
| Continue 按钮 | 检查 Selected 状态 Frame | 查看选中状态截图 |
| 价格文案 | 检查所有价格显示 | 对比 Figma 实际显示 |
| Quest 数量/周期 | 检查卡片详情 | 补充缺失文案 Node ID |

---

## 七、BDD 映射使用规则

### 7.1 元素名称使用

| 规则 | 错误 ❌ | 正确 ✅ |
|------|--------|--------|
| 使用具体文案 | "分析按钮" | `"Match My Project"按钮` |
| 使用实际显示 | "Trial" | `"TRIAL"` (uppercase) |
| 完整描述 | "卡片" | `Trial 套餐卡片` |

### 7.2 设计参考 LINK 规则

| 规则 | 说明 |
|------|------|
| **多元素多 LINK** | 场景中有几个关键元素，就有几个 LINK |
| **LINK 顺序** | 按操作顺序排列：先操作元素 → 后结果元素 |
| **URL 完整** | 必须是完整格式：`https://www.figma.com/design/:fileKey?node-id=:NodeID` |

```gherkin
# 正确示例 ✅
场景：OB-021 - 三档套餐展示
  假如 用户查看套餐选择页面
  当 页面加载完成
  那么 应该显示 "TRIAL" 套餐
  而且 应该显示 "RECOMMENDED" 推荐标签
  # 设计参考 LINK: https://www.figma.com/design/cdLnaGaisTnutAaEikGCi8?node-id=29755:55354
  # 设计参考 LINK: https://www.figma.com/design/cdLnaGaisTnutAaEikGCi8?node-id=29755:55425
  # PRD 来源：模块 4 - 套餐展示
```

---

## 八、Figma MCP 工具与 Sub Agent 使用指南

### 8.1 Sub Agent 适用场景

| 场景类型 | 使用方式 | 优势 |
|---------|---------|------|
| **多状态并行** | 每个交互状态（Default/Hover/Selected/Disabled）分配一个 sub agent | 同时获取所有状态，减少总耗时 |
| **多模块并行** | 每个 Frame/模块分配一个 sub agent | 大页面可拆分为多个独立任务 |
| **分离任务类型** | 一个 sub agent 获取 metadata，另一个获取 design_context，另一个获取截图 | 任务专业化，结果更精确 |
| **复杂节点探索** | 使用 Explore sub agent 探索节点结构，再分配具体提取任务 | 先理解结构，再高效提取 |

### 8.2 Sub Agent 调用格式

```markdown
1. 主 agent 分析页面结构，识别所有需要提取的节点
2. 为每个独立节点/状态创建 sub agent 任务：
   - subagent_type: "Explore" (用于探索结构)
   - subagent_type: "general-purpose" (用于通用任务)
3. 并行启动多个 sub agent，每个处理不同的 Figma 节点
4. 汇总所有 sub agent 结果，整合为统一的提取表格
```

### 8.3 已知限制

| 限制类型 | 影响 | 解决方案 |
|---------|------|---------|
| 只识别 Text 元素 | Frame 按钮可能遗漏 | 人工补充 Frame 容器 Node ID |
| 不识别交互事件 | 无法判断可点击 | 查看 Figma Interaction 面板 |
| 不提取 Variant 属性 | text-transform 可能漏标 | 人工检查 Design 面板 |
| 不返回动态状态 | Selected/Hover 状态遗漏 | 手动指定状态 Node ID |

### 8.4 推荐工作流（分层并行策略）

```
【步骤 0：页面类型判断】（必须）
1. 调用 get_screenshot 获取截图（maxDimension=1024）
2. 视觉判断：整页 / 弹窗 / 局部组件 / 状态页
3. 根据类型决定提取策略

【阶段 1：结构探索】（须完整 metadata）
4. Sub Agent: get_metadata(Frame 根) → **完整** XML（超大 → `_figma_meta/{nodeId}.txt`）
5. 主 agent 列出 Frame 根下 **所有一级子 Frame**（§0.6「根级子 Frame 清单」）
   - 弹窗：聚焦弹窗子树
   - 整页：主内容 + 侧栏/顶栏等
   - 整页+Hover：主内容 + **并列 Tooltip 浮层**（禁止只扫主内容一枝）

【阶段 2：并行提取】（多个 sub agent 同时执行）
6. 主 agent 分配任务：为每个子模块创建一个 sub agent
   - Sub Agent A: 提取 Frame A 的 design_context
   - Sub Agent B: 提取 Frame B 的 design_context
   - Sub Agent C: 提取 Frame C 的 design_context
   （同时启动 3-5 个，太多会导致资源竞争）

【阶段 3：视觉参考】（可选）
7. Sub Agent N: 获取主 Frame 的 screenshot（maxDimension=2048）

【阶段 4：结果汇总】（主 agent 负责）
8. 整合所有 sub agent 结果为统一表格
9. 验证所有 Node ID 可访问
```

### 8.5 关键注意事项（经验总结）

| 问题 | 原因 | 解决方案 |
|------|------|---------|
| `get_metadata` 返回超大 | 包含大量 SVG vector 装饰元素 | **全文落盘 `_figma_meta/`**；主 Agent 先解析**一级子 Frame 列表**（§0.6），再按子 Frame 分批深入；**禁止只读前 100 行** |
| `get_design_context` 超时 | 复杂页面一次性返回太多 | 按子 Frame 拆分，每个 sub agent 处理一个独立模块 |
| Sub agent 数量过多 | 资源竞争导致效率下降 | 同时启动 3-5 个为宜 |
| 单个 sub agent 超时 | 该节点确实太复杂 | 单独重试该节点，不影响其他已完成结果 |

### 8.6 Sub Agent 任务描述模板

```markdown
【结构探索任务】
任务：get_metadata(Frame 根) 完整结构（§0.6）
- 读**全文**（禁止只读前 100 行）；超大 → `_figma_meta/{nodeId}.txt`
- 输出「根级子 Frame 清单」：一级子 Frame 名称 + Node ID + 是否 Tooltip 浮层

【模块提取任务】（每个一级子 Frame 一次，含并列浮层）
- 叶子 Text/Button/ICON（§1.4）；Tooltip：HELP_ICON + TITLE + BODY
- 禁止验收仅 FRAME_ROOT
返回：INVENTORY 表

【截图任务】
任务：获取 Figma 节点的截图
请调用 get_screenshot 工具，参数：
- fileKey: [文件 key]
- nodeId: [节点 ID]
- maxDimension: 2048（高清，便于查看细节）
```

### 8.7 Sub Agent 任务分配示例

```markdown
任务：提取套餐选择页面的所有元素

主 agent 分配：
├─ Sub Agent 1 (Node ID: 29755-49193)
│   └─ 任务：获取 Default 状态下的所有 UI 元素
├─ Sub Agent 2 (Node ID: 29755-74123)
│   └─ 任务：获取 Selected 状态下的所有 UI 元素
├─ Sub Agent 3 (Node ID: 29755-55354)
│   └─ 任务：获取 Trial 套餐卡片的详细信息
└─ Sub Agent 4 (Node ID: 29755-55425)
    └─ 任务：获取 Recommended 标签的 text-transform 属性
```

### 8.8 何时不宜使用 Sub Agent

| 场景 | 原因 |
|------|------|
| 页面很简单（<5 个元素） | 直接调用工具更快 |
| 只需获取单个节点 | 无需并行 |
| Token 预算紧张 | Sub agent 会增加总 token 消耗 |

---

## 九、模板

### 9.1 提取表格模板

```markdown
### 模块名称 (Node ID: XXXX-XXXX)

| 元素类型 | 分组 | Node ID | 文案 | 作用 | 可点击 | text-transform |
|---------|------|---------|------|------|--------|----------------|
| Frame | XXX | XXX:XXX | - | 容器/Container | - | - |
| Text | XXX | XXX:XXX | "XXX" | 标签/Label | - | `uppercase` |
| Text | XXX | XXX:XXX | "XXX" | 值/Value | - | - |
| Button | XXX | XXX:XXX | "XXX" | 操作/Action | ✅ | - |
```

### 9.2 映射表模板

```markdown
### 测试用例 OB-XXX：用例名称

| UI 元素类型 | 元素名称 | Node ID | 文案/说明 | Figma URL | 测试验证点 |
|------------|---------|---------|----------|-----------|-----------|
| **按钮** | XXX 按钮 | XXX:XXX | "XXX" | [🔗](url) | XXX |
| **文案** | XXX 文案 | XXX:XXX | "XXX" | [🔗](url) | XXX |
```

---

**文档结束**
