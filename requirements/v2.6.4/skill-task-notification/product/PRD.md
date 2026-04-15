# V2.6.3 Skill任务 + 铃铛通知

> **版本**：0.21（无 Figma）
> **迭代**：V2.6.3
> **日期**：2026-04-03
> **作者**：Arya
> **状态**：Draft

| 版本 | 日期 | 变更人 | 变更内容 |
|------|------|--------|---------|
| 0.5 | 2026-04-03 | Arya | 初稿，基于 ed-work-watch-plan-01-archetype.md |
| 0.6 | 2026-04-03 | Arya | 质检修复：补充 PV 验证方式、基线数据说明、空态描述（Signals/Watching Tab）、F5 LLM 判断逻辑 Prompt 模板、F8 Skill 导出技术流程、Export 权限限制、Android Notification 差异 |
| 0.7 | 2026-04-03 | Arya | 删除 F7 独立 Topic 详情页；Signal 详情页内嵌 Timeline（仅 Topic 类型显示）；F8/F9 重新编号为 F7/F8 |
| 0.8 | 2026-04-03 | Arya | Signals Tab 增加视图切换：按时间（默认）/ 按 Watch Item 分组；移除 Signal 详情页 Timeline（分组视图已提供历史感知）|
| 0.9 | 2026-04-03 | Arya | 撤销 Signals Tab 筛选/分组视图；Signal 详情页加回 Timeline，展示该 Watch Item 的 Signal 历史 |
| 0.10 | 2026-04-03 | Arya | §3 全面重组：先讲来源（主动 Offer/被动接收），再讲页面（Chat → 铃铛）；删除旧 §3.3/§3.4 重复内容；§3.9 设备差异补充完整；Figma 对照表更新为新 F1-F8 编号 |
| 0.11 | 2026-04-03 | Arya | Chat 初始页 Offer 文案去掉 Depth 差异化（统一一份文案）；删除推送频率控制（按 Depth）模块；§1.2 目标调整为统一上限 ≤8 条 |
| 0.12 | 2026-04-03 | Arya | 信号触发改为铃铛红点，无 Push Notification；删除所有 Push Notification 相关内容（漏斗、Kill 条件、负向指标、Q2、设备差异行） |
| 0.13 | 2026-04-03 | Arya | Signal 详情页结构调整：Ed's Take → 涉及资产（持仓/关注在前）→ 关联新闻 → Timeline，删除净组合影响模块；新增 Watch Item 定义说明（Topic/Theme/Asset 三类型及示例） |
| 0.14 | 2026-04-03 | Arya | 修正 Watch Item 定义：Item = 监控维度(Topic/Theme/Asset) × 具体触发条件，同一维度下可有多个 Item；补充示例（半导体板块多个不同触发条件的 Item） |
| 0.15 | 2026-04-03 | Arya | 术语统一：明确 Watch Type = Topic/Theme/Asset，Watch Item = Watch Type + 触发条件；§3.2.2 Ed Offer 内容描述改为「Watch Type + 具体触发条件」 |
| 0.16 | 2026-04-03 | Arya | 「持仓影响」→「涉及资产」：Signal 详情页展示的是该 Signal 关联的所有资产，只是优先展示持仓/关注的；§2/§3.6出口/§4.1 埋点 三处统一 |
| 0.17 | 2026-04-03 | Arya | Investment Style 对触发条件影响表：合并触发条件与说明列，以 Topic「X 公司财报」为例具体化每种 Style 的侧重触发条件 |
| 0.18 | 2026-04-03 | Arya | §3.2.2 Ed Offer 内容改为「监控维度 + 具体触发条件」（非 Watch Type）；示例表同步更新为三列（监控维度/具体触发条件/示例文案） |
| 0.19 | 2026-04-03 | Arya | §3.3 Ed 自动生成内容表格：Item 名称增加说明「对应 Signal Card 信号标题主体」，增加第四列「对应 Signal Card 字段」 |
| 0.20 | 2026-04-03 | Arya | §3.4.2 Watching Tab ⋯ 菜单：删除 Mute 和 Adjust，仅保留 Stop 和 Delete |
| 0.21 | 2026-04-03 | Arya | §3.8 Skill 导出标记为待确认：待 Rick 确认具体实现方式 |

---

## 1. 需求背景 & 核心目标

### 1.1 背景

当前 Edgen 产品中，Chat 是用户问 → Ed 答的单次交互模式，Ed 的主动分析能力无法持续体现。用户无法感知"Ed 在后台持续为我工作"。

铃铛是 **Ed 向用户汇报工作的地方**——包含两个维度：
- **Work For You**：Ed 主动替用户干活（跑分析、做筛选、找机会、写报告），基于用户 Investment Style 主动产出
- **Watch For You**：Ed 持续帮用户盯着，监控关心的事，检测到对用户钱有影响的信号时主动告知

### 1.2 核心目标

> ⚠️ 当前基线数据待接入埋点系统后从 Analytics 获取，预计上线前 2 周补录实际值。

| 指标 | 当前基线 | 目标 | 时间窗口 |
|------|---------|------|---------|
| 铃铛页面 DAU 打开率 | ⏳待埋点系统补录（上古版本基线供参考：铃铛入口点击率 <5%）| +30%（相对基线提升 30pp） | 上线后 30 天 |
| Ed 主动 Offer Watch 接受率 | ⏳待埋点系统补录 | >40% | 上线后 14 天 |
| 每日 Signal 触发条数（平均）| ⏳待埋点系统补录 | ≤8 条 | 上线后 7 天 |

**负向指标监控**：

| 指标 | 警戒值 | 说明 |
|------|-------|------|
| 铃铛 3 日不打开率 | >50% | 需触发自动降频 |

**影响路径**：

铃铛红点出现 → 用户点击进入铃铛 → Ed's Take 阅读 → 深度参与（Chat/Share/Export）→ 付费转化 ↑

### 1.3 PV 声明

| 用户类型 | 为什么用 / 付钱 |
|---------|---------------|
| **Simple 用户**（A_Casual + B_Curious，38%）| "Ed 每天帮我盯着持仓，有动静马上告诉我。不用天天刷行情，省心。" |
| **Balanced 用户**（C_Informed + D_Engaged，30%）| "Ed 知道我关注什么 AI、清洁能源，自动追踪信号。比自己盯盘有效率。" |
| **Pro 用户**（E_Sophisticated + F_Expert，32%）| "Ed 的主动监控覆盖 P1-P8 全部维度，量化信号触发阈值可调。比任何终端的 Alert 都智能。" |

**验证方式**：
- **消失测试（A/B）**：铃铛功能灰度 50% 用户，7 天后对比铃铛 DAU 打开率和整体留存率
- **Engagement Ratio**：Signal 点击率（点击 / 送达）≥ 15% 为健康
- **Watch 接受率**：`chat_ed_offer_accept` / `chat_ed_offer_view` > 40%

### 1.4 NPS 预估

> 数据来源：AI 模拟（Layer 1）

- **Detractors（0-6）**：预估 15%。主要痛点：铃铛红点信号与用户实际持仓不相关。
- **Passives（7-8）**：预估 40%。认可 Ed 主动提醒的概念，但需要看到真实的收益信号才愿推荐。
- **Promoters（9-10）**：预估 45%。"我的私人投资助理"定位清晰，Signal + Watch 组合满足"持续有人帮我管钱"的核心诉求。

**预估 NPS = +30**（行业 Fintech App 平均 +20~+35）

### 1.5 Kill 条件

| 信号 | 阈值 | 观察窗口 | 触发动作 |
|------|------|---------|---------|
| 铃铛 3 日不打开率 | > 60% | 上线后 14 天 | 暂停非持仓 Signal 推送，改为每日摘要 |

---

## 2. 需求概述

铃铛是 Ed 的主动工作台，包含**两种 Watch Item 来源**和**两个页面**：

**Watch Item 的两种来源**：
- **主动 Offer**：Ed 主动推荐监控（Chat 初始状态页 / Chat 中追问），用户确认后开始监控
- **被动接收**：用户在 Chat 内直接提出「帮我盯着 XXX」，Ed 自动生成监控任务

**铃铛两个页面**：
- **Signals Tab**：Ed 发现的信号流，每条 Signal 自带 Ed's Note 摘要
- **Watching Tab**：Ed 在帮用户盯的所有 Items，用户可管理（Stop / Mute / Adjust）

**核心交互**：
- Watch Item 创建后，Ed 按触发条件持续监控
- 信号触发时铃铛图标出现红点，用户点击进入 Signal 详情页
- Signal 详情页展示 Ed's Take + 涉及资产（优先展示持仓/关注）+ 关联新闻 + Timeline（该 Item 的 Signal 历史）
- 用户可在 Signal 详情页 Chat/Share/Export

---

## 3. 需求详情

### 3.1 Watch Item 的两种来源

Ed 监控的每一个 Item 有两种产生方式：

**什么是 Watch Item？**

- **Watch Type** = Topic / Theme / Asset（三类分类）
- **Watch Item** = Watch Type + 具体触发条件（具体实例）

同一个 Watch Type 下，可以存在多个 Item（每个 Item 对应一个具体的触发条件）。

| Watch Type | 定义 | 示例 |
|------|------|------|
| **Topic** | 持续有讨论度的事件/话题 | 「中东局势」「美联储加息」 |
| **Theme** | 板块/赛道分类 | 「清洁能源」「半导体」 |
| **Asset** | 具体资产（股票/币/ETF）| 「NVDA」「BTC」 |

**Watch Item 示例（同一个 Theme 下的多个 Item）**：

| Watch Type | Watch Item 示例（具体触发条件）|
|---------|------------------------------|
| 半导体（Theme）| 板块内有标的 Momentum 评分进入 Top 20% |
| 半导体（Theme）| 板块整体走势相对 SPY 偏离 >3% |
| 半导体（Theme）| 板块内有标的单日涨跌 >5% |
| 中东局势（Topic）| 油价变动 >2% |
| 中东局势（Topic）| 距美联储会议 ≤3 天 |

#### 主动 Offer（Ed 主动推荐）

Ed 主动向用户提出监控建议，用户确认后才开始监控。

**两个入口**：
- Chat 初始状态页推荐卡片：用户刚完成 Onboarding，Ed 推荐一个监控任务
- Chat 中追问：用户问完某个问题后，Ed 在回答末尾追问是否要监控相关标的

**特点**：
- 所有用户共享同一套监控维度（Topic/Theme/Asset 各维度的 P0/P1 触发条件）
- 触发条件根据用户 Investment Style 做判断（§3.2.1 详述）
- 文案根据用户 Depth 做差异化（Simple/Balanced/Pro）

#### 被动接收（用户直接提出）

用户在 Chat 内直接说「帮我盯着 XXX」，Ed 自动生成监控任务。

**特点**：
- 不受监控维度限制，用户说什么 Ed 就盯什么
- Ed 自动分析该内容的相关性、触发条件、关联资产
- 生成后等同主动 Offer 创建的 Watch Item，后续推送逻辑一致

---

### 3.2 主动 Offer

#### 3.2.1 监控维度与触发条件（所有用户共享）

> 主动 Offer 的监控维度对所有用户一致，但 Investment Style 决定哪些条件会触发推送。

**Topic（持续有讨论度的话题）**

| 优先级 | 监控维度 | 触发条件 |
|-------|---------|---------|
| **P0** | 📰 事件进展 | 事件本身有没有新动态（升级、降级、声明） |
| **P0** | 💰 关联资产影响 | 该 Topic 导致持仓中任一资产价格变动 >2% |
| **P1** | 📊 宏观指标关联 | Brent 油价突破 $90 / 跌破 $70；Fed funds rate ±25bp；USD 指数变动 >1% |
| **P1** | ⏰ 催化剂时间点 | 距关键日期（美联储会议、OPEC 会议等）≤3 天时触发提醒 |

**Theme（常规板块/赛道分类）**

| 优先级 | 监控维度 | 触发条件 | 合并规则 |
|-------|---------|---------|---------|
| **P0** | 📈 板块整体走势 | 板块 ETF 相对大盘（SPY）偏离 >3% 单日 | 不合并，单独推送 |
| **P0** | 🏆 板块内排名变化 | 任一板块内标的在任一评分维度进入/退出 Top 20% 或 Bottom 20% | 同一板块 ≥3 个 Asset 在**同一天**触发同维度 → 合并为1条推送 |
| **P1** | 🚀 板块内异常信号 | 板块内任一标的单日涨跌 >10%（币）或 >5%（股）；突破 52 周新高/新低；成交量 >5 倍均量 | 同一板块 ≥2 个标的同日触发 → 合并为1条 |
| **P1** | 📋 新进入标的 | 板块内新增 IPO；融资金额 >$100M 的新融资事件；新增代币在主流交易所上线 | 不合并，独立推送 |
| **P1** | 📰 板块催化剂 | 官方政策文件发布；板块级并购 >$500M 公告；FDA/监管机构重大审批结果 | 不合并，独立推送 |

**Asset（单一资产）**

| 优先级 | 监控维度 | 触发条件 |
|-------|---------|---------|
| **P0** | 📊 评级变化 | Edgen Score 在任一维度变化 >X%（具体阈值待定） |
| **P0** | 🔔 技术信号变化 | 技术分析引擎发出 buy/sell 信号（均线交叉、MACD 金叉/死叉确认、RSI 突破 70/30）|
| **P0** | 📅 事件日历 | 距财报发布 ≤1 天；除息日前 3 天；股东大会前 1 天 |
| **P0** | 💵 价格提醒 | 价格触及用户设定值 ±2% 范围 |
| **P1** | 📰 新闻事件 | EPS 实际 vs consensus 偏差 >5%；Form 8-K 披露重大事件；高管变动；SEC/监管重大调查 |
| **P1** | 💸 分红/回购变化 | dividend announcement；payout ratio 变动 >10ppt；buyback announcement >$500M |
| **P1** | 📉 异常成交量 | 单日成交 >3σ vs 30 日均量 |

**Investment Style 对触发条件的影响**：

同一触发条件，根据用户 Investment Style 侧重不同维度或触发额外条件。以 Topic「X 公司财报」为例：

| Investment Style | 侧重 / 额外触发的触发条件 | 示例说明 |
|-----------------|--------------------------|---------|
| **Income** | 分红削减 / FCF 变化 / payout ratio 变动 | 「X 公司分红削减 12%」→ Income 用户优先收到推送 |
| **Growth** | 营收增速拐点 / TAM 扩张信号 / Guidance 上调 | 「X 公司 Q2 营收增速从 15% 降至 3%」→ Growth 用户重点推送 |
| **Value** | PE 收敛信号 / 估值回归催化剂 | 「X 公司 PE 跌至历史低位 vs 同行低估 30%」→ Value 用户重点推送 |
| **Quality** | ROIC 下降 / 利润率收缩 / 护城河松动 | 「X 公司 ROIC 连续两季下降，护城河评分松动」→ Quality 用户重点推送 |
| **Momentum** | 量价异常 / 动量反转信号 | 「X 公司股价突破 200 日均线，成交量放大 3 倍」→ Momentum 用户重点推送 |

#### 3.2.2 Chat 初始状态页推荐卡片（F1）

**触发条件**：用户完成 Onboarding 后进入 Chat 初始状态页。

**页面元素**：

| 元素 | 内容 / 文案 | 说明 |
|------|-----------|------|
| Ed Offer 区域标题 | `Ed 可以帮你盯着这件事 👀` | 核心展示区 |
| Ed Offer 内容 | `{监控维度} + {具体触发条件}` | 一条 Offer |
| 行动按钮 1 | `[✅ 开始盯着]` | 接受 Offer |
| 行动按钮 2 | `[🔄 换一换]` | 换另一条符合 Style 的 Offer |
| 推荐问题区 | `你可能想问的问题：` | 不展示已盯任务 |

**Offer 文案示例**：

| 监控维度 | 具体触发条件 | 示例文案 |
|---------|-----------|---------|
| Topic：事件进展 | 红海冲突升级为军舰级别 | 「中东局势我可以帮你盯着。红海冲突升级为军舰级别时，我会告诉你。你持有的 {XOM}、{AAPL} 可能受影响。」 |
| Theme：板块整体走势 | ETF 相对 SPY 偏离 >3% | 「清洁能源板块我可以帮你盯着。当 ETF 相对大盘偏离 >3% 时，我会告诉你。」 |
| Asset：事件日历 | 明天发财报 | 「{NVDA} 明天发财报，结果出来我会告诉你。」 |

**「换一换」逻辑**：Ed 提供另一条符合用户 Style 的 Offer，记录用户偏好。

**出口**：`[✅ 开始盯着]` → Ed 回应确认 → Item 加入 Watching Tab

#### 3.2.3 Chat 中回答完问题的追问（F2）

**触发条件**：用户在 Chat 中问完某问题后，Ed 在回答末尾主动追问。

**Ed 追问话术**：

「顺便说一句，你关注的 {AI 板块} 最近有两家公司营收增速在悄悄加速。要我帮你扫一下吗？有变化我会告诉你。」

**用户响应**：

| 用户输入 | Ed 响应 |
|---------|---------|
| 说「好」/「可以」| 「收到。我会帮你盯着 {Watch Item}，当 {触发条件} 时告诉你。」→ Item 加入 Watching Tab |
| 无响应或说「不用」| 不加入，Ed 记录用户偏好 |

**出口**：用户确认 → Item 后台加入 Watching Tab，不打断当前 Chat 流程

---

### 3.3 被动接收：用户在 Chat 内直接提出监控需求（F3）

**触发条件**：用户在 Chat 中说「帮我盯着 XXX」或类似表达。

**Ed 响应流程**：

```
用户: 「帮我盯着黄金走势」
    ↓
Ed 理解用户意图，判断监控对象类型
    ↓
Ed 自动分析：
    → 这个 Topic/Theme/Asset 关联哪些持仓？
    → 应该用什么触发条件？
    → 对用户的 money 有什么潜在影响？
    ↓
Ed 确认: 「好的，我已经帮你盯着黄金了。当金价变动超过 2%，
          或者有影响金价的宏观事件时，我会在铃铛里告诉你。」
    ↓
Item 加入 Watching Tab
```

**Ed 自动生成的内容**：

| 自动生成项 | 说明 | 对应 Signal Card 字段 |
|-----------|------|---------------------|
| Watch Type | Topic / Theme / Asset 由 Ed 判断 | — |
| Item 名称 | 用户提到的内容（Topic名/Theme名/Asset名）| 信号标题主体（如「黄金」「中东局势」）|
| 触发条件 | Ed 根据类型自动设定（参考主动 Offer 的监控维度）| — |
| 推送频率 | 按该类型的默认频率（Asset 持仓每小时，Topic 每4小时）| — |

**用户可调整**：Ed 确认后，用户可以继续说「帮我重点盯...」或「推送不要太频繁」来调整

---

### 3.4 铃铛页面

#### 3.4.1 Signals Tab（F4）

**访问权限**：铃铛页面所有用户均可访问。

**触发条件**：用户点击铃铛图标进入铃铛页面。

**Tab 激活状态**：Signals Tab 为默认激活。

**页面元素**：

| 元素 | 内容 / 文案 | 说明 |
|------|-----------|------|
| Header | `Ed's Watch` | 固定标题 |
| Ed 状态条 | `Watching {n} items · Last checked {X} min ago` | Ed 在线感知 |
| Tab Bar | `[Signals]` `[Watching]` | Signals 激活态 |
| 日期分组 | `今天` / `昨天` / `更早...` | 按日期分组信号 |
| Signal Card | `{信号标题}` + `{Ed's Note 摘要}` | 可点击 |
| CTA 按钮 | `[查看详情]` `[Chat with Ed]` | 每个 Signal Card 底部 |
| 底部固定输入框 | `[Ask Ed anything...]` | 跳转 Chat |

**Signal Card 字段模板（三种类型）**：

| 类型 | 信号标题格式 | Ed's Note 格式 |
|------|-----------|----------------|
| Topic | `{Topic} 有新进展` | `{最新动态} — {这对你的影响}` |
| Theme | `{Theme} 有新动态` | `{板块内发生了什么}，{影响的资产和你的关系}` |
| Asset | `{Asset} {变化类型}` | `{变化内容}，{这对你意味着什么}` |

**Signal Card 示例**：

| 触发维度 | 类型 | 信号标题 | Ed's Note |
|---------|------|---------|-----------|
| 事件进展（P0）| Topic | 中东局势 有新进展 | Red Sea 冲突升级为军舰级别，你的 AAPL 供应链可能受影响，XOM 反而受益。 |
| 关联资产影响（P0）| Topic | 中东局势 有新进展 | 油价今日突破 $90，你的 XOM 持仓单日 +3.2%，目前已是你组合里涨幅最大的一只。 |
| 板块整体走势（P0）| Theme | 清洁能源 有新动态 | 清洁能源板块今日多只股票进入增速前列，你持有的 ENPH 也在其中，整体偏强。 |
| 板块内排名变化（P0）| Theme | AI 板块 有新动态 | NVDA 在 AI 板块的 Momentum 评分进入 Top 10%，是今天板块里排名上升最快的。你之前关注过它。 |
| 技术信号变化（P0）| Asset | NVDA 技术面转强 | NVDA 技术信号从 Hold 变成 Buy，回调可能结束了。（你之前关注过这个位置） |
| 事件日历（P0）| Asset | AAPL 明日发财报 | AAPL 明天盘后发 Q2 财报，这是你持仓里的重仓。市场预期 EPS $1.51，当前技术面偏弱，结果可能是关键。 |

**排序规则**：最新信号置顶（紧急程度 × 影响金额综合排序），同等级内按时间倒序

**空态处理**：

| 场景 | 展示内容 |
|------|---------|
| 用户刚完成 Onboarding，尚无任何 Signal | 展示 Ed 问候卡片：「Ed 正在为你扫描市场，明天你会在铃铛里看到第一条信号。」+ [查看 Ed's Picks For You] 按钮 |
| 所有 Signal 已读且无新信号 | 展示「暂时没有新信号」+ 上次更新时间 |

**出口**：点击 Signal Card → F6（Signal 详情页）

---

#### 3.4.2 Watching Tab（F5）

**触发条件**：用户在铃铛页面点击 `[Watching]` Tab。

**页面元素**：

| 元素 | 内容 / 文案 | 说明 |
|------|-----------|------|
| Header | `Ed's Watch` | 同 F4 |
| Ed 状态条 | `Watching {n} items · Last checked {X} min ago` | 同 F4 |
| Tab Bar | `[Signals]` `[Watching]` | Watching 激活态 |
| Watch Item 列表 | `{Item 类型图标} {Item 名称}` | 详见下方结构 |
| Item 副标题 | `最近：{最近信号} ({时间})` | 活跃度感知 |
| Ed 建议区 | `+ Ed 建议你关注...` | 待用户确认的新 Item |
| Ed Offer 文案 | `{Ed's Offer 文案}` | 含具体触发条件 |
| 行动按钮 | `[Start watching]` `[Not now]` | Ed 建议操作 |
| Item ⋯ 菜单 | Stop watching / Mute / Adjust | 每个 Item 右侧 |

**Watch Item 列表结构**：

```
📌 你的持仓 ({n} 股 + {n} crypto)
    最近：{Asset} 信号变化 ({X}h ago)

🌍 {Topic 名}
    最近：{事件} ({X}h ago)

🤖 {Theme 名}
    最近：{动态} ({X}d ago)
```

**每个 Watch Item 的 ⋯ 菜单操作**：

| 操作 | 效果 |
|------|------|
| Stop | 移除该 Item，Ed 停止监控 |
| Delete | 删除该 Item |

**Ed 主动建议 Watch 的条件**（满足任一）：
- 用户持有该 Topic 关联的资产
- 用户关注的 Theme 与该 Topic 直接相关
- 该 Topic 与用户 Investment Style 高度相关
- 用户在 Chat 中主动提到该 Topic

**无条件不 Offer**：用户没有相关持仓/关注/询问的 Topic，Ed 不主动推荐。

**空态处理**：

| 场景 | 展示内容 |
|------|---------|
| 用户从未接受任何 Watch Offer（Watching 列表为空）| 不展示空列表，而是隐藏整个 Watch Item 列表，直接展示 Ed 建议区 |

**出口**：
- 点击 Watch Item → 进入该 Watch Item 最近一次触发的 Signal 详情页（F6）
- 点击 `[Start watching]` → 接受 Ed 建议，Item 加入监控
- 点击 `[Not now]` → 忽略本次建议
- 切换到 Signals Tab → F4

---

### 3.5 Signal 触发与推送（F5后台逻辑）

**触发条件检测流程**：

```
Step 1: 定时检查触发（按 Item 类型决定频率）
    ↓
Step 2: 数据采集（按 Watch Item 类型调用对应接口）
    ↓
Step 3: 触发条件检测
    → 检查 P0/P1 触发条件是否满足（见 §3.2.1 触发条件表）
    → 如果无触发条件满足 → 静默，继续监控
    ↓
Step 4: Investment Style 相关性判断
    → 这个触发条件与用户的 Investment Style 有什么关系？
    → 是否应该推送给这个 Style 的用户？
    ↓
Step 5: 用户相关性判断（LLM）
    → 这个触发条件与用户的持仓/关注有什么关系？
    → 对用户的钱有多大影响？
    → 如果影响微小且非紧急 → 记录但不推送
    ↓
Step 6: 频率控制
    → 如果超限 → 降级为「下次推送时合并」
    ↓
Step 7: 生成推送内容
    → 根据 Depth 决定表达深度
    → 根据 Investment Style 决定 Ed's Take 侧重点
    → 生成信号摘要 + Ed's Note + Ed's Take
    → 加入 Watch Item 的 Timeline
    → 铃铛图标显示红点
```

**监控频率（按 Item 类型）**：

| Item 类型 | 检查频率 | 理由 |
|---------|---------|------|
| **Asset**（用户持仓）| 每 1 小时 | 技术信号、评级变化、事件日历需要及时 |
| **Asset**（用户关注但非持仓）| 每 2 小时 | 用户在意但不紧急 |
| **Theme**（板块）| 每 4 小时 | 板块走势、排名变化不需要分钟级 |
| **Topic**（事件）| 每 4 小时 | 宏观事件演进以天为单位 |

**全局保护机制**：
- 同一 Item 24h 最多 2 条
- 每日硬上限 8 条
- 用户说「太频繁」自动降频
- 连续 3 天不打开铃铛自动降为每天 1 条摘要

**Investment Style 影响 Ed's Take 侧重点**：

| Investment Style | Ed's Take 优先讲什么 |
|-----------------|---------------------|
| **Income** | 分红安全性、FCF、payout ratio、yield 变化 |
| **Growth** | 营收增速、TAM 扩张、Guidance 上调/下调 |
| **Value** | 估值收敛/扩张、PE vs 同行、催化剂 |
| **Quality** | ROIC、利润率、护城河变化 |
| **Momentum** | 量价关系、异常成交量、动量信号 |

**Depth 影响表达深度**：

| Depth 层 | 表达特征 |
|---------|---------|
| **Simple** | 类比解释，结论先行，安心导向，少数据 |
| **Balanced** | 要点罗列，结论先行，数据适中，分析框架，观点明确 |
| **Pro** | 数据内联，同行对比，反方观点，最大密度，分析师视角 |

**三层表达示例（同一 Signal：X 公司分红被砍）**：

| Depth | Income 用户看到的 Ed's Take |
|-------|---------------------------|
| **Simple** | 「X 公司砍了分红，但原因是行业不景气，不是公司本身出了问题。短期可能还会调整，长期不一定。你先别慌，我继续帮你盯着。」 |
| **Balanced** | 「X 公司分红削减 12% 至 $0.95/qtr，Payout ratio 升至 65%。主要因为 Brent 油价下跌 18%。他们的 FCF 依然健康，削减可能更多是主动财务调整而非被迫。暂时不需要操作，我会继续盯着。」 |
| **Pro** | 「X payout ratio 从 45% 跳至 65%，FCF $4.2B → $3.1B。削减 dividend 背后是 capex 上调还是需求真放缓？两者都有。Reverse yield trap 概率 40%。Bear case: 深水项目 capex 周期顶部；Bull case: $8B debt reduction target 提前完成。分析师分歧：5 buy vs 3 hold vs 2 sell。」 |

**LLM 相关性判断 Prompt 模板（高层描述）**：

```
[System Prompt]
你是 Edgen 的信号相关性判断引擎。
用户正在关注以下 Items：{user_watch_items}
用户持仓：{user_portfolio}
用户 Investment Style：{investment_style}

[User Message]
信号：{signal_description}
触发条件：{trigger_condition}

请判断：
1. 这个信号是否与用户的持仓或关注的 Items 相关？（是/否 + 理由）
2. 这个信号对用户的 money 有什么影响？（影响金额估算 or "微小"）
3. 是否应该推送给用户？（推送/记录但不推送 + 理由）

输出格式：JSON {relevant: bool, impact: string, should_push: bool}
```

---

### 3.6 Signal 详情页（F6）----【内页的内容完全由AI发挥判断要写什么内容要调用什么图表】

**触发条件**：用户点击 Signal Card 的 `[查看详情]`。

**页面结构**：

```
┌─ Signal 详情 ─────────────────────────────────────────┐
│                                                        │
│  🔴 {信号标题}                                         │
│  {时间} · 来自 Ed Watch: {Watch Item}                  │
│                                                        │
│  ┌─ Ed's Take ─────────────────────────────────────┐  │
│  │ {Ed's Take 正文（内容深度由 Depth 决定）}          │  │
│  └──────────────────────────────────────────────────┘  │
│                                                        │
│  ┌─ 涉及资产 ──────────────────────────────────────┐  │
│  │ 排序：先展示影响持仓/关注的资产，再展示其他资产    │  │
│  │                                                  │  │
│  │ {Asset A} 🔴 -{跌幅}%（你持有的）                 │  │
│  │ {影响说明}                                        │  │
│  │ [→ 查看 {Asset A} 评分详情]                       │  │
│  │                                                  │  │
│  │ {Asset B} 🟢 +{涨幅}%（你关注的）                 │  │
│  │ {影响说明}                                        │  │
│  │ [→ 查看 {Asset B} 评分详情]                       │  │
│  │                                                  │  │
│  │ {Asset C} 🔴 -{跌幅}%                             │  │
│  │ {影响说明}                                        │  │
│  │ [→ 查看 {Asset C} 评分详情]                       │  │
│  └──────────────────────────────────────────────────┘  │
│                                                        │
│  ┌─ 关联新闻 ──────────────────────────────────────┐  │
│  │ [新闻卡片] {新闻标题}                             │  │
│  │ [新闻卡片] {新闻标题}                             │  │
│  └──────────────────────────────────────────────────┘  │
│                                                        │
│  ┌─ Timeline ────────────────────────────────────┐  │
│  │ 该 Watch Item 历史 Signal                        │  │
│  │                                                  │  │
│  │ · Apr 1 — Red Sea 冲突升级                      │  │
│  │ · Mar 29 — Maersk 追加12艘船绕行好望角          │  │
│  │ · Mar 25 — Brent 原油突破 $85                    │  │
│  │ · Mar 15 — Ed 开始追踪                           │  │
│  └──────────────────────────────────────────────────┘  │
│                                                        │
│  [Chat with Ed]  [Share]  [Export ↓]                  │
│                                                        │
│  Sources: {来源1} · {来源2}                             │
└────────────────────────────────────────────────────────┘
```

**涉及资产排序规则**：
- 第一梯队：你持有的资产（影响你的钱）
- 第二梯队：你关注但未持有的资产
- 第三梯队：该 Signal 涉及但你未关注的资产

**Timeline 说明**：
- 展示该 Watch Item 从 Ed 开始追踪到现在所有触发过的 Signal
- 按时间倒序排列
- 点击 Timeline 中某条历史 Signal 可跳转查看其详情页

**底部 CTA 说明**：

| 按钮 | 效果 |
|------|------|
| **Chat with Ed** | 跳转 Chat，Ed 加载报告上下文，用户可以继续追问、给反馈 |
| **Share** | 生成信号摘要卡片图（资产名 + 评分 + 核心结论 + Edgen 品牌水印），可分享 |
| **Export ↓** | 展开：PDF / Excel / PPT。触发 Skill 生成可下载文件 |

**出口**：
- 点击 `[Chat with Ed]` → 跳转 Chat
- 点击 `[Share]` → 生成可分享卡片
- 点击 `[Export ↓]` → F7（Skill 导出流程）
- 点击涉及资产中的 `[→ 查看 {Asset} 评分详情]` → 跳转 AI Detail Page

---

### 3.7 推送频率调整（F7）

**触发条件**：用户说「推太频繁了」/「太吵了」/「调整一下」等自然语言。

**Ed 响应逻辑**：

| 用户输入 | Ed 响应 |
|---------|---------|
| 「推太频繁了」| 「收到，我帮你降低灵敏度。以后只推直接影响持仓的信号。」→ 自动调低推送频率 |
| 「我不关注 {Topic} 了」| 「好的，{Topic} 我已经停止追踪了。」→ 移除该 Watch Item |
| 「帮我重点盯 {Asset} 的财报」| 「收到，{Asset} 的财报我会重点关注，结果出来第一时间告诉你。」→ 在该 Item 下加重财报权重 |

**自动降频规则**：
- 连续 3 天不打开铃铛 → 自动降为每天 1 条摘要
- 用户说「太频繁」→ 立即降频，下次推送时生效

---

### 3.8 Skill 导出（F8）

> ⏳ 待确认：Skill 导出功能的具体实现方式待 Rick 确认后再细化。

**触发条件**：用户在 Signal 详情页点击 `[Export ↓]`。

**Export 入口与 Skill 对应（待确认）**：

| 用户意图 | 触发 Skill | 产出 | 权限要求 |
|---------|-----------|------|---------|
| 「导出 PDF」/ 点 Export | `pdf` | 带 Edgen 品牌的 PDF 研报 | Free（限 3 次/月）/ Pro（20 次/月）/ Edge（无限）|
| 「下载数据」/ 点 Download | `xlsx` | 带公式的 Excel 分析表 | 同上 |
| 「做个 Deck」| `pptx` | 投资分析 PPT | 同上 |
| 「帮我记下来」| `docx` | 投资备忘录 | 同上 |

**Skill 导出流程（技术实现描述）**：

| 步骤 | 执行方 | 说明 |
|------|-------|------|
| 1. 用户选择格式 | 前端 | 点击 PDF/Excel/PPT 后，前端调用 Skill 接口 |
| 2. Skill 启动（异步）| 后端 Skill Worker | Skill 在后台处理（不阻塞用户操作），预计处理时间 5-30 秒 |
| 3. 文件生成 | Skill Worker | Skill 读取 Signal 详情页数据结构，生成对应格式文件 |
| 4. 文件存储 | 对象存储（OSS/S3）| 生成的文件上传到对象存储，返回临时下载链接（有效期 24h）|
| 5. 通知用户 | 铃铛 | 文件生成完成后，通过铃铛内通知告知用户 |
| 6. 下载 | 前端 | 用户点击下载链接，跳转浏览器下载 |

> **技术约束**：Skill 导出为异步操作；同一用户同一时间只能有 1 个导出任务在队列中；文件在对象存储中保留 7 天后自动清理

---

### 3.9 设备差异

| 差异项 | iOS | Android |
|--------|-----|---------|
| Status Bar | iOS 系统样式 | Android 系统样式 |
| 底部安全区 | padding-bottom 28px | padding-bottom 动态适配 |
| Export 下载完成通知 | 铃铛内通知 | 同 iOS |

---

## 4. 数据埋点

### 4.1 页面点击事件

| 页面 / 模块 | 元素 | event_name | 参数 | 触发时机 |
|------------|------|-----------|------|---------|
| 铃铛 | 进入铃铛页面 | `bell_page_view` | `tab: signals` | 页面加载 |
| 铃铛 | 切换 Tab | `bell_tab_switch` | `to_tab: signals/watching` | 用户点击 |
| Signals Tab | Signal Card 曝光 | `bell_signal_view` | `signal_type: topic/theme/asset`, `watch_item: {name}` | 曝光时 |
| Signals Tab | 点击 Signal Card | `bell_signal_tap` | `signal_type`, `watch_item`, `signal_id` | 用户点击 |
| Signals Tab | 点击 Chat with Ed | `bell_signal_chat_tap` | `signal_id`, `watch_item` | 用户点击 |
| Watching Tab | Watching Item 曝光 | `bell_watching_item_view` | `item_type: topic/theme/asset`, `item_name` | 曝光时 |
| Watching Tab | Ed 建议曝光 | `bell_ed_offer_view` | `offer_type: topic/theme/asset` | 曝光时 |
| Watching Tab | 点击 Start watching | `bell_ed_offer_accept` | `offer_type`, `item_name` | 用户点击 |
| Watching Tab | 点击 Not now | `bell_ed_offer_decline` | `offer_type`, `item_name` | 用户点击 |
| Watching Tab | 点击 Stop watching | `bell_watching_stop` | `item_type`, `item_name` | 用户点击 |
| Watching Tab | 点击 Mute | `bell_watching_mute` | `item_name`, `mute_duration` | 用户点击 |
| Signal 详情页 | 页面曝光 | `signal_detail_view` | `signal_id`, `signal_type`, `watch_item` | 页面加载 |
| Signal 详情页 | 点击 Chat with Ed | `signal_detail_chat_tap` | `signal_id` | 用户点击 |
| Signal 详情页 | 点击 Share | `signal_share_tap` | `signal_id`, `share_channel` | 用户点击 |
| Signal 详情页 | 点击 Export | `signal_export_tap` | `signal_id`, `export_format: pdf/xlsx/ppt` | 用户点击 |
| Signal 详情页 | 涉及资产卡片点击 | `signal_detail_asset_tap` | `signal_id`, `asset_ticker` | 用户点击 |
| Topic 详情页 | 页面曝光 | `topic_detail_view` | `topic_name` | 页面加载 |
| Topic 详情页 | Timeline 事件点击 | `topic_timeline_event_tap` | `topic_name`, `event_date` | 用户点击 |
| Chat | Ed Offer 曝光 | `chat_ed_offer_view` | `offer_type: topic/theme/asset`, `trigger: chat_end/inference` | 曝光时 |
| Chat | Ed Offer 接受 | `chat_ed_offer_accept` | `offer_type`, `item_name` | 用户点击 |
| Chat | Ed Offer 拒绝 | `chat_ed_offer_decline` | `offer_type`, `item_name` | 用户点击 |
| Chat 初始页 | Ed Offer 曝光 | `chat_initial_ed_offer_view` | `offer_type` | 曝光时 |
| Chat 初始页 | 点击开始盯着 | `chat_initial_ed_accept` | `offer_type`, `item_name` | 用户点击 |
| Chat 初始页 | 点击换一换 | `chat_initial_ed_swap` | — | 用户点击 |
| Home 页 | Ed caught a signal Banner 曝光 | `home_ed_signal_banner_view` | `signal_count` | 曝光时 |
| Home 页 | 点击 See what I found | `home_ed_signal_banner_tap` | — | 用户点击 |

### 4.2 漏斗追踪

**核心漏斗：铃铛红点 → 铃铛打开 → Signal 详情阅读 → 深度参与**

| 漏斗步骤 | event_name | 触发时机 |
|---------|-----------|---------|
| Step 1：铃铛页面打开 | `bell_page_view` | 用户点击铃铛图标或手动打开 |
| Step 2：Signal Card 点击 | `bell_signal_tap` | 用户点击 Signal |
| Step 3：Signal 详情页阅读（>10s）| `signal_detail_view` +停留时长 | Signal 页面曝光 + 停留 >10s |
| Step 4：深度参与（Chat/Share/Export）| `signal_detail_chat_tap` / `signal_share_tap` / `signal_export_tap` | 用户点击任一 CTA |

**关键漏斗指标**：

- **铃铛打开率** = `bell_page_view` 去重 DAU / 总 DAU
- **Signal 点击率** = `bell_signal_tap` / `bell_page_view`
- **深度参与率** = 任一 CTA 点击 / `signal_detail_view`

### 4.3 核心指标追踪

| §1 目标指标 | 计算方式 | 依赖事件 | 是否已覆盖 |
|------------|---------|---------|-----------|
| 铃铛页面 DAU 打开率 +30% | `bell_page_view` 去重 DAU / 总 DAU | §4.1 | ✅ |
| Ed 主动 Offer Watch 接受率 >40% | `chat_ed_offer_accept` / `chat_ed_offer_view` | §4.1 | ✅ |
| 每日 Signal 触发条数 ≤8 条 | 每日 Signal 触发计数 / DAU | §4.1 | ✅ |
| 铃铛 3 日不打开率 | 3 日内无 `bell_page_view` 的用户 / 总用户 | §4.1 | ✅ |

---

## 5. 待确认事项

| 编号 | 问题 | 所有人 | 优先级 |
|------|------|--------|--------|
| Q1 | Asset 评级变化触发阈值（Edgen Score 变化 >X% 具体是多少）| Rick | P0 |
| Q2 | 监控层是否需要根据 Investment Style 做软性/硬性区分？（如 Income 用户额外触发「分红削减」）| 鹏哥 | P1 |
| Q3 | Skill 导出（PDF/Excel/PPT）的技术实现路径：Skill 如何被调用？ | Rick | P1 |
| Q4 | 用户上传文件（PDF/Excel）后，Ed 如何解析并关联到 Watch Topics？ | Rick | P2 |
| Q5 | Signal 详情页的「Share」卡片图生成技术方案？ | Rick | P2 |

---

## 6. Figma 对照表

> 当前版本为 0.5，无 Figma。铃铛页面设计待 UI 完成后填入。

| 流程 | 模块 | Figma Frame | 状态 |
|------|------|------------|------|
| F1 | Chat 初始状态页推荐卡片 | ⏳待Figma确认 | — |
| F2 | Chat 中回答完问题的追问 | ⏳待Figma确认 | — |
| F3 | Chat 内被动接收监控需求 | ⏳待Figma确认 | — |
| F4 | Signals Tab | ⏳待Figma确认 | — |
| F5 | Watching Tab | ⏳待Figma确认 | — |
| F6 | Signal 详情页（含 Timeline）| ⏳待Figma确认 | — |
| F7 | 推送频率调整 | ⏳待Figma确认 | — |
| F8 | Skill 导出（Export 下拉）| ⏳待Figma确认 | — |

---

## 7. 与 Chat 深度报告的明确区分

| | Chat 深度报告 | Ed Watch |
|--|--------------|---------|
| **触发** | 用户明确要求「分析 NVDA」 | Ed 自动检测到信号 |
| **生命周期** | 一次性，做完结束 | 持续，沿时间线演进 |
| **产出** | 一份报告 | 一条故事线 + 每次信号一份报告 |
| **入口** | Chat 对话框 | 铃铛 |
| **关系** | 快照 | 电影 |
| **比喻** | 你问医生一个问题 | 你有一个私人医生随时盯着你的健康 |

**但两者可以互通**：
- Chat 里的深度分析可以一键「让 Ed 持续帮我盯着这个」
- 铃铛里的 Watch Topic 可以一键「和 Ed 聊聊这个」

---

## 8. Skills 在 Ed Watch 中的角色

### 导出场景（用户主动触发）

| 用户意图 | 触发 Skill | 产出 |
|---------|-----------|------|
| 「导出 PDF」/ 点 Export | `pdf` | 带 Edgen 品牌的 PDF 研报 |
| 「下载数据」/ 点 Download | `xlsx` | 带公式的 Excel 分析表 |
| 「做个 Deck」| `pptx` | 投资分析 PPT |
| 「帮我记下来」| `docx` | 投资备忘录 |

### 文件理解场景（用户上传触发）

| 用户上传 | 触发 Skill | Ed 的行为 |
|---------|-----------|---------|
| PDF 研报 | `pdf`（读取）| 提取内容要点 → 和 Watch Topic 关联 → 后续分析引用这份研报的数据 |
| Excel 持仓表 | `xlsx`（读取）| 解析持仓数据 → 更新用户持仓画像 → Watch Topics 自动调整 |
| 图片（K 线截图等）| 图片内联 | Ed 识别资产和形态 → 纳入技术分析 |
| Word 投资笔记 | `docx`（读取）| 提取用户的投资逻辑 → 理解用户思考框架 → 后续分析更贴合 |

### 分析 Skills（后台自动调用，用户无感）

| Skill | 何时调用 | 产出 |
|-------|---------|------|
| `technical-analysis` (10 tools) | 每次检测到资产相关信号时 | 技术面数据支撑报告 |
| `fundamentals-analysis` (12 tools) | 深度分析场景 | 基本面数据支撑报告 |
| `recall_framework` | 复杂分析场景 | 动态召回最匹配的分析框架 |
