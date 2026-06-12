# V2.8.0 Goal页面-V2简化版-重写版

## 更新记录

| 日期 | 变更人 | 变更内容 |
| :--- | :--- | :--- |
| 2026-06-05 | Codex | 基于 `V2.8/Draft/goal页面-v2简化版.md` 的完整逻辑 + `V2.8.0-Goal页面-V2简化版.md` 的已确认决策，按新版 `prd-writer`（流程驱动 + A/B/C cohort）重写。保留 `删除后保留 chat 历史 / review 结论为普通长消息` 两项结论。 |
| 2026-06-05 | Arya | 更新 §4.2 Goal 卡片进度展示：圆环改为横向进度条，补充刻度标签规则（金额类用金额节点，其余用百分比节点）。 |

---

## User Story 概览

| # | User Story | 主要服务 cohort |
| --- | --- | --- |
| 1 | **As a** 已经通过 Onboarding / Plan / Chat 设过 goal 的用户，**I want to** 在 My Goals 里统一看到我所有正在推进的 goal，**So that** 我知道自己现在在推进什么 | A / B / C |
| 2 | **As a** 打开某个 goal 的用户，**I want to** 立刻看懂它的当前进度、Ed 的阶段性反馈和挂载的 tracker，**So that** 我决定要不要去做 review | A / B / C |
| 3 | **As a** 想更新某个 goal 进展的用户，**I want to** 从详情页直接进入 chat review，并在 chat 里收到本次结论，**So that** 我不用再跳一个全屏结果页 | A / B / C |
| 4 | **As a** 不想继续保留某个 goal 的用户，**I want to** 删除 goal 时连同其下 tracker 一起干净删除，**So that** 我能一步清理掉整个目标及其盯盘能力，不留残余 | A / B / C |

---

## 1. 需求背景 & 核心目标

### 1.1 需求背景

- V2.8 版本里，Plan 承接诊断与 `Set this goal`，Desk 承接到点提醒，`My Goals` 需要成为所有 goal 的唯一主场。
- 当前用户设完 goal 以后，状态散落在 chat、Plan report 和 tracker 里，没有统一页面承接“我现在在推进什么”。
- V2.7.2 原方案里包含高光时刻与 Story 全屏，但本次范围收敛后，review 结束后的价值承接改为 **chat 内直接输出文字结论**。
- 这份 PRD 的任务不是增加新的金融判断，而是把 `创建目标 → 查看目标 → review 进展 → 删除或继续推进` 这条链路收口。

### 1.2 核心目标

**数据目标：N/A，理由：本稿是 My Goals 管理与 review 承接页，当前没有独立于上游 Plan / Onboarding 的单独大盘快照目标；上线后的成功主要看 goal 回访和 review 使用。**

- 用户能在 My 下进入 `My Goals`，查看全部 active goal。
- 用户能在 Goal 详情页理解当前进度、Ed 的阶段性反馈与 tracker 关系。
- 用户能从 Goal 详情页发起 review，并在 chat 内收到本次 review 的文字结论。
- 用户能删除 goal，并连同其下所有 tracker 一起删除。
- 用户在 active goal 较少或为空时，能在列表页继续看到可创建的新 goal 痛点场景。

### 1.3 PV 声明（Perceived Value）

- **核心价值**：`My Goals` 让用户不需要记住“Ed 之前让我做什么”，而是随时回来看到“我正在推进什么、进展到哪、下一步是什么”。
- **A — Tech-adjacent High Earners**：当 Plan / Chat 已经帮我拆出若干 goal 后，我需要一个固定页面统一管理，而不是回不同对话里翻历史。
- **B — Independent High-Income Women**：我不想被卖产品，我只想在一个页面里感到“有人持续帮我盯着我的目标有没有在往前走”。
- **C — Independent Earners**：收入和现金流起伏更大，goal 不会一次聊完，我需要一个能反复回来看进度和继续 review 的地方。

### 1.4 NPS 预估

- **验证层级**：Layer 1 PRD 理论模拟；待 UI 出图后可补 `edgen-user-test`
- **预估结果**：A/B/C 整体 +10 ~ +20
- **主要风险点**：
  1. 列表页如果信息密度太轻，用户会觉得“只是把 goal 搬了个地方”
  2. chat review 结论如果不够具体，用户会觉得只是重复聊天
  3. 若与 Plan 的 `Set this goal` 承接口径不一致，用户会困惑“goal 的家到底在哪”

---

## 2. 需求概述

这版简化后的 Goal 页面只做 5 件事：

1. 提供 `My Goals` 列表页，统一承接 active goal。
2. 提供 Goal 详情页，承接进度、tracker 和 Ed 的阶段性反馈。
3. 从详情页发起 chat review，不再进入 Story 全屏。
4. review 结束后由 Ed 在 chat 内直接给出文字结论。
5. 支持删除 goal（连同其下 tracker / signal / 报告一起删除），并明确 chat 历史如何保留。

**本 PRD 明确不包含**：

- 高光时刻
- Story 全屏回顾页
- Goal 暂停 / 归档 / 恢复 active
- 列表页 / 详情页的编辑入口
- Goal 完成庆祝弹窗
- 最近活动流

---

## 3. 用户分群（Cohorts）

| Cohort | 一句画像 | 本期是否覆盖 | 为什么需要 My Goals |
| --- | --- | --- | --- |
| **A — Tech-adjacent High Earners** | 用 AI，但不想自己维护复杂理财上下文 | ✅ | 需要一个固定页面承接多个被创建出来的 goal |
| **B — Independent High-Income Women** | 高收入、有生活要求、不想被 sell | ✅（主测） | 需要一个非推销式的“被持续陪着推进”的地方 |
| **C — Independent Earners** | freelancer / creator / consultant，收入不稳 | ✅ | 需要反复 review 目标进展，而不是一次性设完就消失 |

> D / later 人群本期不单独展开。

---

## 4. 需求详情

### 4.1 流程总览

| 流程 | 页面/状态 | 说明 |
| --- | --- | --- |
| 流程一 | My Goals 列表页 | 统一承接 active goal + 推荐创建 |
| 流程二 | Goal 详情页 | 展示进度、陪伴反馈、tracker 列表 |
| 流程三 | Chat review 数据收集 | 从详情页 CTA 进入 chat，收集动作确认与 portfolio |
| 流程四 | Chat 内 review 结论 | review 完成后，Ed 直接在 chat 内发结论长消息 |
| 流程五 | 删除 goal | 从详情页删除，连同其下 tracker 一起删除（连续两次确认） |
### 4.2 流程一：My Goals 列表页

**触发与目标**：用户从 My 页面点击 `My Goals`，进入 goal 主场，查看自己正在推进的全部目标。

**页面结构**：

```text
┌──────────────────────────────────┐
│ ← My Goals                       │
├──────────────────────────────────┤
│ 和 Ed 在一起 128 天               │
│ ─────────────────────────────    │
│   5         12         2         │
│ 创建的 goal  进行中 tracker  进行中 goal │
├──────────────────────────────────┤
│ Active 区（按创建时间倒序）       │
│  ┌──────────────────────────┐    │
│  │ 🖼️ Goal A 卡片            │    │
│  └──────────────────────────┘    │
│                                  │
│  💡 还可以让 Ed 帮你...           │
│  ┌──────────────────────────┐    │
│  │ 推荐卡片 1               │    │
│  └──────────────────────────┘    │
└──────────────────────────────────┘
```

**顶部统计模块**：

| 字段 | 计算口径 |
| --- | --- |
| 陪伴时长 | 从用户第一个 goal 创建日到今天的天数（含当天，首日 = Day 1） |
| 创建的 goal | 用户历史创建过的所有 goal 数量（包含已删除、active） |
| 进行中 tracker | 当前所有 `status = active` 的 tracker 数量（含挂 goal 与不挂 goal） |
| 进行中 goal | 当前 `status = active` 的 goal 数量 |

**Goal 卡片字段**：

| 字段 | 说明 |
| --- | --- |
| 卡片配图 | 按 goal 主题匹配的预制图 |
| Goal 一句话标题 | 沿用创建时标题 |
| 整体进度 | 横向进度条 + 当前进度百分比数字，进度条下方带刻度标签 |
| 关键指标当前值 / 目标值 | 仅金额或收益率类 goal 展示 |
| 时间字段 | 按 goal 状态 + deadline 规则展示 |

**关键指标展示规则**：

| Goal 进度计算类型 | 卡片展示 |
| --- | --- |
| 单指标驱动 + 指标为金额或收益率类 | 横向进度条 + 当前值 / 目标值；进度条下方刻度标签用金额节点（如 $50K / $100K / $150K / $200K） |
| 多指标加权 | 横向进度条 + 整体百分比；进度条下方刻度标签用百分比节点（20% / 40% / 60% / 80%） |
| 单指标驱动但指标非金额/收益率类 | 横向进度条 + 整体百分比；进度条下方刻度标签用百分比节点（20% / 40% / 60% / 80%） |

**时间字段规则**：

| 场景 | 文案 |
| --- | --- |
| Active，有 deadline，未超时 | `X months left` / `X days left`（< 30 天切 days）|
| Active，有 deadline，已超时 | `X days past target · Still on it` / `X months past target · Still on it`（≥ 30 天切 months）|
| Active，无 deadline | `Started X months ago` / `Started X days ago`（< 30 天切 days）|

**单位切换阈值**：≥ 30 天用 months（向下取整），< 30 天用 days。"past target" 同此规则。

**Goal 卡片配图**

- **预制图库**：UI 团队提供每个主题维度 1 张固定预制图，全用户共用
- **匹配时机**：goal 创建成功时由后端调用 AI 判断主题维度，匹配不到用兜底

- **主题维度池**

| 维度 | 适用主题示例 |
| --- | --- |
| 投资收益增长 | 跑赢 SPY、追求年化 X%、提升组合收益率 |
| 投资组合监控 / 健康 | 组合体检、再平衡、降低风险敞口 |
| 存钱 | 攒首付、应急金、存下 X 元 |
| 买房 | 购房目标 |
| 买车 | 购车目标 |
| 买东西（其他大件） | 除买房买车以外的消费类目标 |
| 税务 | 节税、税务规划 |
| 兜底 | 无法归类到上述任一维度时使用 |


**推荐 Goal 模块**：

| 场景 | 触发条件 | 推荐模块位置 |
| --- | --- | --- |
| 用户有 1–3 个 active goal | `active_count <= 3` | Active 区下方 |
| 用户有至少 4 个 active goal | `active_count > 3` | 不展示 |
| 用户无任何 active goal | `active_count = 0` | 空状态引导文案下方 |

**推荐数据源**：

- 沿用 Goal 驱动 Onboarding 里的最开始询问的goal的方向

**交互与规则**：
- 点击推荐卡片 → 跳 chat，由 Ed 承接 goal 创建

### 4.3 流程二：Goal 详情页

**触发与目标**：用户点击某个 goal 卡片，进入详情页，理解当前目标的进度、陪伴状态和 review 入口。

**页面结构**：

```text
┌──────────────────────────────────┐
│ ←                          ⋯     │
│                                  │
│ Buy a place in SF                │
│ $124K of $200K            62%    │
│ ━━━━━━━━━━━━━━━━━━━━━━━━━━━━     │
├──────────────────────────────────┤
│ We walk through together         │
│ Created on May 12, 2026 · Day 21 │
│                                  │
│ "你的进度看起来很稳，我们继续"     │
│                                  │
│ "上次我建议你每月定投 $500，最近    │
│  还在按这个节奏走吗？"             │
│                                  │
│ [ 跟 Ed 聊聊 → ]                  │
├──────────────────────────────────┤
│ Trackers                         │
│ ┌──────────────────────────┐    │
│ │ 📊 Rank Movement          │    │
│ └──────────────────────────┘    │
└──────────────────────────────────┘
```

**顶部：标题 + 进度**：

| 区块 | 说明 |
| --- | --- |
| 返回按钮 | 返回 My Goals 列表页 |
| 三点菜单 | 仅 1 个操作：删除 |
| 标题 | Goal 一句话标题 |
| 进度区 | 与列表卡片一致：左侧关键指标 / 右侧整体百分比 / 进度条 |

**We walk through together**：

#### 4.3.1 模块构成

1. **陪伴时间** —— Created on YYYY-MM-DD · Day XXX
2. **进度情绪化总结** —— 一句话表达对当前进度的情感判断
3. **进度评价 + 引导追问** —— 一句更具体的评价 + 一个针对性问题
4. **CTA：跟 Ed 聊聊** —— 点击进入 chat 数据收集

#### 4.3.2 陪伴时间字段

| 字段 | 规则 |
| --- | --- |
| Created on | 取 `goal.created_at`，格式 `Created on May 12, 2026` |
| Day XXX | 从 goal 创建当日起算，当天 = Day 1 |

#### 4.3.3 进度情绪化总结

**判断维度**：goal 创建时间 + 当前进度 + 计划完成时间（deadline，可能没有）。

**判断逻辑**：

| 档位 | 判定条件 | 文案池 |
| --- | --- | --- |
| **刚开始** | 创建 ≤ 14 天 |  "才刚开始，慢慢来，我陪你一起走" ，"Day 1 of many。不急，我一直在" ， "每件大事都是从一小步开始的，我们一起" ， "起步的时候最难，幸好我们一起开始" ， "慢慢来，我会一直在这里" | |
| **节奏很好** | 创建 > 14 天，有 deadline，且：已用时间% < 当前进度% × （1 - 15%）<br>（即时间过去得比进度慢，进度跑在前面）| "你的节奏很棒，再保持一下就能达到目标" |
| **节奏稳** | 创建 > 14 天，有 deadline，且：已用时间% ≈ 当前进度%（差距在 ±15% 内）| "稳稳的，按这个走就很好"  |
| **节奏慢** | 创建 > 14 天，有 deadline，且：已用时间% > 当前进度% × （1 + 15%）<br>（即时间过去得快，进度跟不上）| "最近慢了一点，是不是遇到了什么问题可以与ed聊一样" |
| **无 deadline** | 创建 > 14 天，无 deadline | "按你的节奏来，我一直都在"  |
**已用时间% 计算口径**：`(今天 - 创建时间) / (deadline - 创建时间)`，超出 100% 仍按线性外推（此时认定为节奏慢）。
> 文案池后续会再调整，本期先用此版本评审。

#### 4.3.4 进度评价 + 引导追问

**触发条件**：

- goal 创建 > 14 天
- 且 有可引用的具体行动建议（详见"内容来源"）

**内容来源**：从该 goal 下 Ed 给出过的具体行动建议中取最新一条。来源可能是：

- ① tracker signal 中 Ed 的行动建议（如"建议把 NVDA 占比降到 35% 以下"）
- ② tracker 本身定义时携带的固定行动建议（如定投类 tracker 自带"每月定投 $500"建议）

由后端在创建 signal / tracker 时同时存 `actionable_summary` 短描述字段（≤ 20 字），文案中 `{建议}` 占位填这个短描述。

**文案结构**：

```
"{连接词}，上次我建议你 {建议}，{根据进度档位生成的追问}"
```

- **连接词**：每条文案在段首加一个轻过渡词，把本段与上方 §4.3.3 情绪化总结自然衔接，避免读起来像两段断裂的话
- **{建议}**：来自该 goal 下最新一条 `actionable_summary` 短描述

按详情页 §4.3.3 当前进度档位选档（每档 3 条文案池，前端随机 / 轮询展示）。文案池中连接词已写死在每条里，前端直接渲染整句即可。

**档位 1 — 节奏很好**

| # | 文案 |
| --- | --- |
| 1 | "对了，上次我建议你 {建议}，做了吗？想听你说说" |
| 2 | "说起来，上次说的 {建议}，落地得怎么样了？" |
| 3 | "顺便问一句，上次提过 {建议}，最近做得顺吗？跟我聊聊" |

**档位 2 — 节奏稳**

| # | 文案 |
| --- | --- |
| 1 | "对了，上次我建议你 {建议}，最近还在按这个走吗？" |
| 2 | "顺便问下，上次说的 {建议}，这阵子有按节奏做吗？" |
| 3 | "对了，上次提过 {建议}，最近怎么样？跟我说说" |

**档位 3 — 节奏慢**

| # | 文案 |
| --- | --- |
| 1 | "话说，上次我建议你 {建议}，是不是遇到什么了？跟我说说" |
| 2 | "对了，上次提过 {建议}，这阵子卡住了吗？想聊聊吗" |
| 3 | "话说，上次说的 {建议}，没动也没关系，我先听听你怎么想" |

**档位 4 — 无 deadline**

| # | 文案 |
| --- | --- |
| 1 | "对了，上次我建议你 {建议}，最近做了吗？" |
| 2 | "说起来，上次说的 {建议}，这阵子怎么样？" |
| 3 | "对了，上次提过 {建议}，按你自己的节奏来就行，做了告诉我一声" |

**Fallback**：若该 goal 下还没有任何可引用的行动建议（极少见，通常 tracker 创建后会很快产出 signal 或自带建议），则只展示进度情绪化总结，**不出**进度评价 + 引导追问 + CTA（保持 14 天前的态度，安静陪伴）。

**CTA：跟 Ed 聊聊**

- 展示条件：与 `进度评价 + 引导追问` 同步
- 点击行为：进入该 goal 关联 chat，Ed 自动承接该追问并启动 review

**Tracker 列表区**：

| 字段 | 说明 |
| --- | --- |
| Tracker 类型 icon | 按 tracker 类型映射的 icon（由 UI 提供）|
| Tracker 名称 | 一句人话标题，沿用创建时由 AI 实时生成或 Tracker 池兜底匹配的名称 |
| 卡片点击 | 整张卡片点击 → 跳转到 Tracker 详情页（复用 V2.7.1）|

### 4.4 流程三：Chat review 数据收集

**触发与目标**：用户从 Goal 详情页发起 review，Ed 在 chat 内收集这次更新 goal 所需的事实信息。

**整体流程**：

```text
Goal 详情页 CTA「跟 Ed 聊聊」
   ↓
跳转 Chat（该 goal 关联会话）
   ↓
Ed 引用详情页上的追问开口
   ↓
用户回答 → Ed 收集结构化进展数据
   ↓
Ed 判断收集完成
   ↓
进入流程四：chat 内文字结论
```

**收集模式**：

- **由 AI 自主决定问什么**：本文档不预先按 goal 类型枚举问题清单。AI 在用户进入 chat 时，基于该 goal 当期内 Ed 推送过的 signal + 用户当前 portfolio 状态，自主决定要确认哪些事实
- **只收集事实，不做访谈**：只问"做了吗 / 数据是多少"，不问主观感受、不问外部生活/工作变化

**信息范围**：

| 类别 | 问什么 | 形态 |
| --- | --- | --- |
| **动作确认** | 针对本期 Ed 对该 goal 推送过的**建议型 signal**逐条问"这条建议你做了吗"。警示型 / 播报型 signal 不收集，由 AI 在 Story 生成阶段综合 portfolio 对比自行推断 | 选项弹窗（[✓ 做了] / [✗ 还没做] / [想自己说]）+ 可自由输入 |
| **Portfolio 数据** | 让用户提供最新的 portfolio 截图或链接（用于解析持仓变化、计算 metric 进展）| 上传弹窗（图片 / 粘贴链接 / 暂时跳过） |

**第一问承接规则**：

- 用户从 Goal 详情页 CTA 进入 chat 时，Ed 第一问必须复用详情页追问
- 不能重新铺垫一遍背景

**选项弹窗机制**：

| 元素 | 行为 |
| --- | --- |
| `[✓ 做了] / [✗ 还没做]` | 点击后写入 chat 历史并推进下一问 |
| `[想自己说]` | 关闭弹窗，转自由输入 |
| 用户直接打字 | 等同 `[想自己说]` |

**收集结束判定**：

- AI 判断该 goal 当期待确认 signal 已收完，且 portfolio 已上传或明确跳过
- 用户中途主动结束：保留断点，下次继续；本次不生成 review 结论

### 4.5 流程四：Chat 内 review 结论

**触发与目标**：review 收集完成后，Ed 不再跳去全屏 Story，而是在 chat 内直接给出这次 review 的结论。

**触发时机**：

- 仅在本次 review 收集完整结束后触发

**输出结构**：

Ed 的结论消息固定包含 4 段，按以下顺序输出：

1. **本次结论**
   `这次 review 后，你的 goal 还在往前走 / 暂时没有新进展。`
2. **动作回顾**
   明确写出本次已完成与未完成的建议动作
3. **进度更新**
   - 有量化数据：展示 `更新前 → 更新后`
   - 无量化数据：明确写 `本次没有新的可量化数据，所以进度先保持在 {X}%`
4. **下一步建议**
   只给 1 个最值得优先做的动作

**结论示例**：

```text
这次 review 后，你的 goal 还在往前走。

你已经完成了「按月补仓」这一步，但「降低 NVDA 仓位」还没动。

进度从 62% 更新到了 68%。这次上涨主要来自你补充了最新 portfolio 数据，我能确认目标资金又往前推了一段。

下一步先把 NVDA 仓位降到 35% 以下，做完我们再看下一轮。
```

**留存规则**：

- 该结论作为普通 chat 消息永久留存在该会话中
- 不再生成单独的 review 卡片
- 同一个 goal 多次 review，会在 chat 中按时间顺序沉淀多条历史结论

**删除后的历史处理**：

- 删除 goal 后，历史 review 结论消息仍保留在 chat 中
- 若消息里带有 `查看更新后的 Goal` 快捷动作，goal 已删除时该动作失效，并展示弱提示：`该 goal 已删除`

### 4.6 流程五：删除 goal

**触发与目标**：用户在 Goal 详情页删除目标。删除 goal 即连同其下所有 tracker 一起删除，用户无需在「只删 goal」与「连 tracker 一起删」之间做选择。

**入口**：

- Goal 详情页 Header 右上角三点菜单 → `删除 goal`

**二次确认（连续两次弹窗）**：

删除为不可恢复操作，需用户连续确认两次后才执行：

**第一次确认弹窗**：

| 区块 | 内容 |
| --- | --- |
| 标题 | `删除这个 goal？` |
| 正文 | `将同时删除 Ed 替你盯的这 N 个 tracker，操作不可恢复。` |
| 主 CTA | `[删除]` |
| 次 CTA | `[取消]` |
| 关闭 icon | 点击 = 取消操作 |

**第二次确认弹窗**（点 `[删除]` 后弹出）：

| 区块 | 内容 |
| --- | --- |
| 标题 | `确认删除？` |
| 正文 | `goal 及其下 N 个 tracker、相关 signal 历史与报告将被永久删除，无法恢复。` |
| 主 CTA | `[确认删除]` |
| 次 CTA | `[取消]` |
| 关闭 icon | 点击 = 取消操作 |

**删除范围与不可恢复**（两次确认后执行）：

- 删除该 goal 本身
- 删除该 goal 下所有 tracker
- 删除该 goal 与 tracker 相关的 signal 历史
- 删除该 goal 与 tracker 相关的报告
- 硬删，不可恢复
- 保留原 chat 会话与已生成的 review 文字结论（仅让失效的跳转按钮置灰，见 4.5「删除后的历史处理」）

**删除后**：

- 回到 My Goals 列表页
- 该 goal 从列表消失
- 该 goal 下 tracker 从 Tracker Tab 消失
- 顶部统计数字刷新

## 5. 数据对象

### 5.1 Goal 状态枚举

| 状态 | 含义 |
| --- | --- |
| `active` | 正在追踪 |

### 5.2 关键字段

```json
{
  "goal": {
    "goal_id": "<id>",
    "title": "<一句话标题>",
    "status": "active",
    "created_at": "<timestamp>",
    "core_metrics": [],
    "tracker_ids": ["<tracker_id>"],
    "deadline": "<date?>",
    "progress_calc_type": "single_amount | single_return_rate | single_other | weighted_multi",
    "headline_metric": {
      "current_value": "<number>",
      "target_value": "<number>",
      "unit": "USD | percent | other"
    },
    "image_category": "investment_return | portfolio_health | saving | buy_house | buy_car | buy_other | tax | fallback",
    "latest_review_completed_at": "<timestamp?>"
  }
}
```

```json
{
  "review_summary": {
    "review_id": "<id>",
    "goal_id": "<id>",
    "completed_at": "<timestamp>",
    "actionable_signal_count": 0,
    "completed_action_count": 0,
    "portfolio_provided": true,
    "progress_before": 62,
    "progress_after": 68,
    "summary_text": "<chat内最终展示的结论文案>",
    "next_action_summary": "<下一步建议>"
  }
}
```

### 5.3 顶部统计模块取数

| 字段 | 取数口径 |
| --- | --- |
| 陪伴时长 | `today - min(goal.created_at)`；若从未创建过 goal，则改用注册日期 |
| 创建的 goal | 用户历史创建过的 goal 总数 |
| 进行中 tracker | 当前 `tracker.status = active` 的 tracker 总数 |
| 进行中 goal | 当前 `goal.status = active` 的 goal 数量 |

---

## 6. 埋点

| 埋点 | 触发位置 | 维度 |
| --- | --- | --- |
| `my_goals_page_view` | 列表页曝光 | `goal_total, active_count, recommendation_count` |
| `goal_card_click` | 列表页点 goal 卡片 | `goal_id` |
| `goal_detail_page_view` | Goal 详情页曝光 | `goal_id, status` |
| `walk_through_module_shown` | 陪伴模块曝光 | `goal_id, mood_tier, has_suggestion_quote` |
| `walk_through_cta_click` | 点 `跟 Ed 聊聊` | `goal_id, mood_tier` |
| `chat_data_collection_started` | Chat review 开始 | `goal_id, entry_from` |
| `chat_data_collection_completed` | Chat review 收集完成 | `goal_id, has_progress_change, portfolio_provided` |
| `review_summary_shown` | Chat 内结论消息发出 | `goal_id, review_id, progress_changed` |
| `review_back_to_goal_click` | 点 `查看更新后的 Goal` | `goal_id, review_id` |
| `tracker_card_click` | Goal 详情页点 tracker 卡片 | `goal_id, tracker_id, tracker_type` |
| `goal_delete_initiated` | 三点菜单点 `删除 goal` | `goal_id, goal_status, tracker_count` |
| `goal_delete_confirm_step1` | 第一次确认点 `[删除]` | `goal_id, tracker_count` |
| `goal_delete_confirmed` | 第二次确认点 `[确认删除]`，执行删除 | `goal_id, tracker_count_deleted` |
| `goal_delete_cancelled` | 任一确认弹窗点 `[取消]` / 关闭 | `goal_id, cancel_step`（`step1` / `step2`） |

---

## 7. 与上游需求的协同点

| 模块 | 影响 / 依赖 |
| --- | --- |
| V2.7.1 Tracker 定义 | tracker 可挂 goal 也可不挂 goal |
| Plan 页面 | `Set this goal → chat → My Goals` 的承接必须一致 |
| BRD | `My Goals` 是 goal 的唯一主场，本稿必须遵守 |
| Chat 内 goal 创建流程 | 本稿只新增 review 完成后的结论输出规则，不重写创建流程 |
| Tracker Tab | 复用 Tracker 详情页；不挂 goal 的 tracker 继续留在原列表 |

---

## 8. 已确认结论

| # | 事项 | 当前落稿方案 |
| --- | --- | --- |
| 1 | 删除 goal 后 chat 历史如何处理 | 已确认：保留 chat 文本历史，仅让失效跳转按钮置灰 |
| 2 | chat 结论消息的视觉形态 | 已确认：普通长消息 |
