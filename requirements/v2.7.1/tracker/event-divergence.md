# 技术规格：Proactive Tracker 单源事件扩散与 ProactiveEvent 契约

## 文档变更记录

| 版本 | 日期 | 作者 | 状态 | 说明 |
|------|------|------|------|------|
| 1.0 | 2026-05-11 | AI Assistant | 草稿 | 从 `design.md` 抽取并细化事件发散定义与下游契约 |
| 1.1 | 2026-05-14 | AI Assistant | 修订 | 将 Spring Event 架构改为 ONS 消息队列架构；`EventDispatcher` → `OpenDataListener`；`@EventListener` → Handler；内部递归通过 ONS 自产自销；新增 ONS 可靠性、水平扩展等非功能需求 |
| 1.2 | 2026-05-15 | AI Assistant | 修订 | News 仅 mixture 经 `AiAgentProducer` 异步 MQ 调 ai-agent；`guidance_change`、Pillar 扩散事件 ⏸️；删除 Pillar 评级 tick 推送代码 |
| 1.3 | 2026-05-15 | AI Assistant | 修订 | **方案乙**：mixture 独立自产自销扩散栈；不走 opendata 扩散 |
| 1.4 | 2026-05-15 | AI Assistant | 修订 | 出站 `ons-proactive-event-topic`；opendata 扩展 `message-topic` 上的 `OpenDataListener`（无 `internal-event-topic`） |
| 1.5 | 2026-05-15 | AI Assistant | 修订 | §4.8.0 澄清 ai-agent 任务 Topic：`mixture.ons-ai-task-topic` vs `opendata.ons-news-ai-task-topic` |
| 1.6 | 2026-05-15 | AI Assistant | 修订 | Java 驼峰；mixture 独立 `DiffusionEventDTO`；News 经 `onsAiTaskResultTopic`；`ProactiveEvent` **无** `priority` |
| 1.7 | 2026-05-15 | AI Assistant | 修订 | 产品 `event_type` 全文对齐 [event-decomposition.md](./event-decomposition.md) **name** |
| 1.8 | 2026-05-15 | AI Assistant | 修订 | §4.1/§6.1 与 plan 对齐；News 结果 MQ；出站 Topic 与 News 字段约定；§3.2 保留原架构图、说明补充 |
| 1.9 | 2026-05-20 | AI Assistant | 修订 | `proactiveMaxRecursionDepth` 默认 **2**（管内递归深度上限，见 Phase 1 配置） |
| 1.10 | 2026-05-20 | AI Assistant | 修订 | §6.2 原 EventListener 回归测试范围（与 plan §5.1 / Phase 4 对齐） |
| 1.11 | 2026-05-20 | AI Assistant | 修订 | §6.2 补充回归测试策略与成功日志 grep 对照 |
| 1.12 | 2026-05-20 | AI Assistant | 修订 | §6.2 移除子事件顺序类测试要求 |
| 1.13 | 2026-05-20 | AI Assistant | 修订 | §4.8 News 分类 topic 须对齐 edgen-tracker 配置 + Dubbo `listApprovedTopics` |
| 1.14 | 2026-05-20 | AI Assistant | 修订 | §4.8 topic：配置作 Prompt 基准 + 格式校验；新 topic 由 tracker Redis 待审核（非 mixture 白名单拦截） |

---

> **产品事件命名（强制）：** 凡写入出站 `ProactiveEvent.event_type` 的字符串，必须与 [event-decomposition.md](./event-decomposition.md) 各节 **name** 字段**完全一致**（如 `price_change`、`price_52w_extreme`、`earnings_call_ready`、`dividend_event`）。`stock_price_updated`、`ta_signal_changed`、`research_third_source_received` 等为 **管内** `ProactiveConstants.DiffusionEventType`（枚举，见 `opendata-common`），不是产品名。

---

## 1. 概述与业务目标

### 1.1 目标

将 `Proactive Tracker` 体系中的“单源事件扩散”部分抽取为独立说明文档，补齐以下缺口：

- **事件清单可执行化**：为每个事件给出可落地的**判断逻辑**（输入、窗口、阈值、去重、输出字段）。
- **系统改动可定位**：为每个事件标注需要改动的系统与模块（Listener / 规则引擎 / topic 提取 / 事件总线 / 下游消费）。
- **下游交互契约**：定义一套统一的事件结构 `ProactiveEvent`（兼容 `edgen-tick RawEvent`），用于与下游 `tracker/tick` 系统交互。

### 1.2 范围

| 在范围内 | 不在范围内 |
|---------|-----------|
| 单源事件扩散（price/volume/ta/theme/news/earnings/13f/research/ai_pick） | 具体业务实现代码 |
| 已有领域事件到 tracker/tick 事件的标准化转换 | 事件转换逻辑 |
| `ProactiveEvent` 结构（字段、约束、兼容性） | 前端 UI/交互细节 |
| 与下游 `tracker/tick` 的消息交互约定（topic、幂等、schema 版本） | 投递层（多事件合并、面向用户的通知频率与节流）的算法细节（由下游 tick/tracker/edgen-tick 负责；**事件扩散层不承担限频契约**） |

---

## 2. 现有系统分析

| 维度 | 说明 |
|------|------|
| **系统位置** | **opendata-server**（行情、财报、Theme 等）、**mixture**（新闻、机构持仓、AI Pick 等）、**ai-agent**（仅 mixture 新闻 Proactive 分类）；下游为 **tracker**、**edgen-tick** 等订阅 **`ProactiveEvent`** 的消费方。 |
| **既有集成方式** | Spring 领域事件（如 `StockPriceUpdatedEvent`）+ `executeAsync` 线程池异步处理、Redis OHLCV、Service 成功边界触发业务逻辑。 |
| **既有 ONS 使用** | `OpenDataListener` 自产自销（`messageTopic`）、`TickEventProducer` 发送 tick 事件；已有完整的 ONS 生产-消费链路。 |
| **与本规格的关系** | 本文定义 **`OpenDataListener` + ONS Topic** 替代 Spring Event 路由机制；Handler 替代 `@EventListener`；内部递归通过 ONS 自产自销，对外输出到 `onsProactiveEventTopic`。 |


---

## 3. 方案架构

本章给出统一事件总线的设计选型、组件视图与单次处理时序。

### 3.1 设计原则

**核心原则**：所有事件（主事件 + 扩散事件）统一走 ONS 消息队列，由 **`OpenDataListener`** 消费并路由到对应 Handler 处理；新生成的事件发送到同一 ONS Topic 实现递归回流；最终无 Handler 处理且 `directPush=true` 的事件发送到 **`onsProactiveEventTopic`** 对外输出。

**关键设计**：
- **统一消息队列**：内部事件循环和最终输出分离；内部递归走 `OpenDataListener` 自产自销模式，对外输出走 `onsProactiveEventTopic`
- **Handler 路由机制**：替代 Spring `@EventListener`，由 `OpenDataListener` 根据事件类型路由到对应 Handler
- **ONS 持久化**：消息在 ONS 持久化，进程重启不丢消息；背压由 ONS 队列缓冲，不再丢事件
- **多消费者并行**：通过增加 ONS 分区/消费者实例实现水平扩展
- **递归回流一致**：主事件 Handler / 扩散事件 Handler 产出的新事件统一发送到 ONS Topic，由 `OpenDataListener` 重新消费
- **终端出口清晰**：无自定义 Handler 时，由 `OpenDataListener` 根据 `directPush` 决定发送 ONS 对外 Topic 或直接结束
- **业务逻辑兼容**：现有 `StockxxxListener` / `TokenxxxListener` 改为 Handler 后，业务逻辑和执行顺序保持一致
- **双系统对称（方案乙）**：**opendata** 与 **mixture** 各自维护一条「内部 Topic 自产自销 + Listener 路由 + 对外 Topic」管线；**禁止**跨系统写入对方内部 Topic（无 opendata ingress 承接 mixture 事件）

### 3.1.1 双中枢（opendata / mixture）

| | opendata | mixture |
|---|----------|---------|
| 管内 Topic | `messageTopic` | `messageTopic`（新建） |
| 消费端 | `OpenDataListener` | `MixtureDiffusionListener` |
| 出站 | `ons-proactive-event-topic`（Nacos/properties） | Java 字段 `onsProactiveEventTopic`（`OpendataProperties` / `MixtureProperties`） |
| 域 | 行情、财报、Theme、Research… | 13F、AI Pick、News（ai-agent **结果 MQ** → ingress） |

> **Java 命名**：配置类字段 **camelCase**（`messageTopic`、`onsProactiveEventTopic`）；properties/Nacos 可用 kebab 绑定（如 `mixture.message-topic`）。**mixture** 自建 `DiffusionEventDTO` / `ProactiveEvent` POJO，**不**与 opendata 共享 jar。

下游 tracker 可订阅 **同一物理出站 Topic** 或分 Topic 订阅；`ProactiveEvent.source_system` 区分来源。

**出站 Topic 约定（默认）：** Nacos/properties 使用 `opendata.ons-proactive-event-topic`、`mixture.ons-proactive-event-topic`（绑定 Java `onsProactiveEventTopic`），**按环境**配置——dev 可指向**同一物理 Topic**，prod 可拆分；tracker 以 `source_system`（`opendata` / `mixture`）过滤。实施细节见 [event-divergence-plan.md](./event-divergence-plan.md)。

### 3.2 高层架构图

> 下图以 **opendata 管内自产自销** 为主视角，表达「事件源 → ONS → Listener → Handler → 递归/出站」总链路；**mixture 独立扩散栈**、Handler 分层等以本节文字说明为准（与 [event-divergence-plan.md](./event-divergence-plan.md) 一致）。

```mermaid
flowchart LR
    classDef sourceNode fill:#e1f5fe,stroke:#03a9f4,stroke-width:2px,color:#01579b,rx:6px,ry:6px;
    classDef onsNode fill:#fff3e0,stroke:#ff9800,stroke-width:2px,color:#e65100,rx:6px,ry:6px;
    classDef handlerNode fill:#e8f5e9,stroke:#4caf50,stroke-width:2px,color:#1b5e20,rx:6px,ry:6px;
    classDef poolNode fill:#f3e5f5,stroke:#9c27b0,stroke-width:2px,color:#4a148c,rx:6px,ry:6px;
    classDef outputNode fill:#ffebee,stroke:#f44336,stroke-width:2px,color:#b71c1c,rx:6px,ry:6px;
    classDef endNode fill:#f5f5f5,stroke:#9e9e9e,stroke-width:2px,color:#424242,rx:6px,ry:6px;

    subgraph A["1. 事件源"]
        direction TB
        S1["StockWsPushJob\n股票价格变动"]:::sourceNode
        S2["TokenMarketDataFetchJob\nToken 行情变动"]:::sourceNode
        S3["其他业务事件\n(Theme/News/Earnings...)"]:::sourceNode
    end

    subgraph B["2. ONS 消息队列"]
        direction TB
        ONSTopic["ONS Topic\n(opendata.message-topic)\n自产自销模式"]:::onsNode
    end

    subgraph C["3. OpenDataListener 消费"]
        direction TB
        ODL["OpenDataListener\n消费 ONS 消息\n路由到 Handler"]:::onsNode
    end

    subgraph D["4. Handler 层"]
        direction TB

        subgraph D1["主事件 Handler"]
            MH["StockPriceHandler\nTokenMarketDataHandler\nThemeMarketDataHandler"]:::handlerNode
        end

        subgraph D2["业务子事件 Handler (C 类)"]
            CH["StockRankingHandler\nStockEsSyncHandler\nStockTaHandler\nTokenRankingHandler\nTokenEsSyncHandler\nTokenTaHandler\nToken52WeekPriceHandler\nStockPriceRecordHandler"]:::handlerNode
        end
    end

    subgraph E["5. 规则产物（B 类，无独立 Handler）"]
        direction TB
        RE["price_change / volume_surge\nprice_52w_extreme / ta_macd_cross...\n由主事件 Handler 内嵌 RuleEngine 产出"]:::poolNode
    end

    subgraph F["6. 最终输出"]
        direction TB
        ONSOut["ons-proactive-event-topic\n(对外输出)"]:::outputNode
        END["结束"]:::endNode
    end

    S1 -->|发送消息| ONSTopic
    S2 -->|发送消息| ONSTopic
    S3 -->|发送消息| ONSTopic

    ONSTopic -->|ONS 持久化| ODL

    ODL -->|路由| MH
    ODL -->|路由| CH

    MH -->|扩散业务子事件| CH
    MH -->|产出规则产物| RE
    CH -->|生成新事件| RE

    RE -->|新事件 -> ONS| ONSTopic
    CH -->|新事件 -> ONS| ONSTopic

    ONSTopic -->|递归回流| ODL

    ODL -->|无 Handler 且 directPush=true| ONSOut
    ODL -->|无 Handler 且 directPush=false| END

    style A fill:#f4f9fd,stroke:#90caf9,stroke-width:2px,stroke-dasharray: 5 5,color:#01579b
    style B fill:#fff9f2,stroke:#ffb74d,stroke-width:2px,stroke-dasharray: 5 5,color:#e65100
    style C fill:#fff9f2,stroke:#ffb74d,stroke-width:2px,stroke-dasharray: 5 5,color:#e65100
    style D fill:#f4fbf5,stroke:#81c784,stroke-width:2px,stroke-dasharray: 5 5,color:#1b5e20
    style D1 fill:#e8f5e9,stroke:#66bb6a,stroke-width:1px,color:#2e7d32
    style D2 fill:#e8f5e9,stroke:#66bb6a,stroke-width:1px,color:#2e7d32
    style E fill:#fbf6fc,stroke:#ba68c8,stroke-width:2px,stroke-dasharray: 5
```

**架构说明（与 plan 对齐）**：

- **ONS 消息队列持久化**：事件先入管内 Topic，进程重启不丢消息；opendata **扩展既有** `messageTopic`，由 `OpenDataListener` + `EventDiffusionMessageDispatcher` 分流 `DiffusionEventDTO`。
- **Handler 分层（与 plan §3.2 一致）**：
  - **主事件 Handler（A 类）**：`StockPriceHandler`、`TokenMarketDataHandler`、`ThemeMarketDataHandler` — 处理主事件扇出
  - **业务子事件 Handler（C 类）**：`StockRankingHandler`、`StockEsSyncHandler`、`StockTaHandler`、`TokenRankingHandler`、`TokenEsSyncHandler`、`TokenTaHandler`、`Token52WeekPriceHandler`、`StockPriceRecordHandler` — 沿用原 Listener 逻辑
  - **规则产物（B 类）**：如 `price_change`、`volume_surge`、`ta_macd_cross` 等**无独立 Handler**，由主事件 Handler 内嵌 `RuleEngine` 产出，`directPush=true`
- **内部递归**：新事件发回同一管内 Topic，由 Listener 再消费；递归深度上限由 `proactiveMaxRecursionDepth` 控制（**默认 2**，见 plan Phase 1）。
- **终端出口**：无 Handler 且 `directPush=true` → `publishProactive` 发往 **`ons-proactive-event-topic`**（配置键；Java `onsProactiveEventTopic`）。

**方案乙 · mixture 独立扩散栈（图中未展开）**：

| | opendata | mixture |
|---|----------|---------|
| 管内 Topic | 既有 `messageTopic` | **新建** `messageTopic` |
| 消费端 | `OpenDataListener` | `MixtureDiffusionListener` |
| 出站 | `ons-proactive-event-topic` | `ons-proactive-event-topic`（Java `onsProactiveEventTopic`） |

- **禁止** mixture 写入 opendata `messageTopic` / opendata ingress。
- **News**：不在 opendata 管；`OpendataEsSourceListener` → `onsAiTaskTopic` → ai-agent → **`onsAiTaskResultTopic`** → `AiTaskResultListener` → `EventDiffusionIngressService` + `NewsEventTypeWhitelist` → **必须** `publishDiffusion(messageTopic)` → `terminalDispatch`（**无** `NewsHandler`）。
- **13F / AI Pick**：mixture `ingress.ingest` → 同上管内链路。

**四类流程的区别（改造后）**：

- **主事件（A 类）**：`stock_price_updated`、`token_market_data_updated` → 主 Handler 扇出 **C 类**业务子事件并做规则判定
- **业务子事件（C 类）**：有独立 Handler（如 `StockRankingHandler`），回流后继续管内处理
- **规则产物（B 类）**：如 `price_change`、`volume_surge`、`ta_macd_cross` 等 → 无独立 Handler，由主 Handler 内嵌 `TaSignalExpansionHandler` / `RuleEngine` 产出细分信号，`directPush=true` 直推出站
- **成型出站（D 类）**：如 `earnings_flash`、`news_ticker`、`dividend_event`、`research_new` → 无 Handler，`directPush=true` 直推出站

### 3.3 主事件 Handler 流程（以 StockPriceHandler 为例）

**设计原则**：主事件从 ONS Topic 消费后，由 `OpenDataListener` 路由到对应 Handler；Handler 负责判断扩散条件并生成业务/扩散事件；新事件发送到 ONS Topic 实现递归回流；最终由 `OpenDataListener` 根据 `directPush` 决定对外输出或结束。

```mermaid
flowchart TB
    classDef triggerNode fill:#e1f5fe,stroke:#03a9f4,stroke-width:2px,color:#01579b,rx:6px,ry:6px;
    classDef onsNode fill:#fff3e0,stroke:#ff9800,stroke-width:2px,color:#e65100,rx:6px,ry:6px;
    classDef processNode fill:#e0f7fa,stroke:#00bcd4,stroke-width:2px,color:#006064,rx:6px,ry:6px;
    classDef handlerNode fill:#e8f5e9,stroke:#4caf50,stroke-width:2px,color:#1b5e20,rx:6px,ry:6px;
    classDef eventNode fill:#f3e5f5,stroke:#9c27b0,stroke-width:2px,color:#4a148c,rx:6px,ry:6px;
    classDef outputNode fill:#ffebee,stroke:#f44336,stroke-width:2px,color:#b71c1c,rx:6px,ry:6px;
    classDef endNode fill:#f5f5f5,stroke:#9e9e9e,stroke-width:2px,color:#424242,rx:6px,ry:6px;

    Trigger["StockWsPushJob\n产出 stock_price_updated 原始事件"]:::triggerNode
    ONSTopic["ONS Topic\n(opendata.message-topic)"]:::onsNode
    ODL["OpenDataListener\n消费消息"]:::onsNode
    Route["路由到 Handler\n根据 eventType"]:::processNode
    MainHandler["StockPriceHandler"]:::handlerNode
    Eval["判断扩散条件"]:::processNode
    BuildBizMetrics["生成业务事件 metrics"]:::eventNode
    BuildDiffMetrics["生成扩散事件 metrics"]:::eventNode
    BizEvents["生成业务事件\nStockRankingEvent / StockEsSyncEvent..."]:::eventNode
    DiffEvents["生成扩散事件\nprice_change / volume_surge / price_52w_extreme"]:::eventNode
    ReuseCtx["复用父事件 dimensions"]:::processNode
    ReEntry["新事件 → ONS Topic"]:::triggerNode
    BizHandler["对应业务 Handler"]:::handlerNode
    ONSOut["ons-proactive-event-topic\n(对外)"]:::outputNode
    End["结束"]:::endNode

    Trigger -->|发送消息| ONSTopic
    ONSTopic -->|ONS 持久化| ODL
    ODL --> Route
    Route --> MainHandler
    MainHandler --> Eval

    Eval --> BuildBizMetrics
    Eval --> BuildDiffMetrics

    BuildBizMetrics --> BizEvents
    BuildDiffMetrics --> DiffEvents

    BizEvents --> ReuseCtx
    DiffEvents --> ReuseCtx

    ReuseCtx --> ReEntry
    ReEntry -->|递归回流| ONSTopic

    ONSTopic -->|路由| BizHandler
    ODL -->|无 Handler 且 directPush=true| ONSOut
    ODL -->|无 Handler 且 directPush=false| End
```

**主事件 Handler 流程说明**：

1. **主事件入场**：`StockWsPushJob` 发布 `stock_price_updated` 主事件，发送到 ONS Topic
2. **ONS 持久化**：消息在 ONS 持久化存储，应用重启不丢消息
3. **OpenDataListener 消费路由**：`OpenDataListener` 消费 ONS 消息，根据 `eventType` 路由到 `StockPriceHandler`
4. **扩散评估**：`StockPriceHandler` 基于公共上下文判断是否触发放量、52 周新高/新低、跳空等扩散条件
5. **按事件类型填充 `metrics`**：
   - 生成业务事件时，填该业务事件自己的 `metrics`
   - 生成扩散事件时，填该扩散事件自己的 `metrics`
6. **生成两类事件**：
   - **业务事件**：如 `StockRankingEvent`、`StockEsSyncEvent`、`StockTaEvent`、`StockPriceRecordEvent`
   - **扩散事件（产品名）**：如 `volume_surge`、`price_52w_extreme`（`directPush=true`）
7. **上下文复用**：新生成事件默认复用父事件的 `dimensions`；`metrics` 由当前事件独立持有，不做跨事件复用
8. **统一回流**：新事件发送到同一 ONS Topic，由 `OpenDataListener` 重新消费，实现递归回流
9. **最终处理**：
   - 若事件存在对应 Handler，则继续分发执行
   - 若无对应 Handler 且 `directPush=true`，则直接发送 `onsProactiveEventTopic`
   - 若无对应 Handler 且 `directPush=false`，则直接结束

### 3.4 事件示例

**ProactiveEvent（对外出站 · 产品事件 `volume_surge`）** — JSON **snake_case**（§4.1）；管内主事件 `stock_price_updated` **不**作为出站示例。

```json
{
  "event_id": "evt:volume_surge:AAPL:1715600000000",
  "source_system": "opendata",
  "event_category": "volume",
  "event_type": "volume_surge",
  "timestamp": 1715600000000,
  "source": { "ticker": ["AAPL"] },
  "business": { "type": "STOCK", "id": "AAPL" },
  "dimensions": {
    "ticker": ["AAPL"],
    "market": ["US"],
    "asset_type": ["stock"]
  },
  "metrics": {
    "volume_ratio": 3.2,
    "volume": 52000000,
    "avg_volume": 16250000
  }
}
```

## 4. 详细设计

### 4.1 对外消息契约（ProactiveEvent v1、Topic 与幂等）

#### 设计原则

1. **兼容优先**：与 `edgen-tick RawEvent` 字段语义尽量对齐，确保可平滑接入。
2. **source 和 business 分离**：
   - `source` 记录事件"**关于**"什么的维度（ticker/theme/topic）
   - `business` 记录事件"**来源**"的业务类型和业务 ID（type + id）
3. **可扩展**：用 `dimensions` / `metrics` 字典承载可增长字段，避免频繁升级 schema。
4. **可消费可去重**：保留下游消费必需的主体维度与 `event_id`。
5. **只作为对外契约**：`ProactiveEvent` 由事件扩散层生成，业务模块不直接依赖该结构。

#### 结构定义

字段约束与 **RawEvent** 最低兼容映射写在同行注释中（`//`）；嵌套键的 RawEvent 来源见 `dimensions` / `metrics` 各键旁注释。

```jsonc
{
  // 必填，全局唯一；幂等/归档；RawEvent.event_id 直接复用
  "event_id": "evt_xxx",
  // 必填；RawEvent.source_system 直接复用
  "source_system": "opendata|mixture|script",
  // 必填，分流/粗筛
  "event_category": "price_action|price_milestone|volume|price_volume_combo|ta_signal|theme|news|earnings|institutional|research|ai_pick|pillar",
  // 必填；RawEvent.event_type 直接复用（本契约语义可更细）
  "event_type": "string",
  // v1 不含 priority；下游 RawEvent 若需优先级由 tracker 按 event_type/产品规则派生

  // 必填 UTC；业务发生时刻非入库时刻；RawEvent.timestamp 直接复用
  "timestamp": 1778832478924,

  // 必填对象（可为 {}）；事件"关于"什么的维度
  // source 描述事件的主体信息来源，用于下游检索和关联
  "source": {
    "ticker": ["AAPL", "NVDA"],    // 事件关联的 ticker 列表
    "theme": ["AI"],               // 事件关联的 theme 列表
    "topic": ["earnings"]          // 事件关联的 topic 列表
  },

  // 必填对象（可为 {}）；事件的业务来源
  // business 描述事件从哪个业务产生，用于关联回原始业务记录
  "business": {
    "type": "STOCK|THEME|OPPORTUNITY|NEWS|COVERAGE",  // 业务类型
    "id": "business_xxx"           // 业务实体的唯一标识
  },

  // 必填对象（可为 {}）；扩展维度字段，用于消费侧检索与倒排
  // dimensions 是 source 的扩展，而非 source 本身
  // 例如：source.ticker 触发了 earnings 事件，需要查询该 ticker 对应的 themes、sectors 等字段填充到此
  "dimensions": {
    "ticker": ["AAPL"],              // RawEvent.symbols → 写入此处
    "theme": ["AI"],                 // 扩展自 source
    "topic": ["earnings"],           // RawEvent.topics
    "sector": ["Technology"],        // 扩展自 source
    "market": ["US"],
    "asset_type": ["stock"],
    "label": ["RISK_P0"],          // RawEvent.labels
    "guru": ["Warren Buffett"],
    "analyst": ["Goldman Sachs"]
  },

  // 可选；阈值判断输入（按 event_type 选用键）
  "metrics": {
    "change_pct": 5.2,
    "volume_ratio": 3.1,
    "price": 185.3,
    "rsi": 72.5,
    "eps_actual": 1.52,
    "eps_estimate": 1.4,
    "target_price": 200.0,
    "position_change_pct": 25.0
  }
}
```

#### source 和 business 的语义

| 字段 | 含义 | 回答的问题 |
|------|------|-----------|
| `source` | 事件"**关于**"什么的维度 | 这个事件是关于谁的？ |
| `business` | 事件的"**来源**"业务 | 这个事件是从哪个业务产生的？ |

#### 事件示例

| 事件 | source | business |
|------|--------|----------|
| AI Pick 发布 | `ticker: ["AAPL"]` | `{type: OPPORTUNITY, id: opp_123}` |
| 新闻事件 | `ticker: ["AAPL"]` | `{type: NEWS, id: news_456}` |
| 研报发布 | `ticker: ["AAPL"]` | `{type: COVERAGE, id: coverage_789}` |
| Theme 轮动 | `theme: ["AI"]` | `{type: THEME, id: theme_202}` |
| 股票涨跌幅 | `ticker: ["AAPL"]` | `{type: STOCK, id: AAPL}` |

#### Topic、配置与幂等（出站）

**消息流转分为内部递归和对外输出两层**：
- **内部递归**：各系统自有管内 `messageTopic`；opendata 由 **`OpenDataListener`** 消费，mixture 由 **`MixtureDiffusionListener`** 消费；Handler 生成的新事件继续发送到**本系统**管内 Topic。
- **对外输出**：无 Handler 且 `directPush=true` 时，由本系统 Listener 调用 `publishProactive(onsProactiveEventTopic)`。

| 系统 | 管内 Topic（Java: `messageTopic`） | 消费端 | 出站 Topic（Java: `onsProactiveEventTopic`） |
|------|----------------------------------|--------|-------------------------------------------|
| **opendata** | 既有 `messageTopic`（**不新建**） | `OpenDataListener` + `EventDiffusionMessageDispatcher` | `onsProactiveEventTopic` |
| **mixture** | **新建** `messageTopic` | `MixtureDiffusionListener` | `onsProactiveEventTopic` |

**配置键（properties / Nacos，kebab-case → Java camelCase）**

| 配置键（示例） | Java 字段 | 说明 |
|----------------|-----------|------|
| `opendata.message-topic` | `messageTopic` | opendata 管内自产自销 |
| `opendata.ons-proactive-event-topic` | `onsProactiveEventTopic` | opendata 出站 `ProactiveEvent`（替代旧 `TickEventProducer` 路径） |
| `mixture.message-topic` | `messageTopic` | mixture 管内（**新建**） |
| `mixture.ons-proactive-event-topic` | `onsProactiveEventTopic` | mixture 出站 |

**幂等**：消费幂等键 **`event_id`**。

**ONS 持久化保证**：
- 消息在 ONS 持久化存储，进程重启不丢消息
- 背压由 ONS 队列缓冲，不再出现线程池队列满导致的丢事件问题
- 可通过增加 ONS 分区和消费者实例实现水平扩展


---

本章只写**判断逻辑、阈值与数据依赖**；不再单列模块、类名与包路径汇总。原始中文事件名来自 `design.md`；**event_type** 为本文规范化契约名。

除特殊说明外，本章各事件默认遵循 **§3** 定义的统一生命周期：命中规则后生成 `ProactiveEvent`，统一回流至本系统 ONS 管内 Topic（opendata：`OpenDataListener`；mixture：`MixtureDiffusionListener`）；若存在对应 Handler 则继续处理；若无 Handler 且 `directPush=true`，则 `publishProactive(onsProactiveEventTopic)`。下文不再重复描述该默认流程。

**产品 `event_type`** 一律采用 [event-decomposition.md](./event-decomposition.md) 的 **name**；窗口、方向等语义写入 `metrics`（如 `price_change` + `window_seconds`，而非 `price_change_1h` 类产品名）。

### 4.2 落地可行性标记（相对当前 opendata / mixture 代码）

> event_type 以 [event-decomposition.md](./event-decomposition.md) 中的 **name** 为准。

| **标记** | **事件** | **event_type** | **简要依据** |
|------|------|------|----------|
| **Price 行情 → 扩散事件（对应 event-decomposition.md §3.2）** | | | |
| ✅ 可直接落地 | 单股涨跌幅异动 | `price_change` | `StockPriceUpdatedEvent`、Redis 分钟/15m（`StockPriceRecordEventListener`）、日线可与 market_data 对齐；扩散层通过 ONS + Handler 路由处理。 |
| ✅ 可直接落地 | 52周新高/新低 | `price_52w_extreme` | `StockMarketData.high52W/low52W` 已在 `StockMarketDataSpi` enrich 中使用（见 `StockMarketData.java:55-60`）；ONS 持久化保证不丢事件。 |
| ✅ 可直接落地 | 缺口事件 | `price_gap` | `StockPriceUpdatedEvent.previousClose` 已有；开盘价依赖当日 OHLCV/Redis，与 `StockPriceRecordEventListener` 写入顺序对齐即可。 |
| ⏸️ 暂不实现 | 历史新高 (ATH) | `price_ath` | FMP/Finnhub 均**无直接可用的ATH字段**；FMP `/quote` 只有52周高低（`yearHigh`），无全历史ATH；需离线计算并存储，非简单接入API问题。 |
| ✅ 可直接落地 | 关键价位突破 | `price_breakout` | `StockMarketData.fibonacciLow/fibonacciHigh` 可作候选价位来源；**突破确认规则明确**：收盘价突破有效。 |
| **Volume 成交量 → 扩散事件（对应 event-decomposition.md §3.3）** | | | |
| ✅ 可直接落地 | 放量突破 | `volume_surge` | `StockBasicFinancialsBO.averageVolume10D/averageVolume3M` 已在财务模型中出现（见 `StockBasicFinancialsBO.java:55-60`）；阈值配置化即可。 |
| ✅ 可直接落地 | 缩量 | `volume_shrink` | 与 `volume_surge` 共用基线（`averageVolume10D`/`averageVolume3M`）与 `volume_ratio`，阈值换方向即可。 |
| ✅ 可直接落地 | 异常成交量 | `volume_anomaly` | `StockPriceRecordEventListener` 已存储历史 sparkline（分钟/15分钟，保留7天）和当日 OHLCV；**统计口径明确**：z-score > 2 → 异常放大，z-score < -2 → 异常萎缩，回溯窗口365天；阈值可配置。 |
| **Price + Volume 组合 → 扩散事件（对应 event-decomposition.md §3.4）** | | | |
| ✅ 可直接落地 | 价量共振 | `price_volume_resonance` | 依赖同 snapshot 内价格阈值与量能阈值同时满足；ONS 消息持久化保证事件不丢失。 |
| ✅ 可直接落地 | 价量背离 | `price_volume_divergence` | **极值窗口和背离规则可配置化**；ONS 持久化保证高频场景下不丢事件。 |
| **TA 技术指标 → 扩散事件（对应 event-decomposition.md §3.5）** | | | |
| ✅ 可直接落地 | TA 信号细分（B 类） | `ta_macd_cross` / `ta_rsi_extreme` / `ta_ema_cross` / `ta_bb_breakout` / `ta_kdj_extreme` / `ta_atr_surge` / `ta_vwap_cross` / `ta_obv_divergence` / `ta_adx_signal` / `ta_outlook_bullish` / `ta_outlook_bearish` | `StockTaEventListener` + OHLCV + `TAMetricUtil.calculateTAMetric` 已跑通粗粒度 `ta_signal_changed`；**B 类**，由 `StockTaHandler` 内嵌 `TaSignalExpansionHandler` 产出细分信号，`directPush=true` |
| **Theme 主题板块 → 扩散事件（对应 event-decomposition.md §3.6）** | | | |
| ✅ 可直接落地 | 板块日涨跌幅事件 | `theme_change` | `ThemeMarketDataProcessor` 已维护 theme 侧聚合与 Redis；ONS 路由后生成对应 Handler 处理。 |
| ✅ 可直接落地 | 板块轮动事件 | `sector_rotation` | `ThemeMarketDataProcessor` 已按 theme 聚合成分股的涨跌幅和市值；ONS 消息队列保证事件可靠传递。 |
| ⏸️ 暂不实现 | 板块热度飙升 | `theme_heat_surge` | "热度"通常指搜索量、新闻密度、社交媒体讨论等外部数据；当前数据未接入，暂不实现。 |
| **新闻 → 扩散事件（对应 event-decomposition.md §3.7）** | | | |
| ✅ 可直接落地 | Ticker 相关新闻 | `news_ticker` | **仅 mixture**：`OpendataEsSourceListener` → `onsAiTaskTopic` → ai-agent → **`onsAiTaskResultTopic`** → `AiTaskResultListener` → ingress → `messageTopic`；见 **§4.8.0**。 |
| ✅ 可直接落地 | Theme 相关新闻 | `news_theme` | 同上。 |
| ✅ 可直接落地 | Ticker+Theme 交叉新闻 | `news_ticker_theme` | 同上。 |
| ✅ 可直接落地 | 宏观事件 | `macro_event` | 同上（ai-agent 分类输出，非 opendata/财报侧调用）。 |
| ✅ 可直接落地 | 地缘政治事件 | `geopolitical_event` | 同上。 |
| ✅ 可直接落地 | 情绪转向事件 | `sentiment_shift` | 同上；历史情绪窗口由 ai-agent 或回写 payload 携带，opendata 不做二次 LLM 调用。 |
| ✅ 可直接落地 | 监管/法律事件 | `regulatory_event` | 同上。 |
| ✅ 可直接落地 | 热门话题涌现 | `topic_emergence` | 同上。 |
| **财报 → 扩散事件（对应 event-decomposition.md §3.8）** | | | |
| ✅ 可直接落地 | 财报预告 | `earnings_preview` | `EarningsReleaseScheduleJob` 已存在；D 类，**不建 Handler**，直接 `publishDiffusion` + `directPush=true` |
| ✅ 可直接落地 | 财报快讯 | `earnings_flash` | `EarningsService.maybeSendEarningsFlashReadyEvent` 已有触发链路；D 类，**不建 Handler**，直接 `publishDiffusion` |
| ✅ 可直接落地 | 电话会纪要 | `earnings_call_ready` | `EarningsService.saveTranscriptRawAndSendEvent` 已有触发链路；D 类，**不建 Handler**，直接 `publishDiffusion` |
| ⏸️ 暂不实现 | 业绩指引变化 | `guidance_change` | 电话会纪要指引提取依赖 ai-agent，本期不接入 Proactive 扩散；财报域仅保留快讯/纪要/预告 |
| ⚠️ 需接入外部 API | 分红/拆股事件 | `dividend_event` | `DividendSplitSyncJob` + **`DividendSplitHandler`**（D 类：管内 `motion_dividend_split_detected` → 出站 `dividend_event`） |
| **13F 机构持仓 → 扩散事件（对应 event-decomposition.md §3.9）** | | | |
| ✅ 可直接落地 | 大佬新建仓 | `13f_new_position` | `mixture` `CikPositionServiceImpl.processCikPositionSync` 已有 filing 处理链路；D 类，mixture **自建** `messageTopic` 扩散栈 → ingress，不走 opendata Handler |
| ✅ 可直接落地 | 大佬加仓 | `13f_increase` | 同上。 |
| ✅ 可直接落地 | 大佬减仓 | `13f_decrease` | 同上。 |
| ✅ 可直接落地 | 大佬清仓 | `13f_exit` | 同上。 |
| ✅ 可直接落地 | 机构集中度事件 | `institutional_concentration` | 以 filingPeriod 窗口内对标的聚合机构数量与净变动方向；ONS 持久化保证不丢事件。 |
| **研报 → 扩散事件（对应 event-decomposition.md §3.10）** | | | |
| ✅ 可直接落地 | 新研报发布 | `research_new` | `OpenDataThirdSourceListener` 扩展 + **`ResearchHandler`**（D 类：管内 `research_third_source_received` → 出站 `research_new`） |
| ⏸️ 暂不实现 | 目标价调整 | `research_target_change` | 暂不实现。 |
| ⏸️ 暂不实现 | 评级变动 | `research_rating_change` | 暂不实现。 |
| ⏸️ 暂不实现 | 首次覆盖 | `research_initiation` | 暂不实现。 |
| **Pillar 评级 → 扩散事件（对应 event-decomposition.md §3.11）** | | | |
| ⏸️ 暂不实现 | Pillar 评级升/降 | `pillar_score_change` | 本期不进入 Proactive 扩散；**删除**现网 `PillarThemeRankBuilderImpl.publishRatingPillarRankChanged` 及 `TickEventType.RATING_PILLAR_RANK_CHANGED` 推送逻辑。 |
| ⏸️ 暂不实现 | Pillar 排名变动 | `pillar_rank_change` | 同上。 |
| **AI Pick → 扩散事件（对应 event-decomposition.md §3.12）** | | | |
| ✅ 可直接落地 | AI 精选发布 | `ai_pick_published` | `mixture` `OpportunityServiceImpl` 现网 tick → **mixture** `EventDiffusionIngressService.ingest` + 自建 `messageTopic` 扩散栈；删除两侧 `TickEvent*`。 |

---

### 4.3 Price 类事件

Price、Volume 与组合类事件统一复用行情更新、Redis OHLCV 与 market_data 做快照判断，不按单个 `event_type` 拆独立出站链路。

统一实现流程：

1. 在行情更新成功边界收集当前价格、前收、开盘价、成交量、窗口基准价等事实。
2. 统一补齐同一份市场快照，避免对单个事件重复查数。
3. 在同一轮规则计算中产出 Price / Volume / Price+Volume 事件。
4. 命中后的事件统一转换为 `ProactiveEvent`。

#### 4.3.1 单股涨跌幅异动（`price_change`）

- **判断逻辑**
  - 输入：ticker 的窗口起止价（或最新价与基准价）
  - 计算：`change_pct = (price_now - price_base) / price_base * 100`
  - 触发：`abs(change_pct) >= threshold_pct(window)`
  - 输出：
    - 基础 `dimensions` 继承公共上下文（见 **§4.1**）
    - `metrics.change_pct`, `metrics.price`
    - `event_type=price_change`；窗口写入 `metrics.window_seconds` / `metrics.change_pct`（见 event-decomposition §3.2）

- **系统改动**
  - **实现方案（按 window 拆分，口径统一）**
    - **`1d`**：使用 `previous_close` 与 `current_price` 计算
    - **`1h/4h`**：使用分钟/15 分钟价格序列作为窗口基准价
      - 价格序列由 `org.opensocial.opendata.server1.business.stock.event.listener.StockPriceRecordEventListener` 落 Redis
    - **`1w/1m`**：使用已落库/已缓存的日线 OHLCV 作为窗口基准价（以窗口起点 close 为基准）
  - **系统接入点**
    - 复用现有行情事件与 Redis/日线窗口数据，补齐窗口基准价后判断 `price_change`
  - **对外输出字段**
    - `metrics.change_pct`, `metrics.price`, `metrics.price_base`, `metrics.window_seconds`
    - 基础 `dimensions` 继承公共上下文（见 **§4.1**）

#### 4.3.2 52周新高/新低（`price_52w_extreme`）

- **判断逻辑**
  - 输入：ticker 近 52 周最高/最低价（可由日线聚合表提供）
  - 触发：`price_now >= high_52w` 或 `price_now <= low_52w`

- **系统改动**
  - **驱动机制**
    - **主驱动**：`StockPriceUpdatedEvent`（行情更新事件）到达时触发判定与产出
      - 发布位置（已存在）：`org.opensocial.opendata.server1.business.stock.spi.StockMarketDataSpi`
      - 发布位置（已存在）：`org.opensocial.opendata.server1.business.stock.schedule.StockWsPushJob`
      - 发布位置（已存在）：`org.opensocial.opendata.server1.business.stock.schedule.StockTrendingListJob`
  - **实现方案**
    - 以 stock market_data 的 `high52W/low52W` 为权威字段进行判定
    - 若字段缺失，则需要补齐 52w 极值的计算与落库（数据层能力）
  - **系统接入点**
    - 复用现有 market_data 字段，在行情更新时直接判定是否触发 52 周新高/新低
  - **数据补齐点**
    - `price_now`：
      - 优先：`StockPriceUpdatedEvent.currentPrice`
      - 若缺：本次规则跳过并记录缺失指标，不在高频事件中逐条远程查询
    - `high52W/low52W`：
      - stock market_data 字段（由 `StockMarketDataSpi` enrich/落库）
  - **对外输出字段**
    - `metrics.price`, `metrics.high_52w`, `metrics.low_52w`

#### 4.3.3 缺口事件（`price_gap`）

- **判断逻辑**
  - 输入：当日开盘价 `open_price` 与前收 `prev_close`
  - 计算：`gap_pct = (open_price - prev_close) / prev_close * 100`
  - 触发：`abs(gap_pct) >= gap_threshold_pct`
  - 输出：`metrics.gap_pct`, `metrics.price=open_price`

- **系统改动**
  - **实现方案**
    - 需要确保事件判定时可获取到“当日开盘价 open”与“前收 previous_close”
    - `open` 可来源于当日 OHLCV（Redis/ES/日线数据），`previous_close` 来源于市场数据
  - **系统接入点**
    - 复用当日 OHLCV 与前收数据，补齐后判断 `price_gap`
  - **对外输出字段**
    - `metrics.gap_pct`, `metrics.open`, `metrics.previous_close`

#### 4.3.4 关键价位突破（`price_breakout`）

- **判断逻辑**
  - 输入：关键价位集合（支撑/压力），以及当前价格
  - 触发：`price` 上穿压力位或下破支撑位（需含"确认"逻辑：收盘确认或连续 N 根确认）
  - 输出：`metrics.level_price`, `metrics.price`

- **系统改动**
  - **实现方案（需指定关键价位来源）**
    - 关键价位可以来自：TA 计算产物、回撤/斐波那契水平、或独立的支撑/压力位服务
    - 本设计建议以“可解释且可复现”的规则产物作为来源，并在事件中回填 `level_id/level_price/level_source`
  - **系统接入点**
    - 复用现有 fib/关键价位结果，补齐价位来源与确认信息后判断 `price_breakout`
  - **对外输出字段**
    - `metrics.level_id`, `metrics.level_price`, `metrics.level_source`, `metrics.price`

### 4.4 Volume 类事件

#### 4.4.1 放量突破（`volume_surge`）

- **判断逻辑**
  - 输入：当前窗口成交量 `vol_now`，20 日均量 `vol_avg20`
  - 计算：`volume_ratio = vol_now / vol_avg20`
  - 触发：`volume_ratio >= ratio_threshold`（分级：2x/3x/5x）

- **系统改动**
  - **实现方案**
    - 提供 `vol_avg20`（或等价的均量指标）作为事件判定基线，并在事件中输出 `metrics.volume_ratio`
    - 均量指标的来源可以是：
      - stock market_data 中的均量字段（如 `averageVolume10D/averageVolume3M`）
      - 或通过日线 OHLCV 聚合计算得到的 20D 均量（推荐口径）
  - **实现逻辑**
    - 补齐当前成交量与均量基线后，统一计算 `volume_ratio` 并判定 `volume_surge`
  - **对外输出字段**
    - `metrics.volume`, `metrics.avg_volume`, `metrics.volume_ratio`, `metrics.avg_volume_window`

#### 4.4.2 异常成交量（`volume_anomaly`）

- **判断逻辑**
  - 输入：成交量序列，均值与标准差或分位数
  - 触发：`zscore >= z_threshold` 或 `percentile >= p_threshold`

- **系统改动**
  - **实现方案**
    - 提供至少一种“可解释”的异常度量方法并落到 `metrics`：
      - `volume_zscore`（基于历史窗口的均值/方差）
      - 或 `volume_percentile`（分位数）
      - 或 `volume_ratio`（对均量的倍数）
    - `event_type=volume_anomaly` 的触发条件应可配置（不同市场/不同市值区间阈值不同）
  - **实现逻辑**
    - 补齐历史成交量序列后，按 z-score / percentile 等统一口径判断 `volume_anomaly`

#### 4.4.3 缩量（`volume_shrink`）

- **判断逻辑**
  - 触发：`volume_ratio <= low_threshold`

- **系统改动**
  - **实现方案**
    - 与 `volume_surge` 使用同一套基线与 `volume_ratio` 口径，只是在阈值上使用低阈值（如 `<= 0.5`）
  - **实现逻辑**
    - 复用 `volume_surge` 的同一套基线与计算逻辑，仅调整触发阈值方向

### 4.5 Price + Volume 组合类事件

#### 4.5.1 价量共振（`price_volume_resonance`）

- **判断逻辑**
  - 输入：同 ticker 在窗口内的 `price_change` 与 `volume_surge`
  - 触发：两者在窗口内共现（默认 window=4h）

- **系统改动**
  - **实现方案**
    - 统一在同一时间窗口内计算并判定：
      - `change_pct(window)` 达到阈值
      - `volume_ratio(window)` 达到阈值
    - 输出同一条事件 `price_volume_resonance`，并回填用于解释的窗口与阈值
  - **系统接入点**
    - 在同一 snapshot 内同时判断价格异动与量能放大，满足共振条件后生成 `price_volume_resonance`

#### 4.5.2 价量背离（`price_volume_divergence`）

- **判断逻辑**
  - 输入：价格创阶段新高/新低标记 + `volume_ratio` 趋势
  - 触发：
    - 价格新高但 `volume_ratio` 下降到低等级
    - 或价格下跌但 `volume_ratio` 升到高等级

- **系统改动**
  - 需要“阶段极值标记”指标（可复用 52w/ATH 或短周期高低点）
  - **实现方案**
    - 定义可复现的背离口径（至少包含）：
      - 价格侧：阶段新高/新低（基于窗口 OHLCV 极值）
      - 量能侧：同窗口 `volume_ratio` 或量能趋势指标
    - 触发：价格创新高但量能走弱，或价格走弱但量能走强
  - **系统接入点**
    - 在同一规则中同时判断阶段极值与量能趋势，满足背离条件后生成 `price_volume_divergence`

### 4.6 TA 类事件

TA 类事件复用现有 TA 计算结果，不重新建设一套独立指标链路。

#### 4.6.1 TA 信号（全部）

- **实现逻辑**
  - 沿用现有 OHLCV + TA 指标计算结果，在已有信号产出成功边界补齐扩散所需字段
  - 将粗粒度 TA 结果统一映射为 `ta_macd_cross`、`ta_rsi_extreme`、`ta_ema_cross`、`ta_bb_breakout`、`ta_kdj_extreme`、`ta_atr_surge`、`ta_vwap_cross`、`ta_obv_divergence`、`ta_adx_signal`、`ta_outlook_bullish`、`ta_outlook_bearish` 等（见 event-decomposition §3.5）
  - 对外统一补齐 `event_category=ta_signal` 与对应 `metrics`

### 4.7 Theme 类事件

#### 4.7.1 板块日涨跌幅事件（`theme_change`）

- **实现逻辑**
  - 复用现有主题聚合结果，在聚合完成后直接读取主题涨跌幅指标
  - 命中阈值后生成 `theme_change`（日涨跌幅写入 `metrics.theme_change_pct` 等，见 event-decomposition §3.6）

#### 4.7.2 板块轮动事件（`sector_rotation`）

- **实现逻辑**
  - 在现有主题涨跌幅与市值聚合基础上补齐成分股成交量汇总
  - 结合强弱变化与量能变化判断是否发生板块轮动

### 4.8 News 类事件

#### 4.8.0 ai-agent 集成（仅 mixture 新闻，异步 MQ）

**原则：** Proactive 扩散链路中，**只有 mixture 新闻**需要调用 ai-agent；财报纪要总结、Theme Summary、Pillar 解释等**现有** `AiAgentProducer` 用途**不变**，但**不得**用于产出 `guidance_change` 或 Pillar Proactive 事件。

**ai-agent 异步任务 Topic（与扩散 Topic 无关）：**

| 系统 | 配置键 | Java 字段 | 发送类 | 说明 |
|------|--------|-----------|--------|------|
| **mixture** | `mixture.ons-ai-task-topic` | `MixtureProperties.onsAiTaskTopic` | `mixture...AiAgentProducer` | Proactive News（`NEWS_PROACTIVE_CLASSIFY`）与现网 `AGENT_REPORT_THINKING` 等均走此 Topic |
| **opendata** | `opendata.ons-news-ai-task-topic` | `OpendataProperties.onsNewsAiTaskTopic` | `opendata...AiAgentProducer` | 财报/Theme/Stock 等多语言等任务；**不参与** mixture News Proactive 扩散 |

各环境通常将上述配置指向**同一物理 ONS Topic**（如 dev：`T_AI_AGENT_TASK_REQ_OSP_DEV`），由 Nacos 约定；**不要**与 `message-topic`（事件扩散管内）或 `ons-proactive-event-topic`（tracker 出站）混淆。

结果 Topic：`MixtureProperties.onsAiTaskResultTopic`（配置键 `mixture.ons-ai-task-result-topic`）/ opendata `onsNewsAiTaskResultTopic`（财报等，**不参与** News Proactive）→ ai-agent 投递结果后，mixture **`AiTaskResultListener`** 内 `NEWS_PROACTIVE_CLASSIFY` 分支 → `ingress.ingest` → `messageTopic`（见步骤 3–4）。

| 步骤 | 系统 | 动作 |
|------|------|------|
| 1 | **mixture** | `OpendataEsSourceListener.handleAfterCreate` 成功且 level≠LOW → **Dubbo** `listApprovedTopics`（已审核 `tracker.topics`，**可为空**）→ `taskParams.allowedTopics` → `AiAgentProducer` → **`onsAiTaskTopic`** |
| 2 | **ai-agent** | 输入含 **allowedTopics**（优先选用）+ 格式约定；输出 `event_type`、`dimensions.topic`（**snake_case id**；可含配置外新 topic；未命中 `{}`）→ **`onsAiTaskResultTopic`** |
| 3 | **mixture** | `AiTaskResultListener` 透传 ai-agent 返回的 `dimensions.topic`（格式由 Prompt 约束）；无 topic 则不 ingress → `DiffusionEventDTO` → `publishDiffusion` |
| 3b | **edgen-tracker** | 消费出站事件后，将 `source.topic` 中**不在** `tracker.topics` 的 id **去重写入 Redis 待审核**；管理端审核通过后写入 MSE `tracker.topics`（**待实施**） |
| 4 | **mixture** | `publishDiffusion(messageTopic)` → `MixtureDiffusionListener` 无 Handler → `publishProactive(onsProactiveEventTopic)` |

**opendata 不参与** mixture News 的 Proactive 扩散；`NewsSourceHandler` 方案**废弃**。

News 类事件主逻辑（扩散层）：

1. mixture 从 `OpendataEsSourceMessage` 提取标题、摘要、正文、ticker/theme、topic、market 等，写入 `TaskDTO.taskParams`。
2. ai-agent 异步判断扩散价值与 `event_type`（见下表出站名）。
3. mixture ingress 对白名单、置信度、主体维度校验后 `publishDiffusion` → 出站 `ProactiveEvent`。

约束如下：

- `event_type` 只能取 News 白名单中的既定类型，不能由模型自由扩展。
- `dimensions.topic`：**id 格式**由 **ai-agent Prompt** 约定（小写 snake_case，与 `tracker.topics` 一致）。**已审核**列表经 Dubbo `listApprovedTopics` 注入 `allowedTopics`（优先选用，**允许为空**）；**新 topic** 可出现在事件上，由 **edgen-tracker** 入站去重写入 Redis 待审核，审核通过后并入 MSE `tracker.topics`。**mixture 不校验 topic**（透传模型输出）。
- `dimensions` 必须能回溯到原始新闻字段或明确的分类结果。
- ai-agent 返回空对象 `{}` 时表示未命中，不发布事件。
- News **D 类** 必须经 `publishDiffusion(messageTopic)` → `MixtureDiffusionListener` → `terminalDispatch`（与 Task 16 测试一致，禁止 ingress 直跳 `publishProactive` 绕过管内）。
- `AiTaskResultListener`：在**现网** Listener 内 `switch(taskType)` 增加 `NEWS_PROACTIVE_CLASSIFY` 分支（不新建并行消费组）。

#### 4.8.1 Ticker 相关新闻 / Theme 相关新闻（`news_ticker` / `news_theme`）

- **判断逻辑**
  - 输入：`OpendataEsSourceMessage` 中的 `contents`、`symbol/midSymbol/lowSymbol`、`categories`、`markets`、`reportTags`
  - 触发：存在明确 ticker/theme 主体，且大模型或规则确认该新闻具备扩散价值
  - 输出：基础 `dimensions` 继承公共上下文；事件特有维度为 `dimensions.topic=["news"]`

- **实现逻辑**
  - mixture 投递 `NEWS_PROACTIVE_CLASSIFY` 任务；ai-agent 命中后回写 `news_ticker` / `news_theme`（主体字段来自任务参数 + 模型 dimensions）

#### 4.8.2 情绪转向事件（`sentiment_shift`）

- **判断逻辑**
  - 输入：同一主体（ticker/theme/topic）的当前新闻内容，以及历史窗口内已发布新闻事件的情绪/影响方向
  - 触发：大模型判断当前新闻相对历史语境出现明显情绪方向变化，且置信度达到阈值

- **实现逻辑**
  - 由 ai-agent 在 `NEWS_PROACTIVE_CLASSIFY` 任务内完成；回写 `sentiment_shift` 时 **mixture** ingress 校验

#### 4.8.3 宏观事件 / 地缘政治事件 / 监管法律事件 / 热门话题涌现（`macro_event` / `geopolitical_event` / `regulatory_event` / `topic_emergence`）

- **判断逻辑**
  - 输入：新闻标题、摘要、正文、categories、reportTags、markets
  - 触发：大模型判断新闻属于宏观/监管/地缘政治/新兴 topic 中的一类，且置信度达到阈值

- **实现逻辑**
  - ai-agent 在 mixture 发起的同一任务中分类；**mixture** ingress 校验分类结果、置信度和主体维度

### 4.9 Earnings 类事件

#### 4.9.1 财报快讯（`earnings_flash`）

- **实现逻辑**
  - 复用现有财报快讯成功边界，将事件统一映射为 `earnings_flash`

#### 4.9.2 电话会纪要（`earnings_call_ready`）

- **实现逻辑**
  - 复用现有 transcript 保存成功边界，将事件统一映射为 `earnings_call_ready`

#### 4.9.3 财报预告（`earnings_preview`）

- **实现逻辑**
  - 复用已有财报定时任务框架，按 `reportDate - today` 是否命中提醒天数生成事件

#### 4.9.4 业绩指引变化（`guidance_change`）⏸️ 暂不实现

本期不产出 `guidance_change` Proactive 事件；不新增财报域 ai-agent 指引提取任务。现有 `EarningsService.sendAiAgentSummaryTask`（电话会摘要）**保留**，仅服务 mixture 机会页，不接入扩散管线。

#### 4.9.5 分红/拆股事件（`dividend_event`）

- **实现逻辑**
  - 定时任务轮询分红日历、拆股日历，写入本地去重表
  - 新记录经管内 `motion_dividend_split_detected` 检测后，出站产品 `event_type` 为 **`dividend_event`**（`DividendSplitHandler` D 类映射，见 event-decomposition §3.8）

### 4.10 13F 类事件

#### 4.10.1 大佬新建仓 / 大佬加仓 / 大佬减仓 / 大佬清仓（`13f_new_position` / `13f_increase` / `13f_decrease` / `13f_exit`）

- **实现逻辑**
  - 以每期 filing 为边界，对比当前期与上一期持仓，识别新建仓、加仓、减仓、清仓
  - 对外统一输出机构主体、标的、申报日期、仓位变化量和权重等关键指标

#### 4.10.2 机构集中度事件（`institutional_concentration`）

- **实现逻辑**
  - 将同一标的在 filingPeriod 内的机构数量、仓位占比和净变动方向做聚合
  - 命中集中度阈值后生成 `institutional_concentration`

### 4.11 Research / AI Pick 类事件

#### 4.11.1 新研报发布（`research_new`）

- **实现逻辑**
  - 由 `OpenDataThirdSourceListener` 接收三方推送的研报消息（管内 `research_third_source_received`）
  - `ResearchHandler` 映射出站 `research_new` 并补齐主体维度与基础字段

#### 4.11.2 Pillar 评级 / 排名（`pillar_score_change` / `pillar_rank_change`）⏸️ 暂不实现

本期不接入 Proactive 扩散。实施时**删除**现网向 tick 推送 Pillar 评级变动的代码：

- `PillarThemeRankBuilderImpl.publishRatingPillarRankChanged` 整段逻辑及 `build()` 内调用
- 关联 `tickEventProducer.send(TickEventType.RATING_PILLAR_RANK_CHANGED, …)` 
- 若 `savePillarAgentReport` 仅服务于上述 tick 事件，一并删除或收敛为无 MQ 副作用

Pillar 主题排名写入 Redis（`theme_meta` / ZSet）**保留**，仅去掉「评级变动 → tick/Proactive」出站。

#### 4.11.3 AI 精选发布（`ai_pick_published`）

- **实现逻辑**
  - 复用现有 Alpha Pick 发布成功边界
  - 在精选结果落库或发布成功后直接生成 `ai_pick_published` 事件

---

### 4.12 Token 事件（补充：与 stock 事件同级的统一复用）

Token 侧事件的触发逻辑与 **§4.3 Price 类事件** 基本一致，仅替换基础数据源与对应 Listener。当前阶段优先沿用 stock 侧的判断口径与契约形状，不额外引入独立模型。

- **判断逻辑**
  - 输入：`TokenMarketDataUpdatedEvent`、token 市场快照、52w 数据
  - 触发：与 stock 侧一致，可复用 `price_change`、`price_52w_extreme`、`volume_surge` 等规则口径（产品名同 event-decomposition）
  - 输出：基础 `dimensions` 继承公共上下文；`metrics` 按具体 token 事件类型单独填充
- **系统接入点**
  - token 行情事件源：`org.opensocial.opendata.server1.business.token.event.TokenMarketDataUpdatedEvent`
  - 发布位置：
    - `org.opensocial.opendata.server1.business.token.spi.TokenMarketDataFetcherSpi#publishTokenMarketDataEvents(...)`
    - `org.opensocial.opendata.server1.business.token.schedule.TopMarketCapTokenFetchJob#publishTokenMarketDataEvents(...)`
  - token 52w 维护：迁移至 `Token52WeekPriceHandler`（ONS `token_52w_price_sync`，删除 `Token52WeekPriceEventListener`）

---

### 4.13 技术挑战与设计考量（跨域）

| 技术方面 | 设计决策 | 理由 |
|---------|---------|------|
| **高频行情** | ONS 持久化 + Handler 批量处理；RuleSet 禁止逐事件远程查询；Snapshot 优先事件字段 + Redis + 缓存 market_data | 控制延迟与超时风暴；ONS 持久化保证不丢事件 |
| **News / LLM** | LLM 产出候选 → mixture **`NewsEventTypeWhitelist`** + ingress 置信度 gate（详见 **§4.8**） | 防止自由文本污染 `event_type` |
| **出站 topic** | 各系统 Listener 在 `directPush=true` 时 `publishProactive(onsProactiveEventTopic)`；物理 Topic 可合并或拆分（§3.1.1） | 消费侧解析 JSON + `source_system` |
| **ONS 消费模式** | 多分区并行消费 + Handler 异步处理 | 水平扩展处理能力；避免单线程瓶颈 |
| **消息递归** | 内部递归通过 ONS Topic 自产自销；设置递归深度限制或去重机制防止无限循环 | 保证事件可靠循环的同时避免死循环 |

已在 **§4.3 及后续**展开各类事件的阈值与判断细节，本节仅保留跨域约束。

---

## 5. 非功能需求

| 类别 | 约束 |
|------|------|
| **投递频率（终端用户）** | **不在**扩散层建模为必选能力；由下游 tick/tracker/edgen-tick 承担合并与节流（参见范围 **§1**）。 |
| **幂等与主体维度** | `event_id` 为契约必填语义，`dimensions` 承担主体识别与消费侧检索（**§4.1**）。 |
| **可观测性** | 建议在 `OpenDataListener` / `MixtureDiffusionListener` / 各 Handler 侧打点：ONS 消费延迟、Handler 处理耗时、递归深度、`directPush` 命中数、ONS 发送结果（Phase 5 本期不做，见 plan）。 |
| **消息可靠性** | ONS 持久化保证消息不丢失；消费确认机制确保消息被正确处理；失败消息进入重试队列 |
| **水平扩展** | 可通过增加 ONS 分区和消费者实例提升处理能力；Handler 无状态设计支持并行处理 |


---

## 6. 实施计划

**工程实施以 [event-divergence-plan.md](./event-divergence-plan.md) 为准**（Phase 1–4 执行，Phase 5 可观测性本期不做）。本节仅保留逻辑阶段摘要。

### 6.1 阶段划分（与 plan 对齐）

| 阶段 | 任务摘要 | 验收要点 |
|------|----------|----------|
| **Phase 1** | 扩展 opendata `messageTopic` 上的 `OpenDataListener`；`EventDiffusionProducer`；ProactiveEvent 契约；**不新建** opendata 管内 Topic | 测试事件：发送 → 消费 → Handler/terminalDispatch → 递归或 `onsProactiveEventTopic` |
| **Phase 2** | 行情域 Handler + 规则引擎（B 类无独立 Handler） | `volume_surge` 等 product 事件出站 |
| **Phase 3** | Theme/财报/Research；**mixture** 独立栈 + News 结果 MQ | mixture 不依赖 opendata 扩散 API |
| **Phase 4** | 入口改 ONS；删 Spring `@EventListener`；删 Tick；RawEvent 契约测试 | 无 `TickEvent*`；下游消费 `onsProactiveEventTopic`；**§6.2** Listener 回归 |
| **Phase 5** | 可观测性（⏸️ 本期不做） | — |

**依赖**：下游具备 **`ProactiveEvent` v1** 解析能力（**无** `priority` 字段；RawEvent.`priority` 由 tracker 按 `event_type` 派生，见 plan Task 27）后再切换流量。

### 6.2 原 EventListener 回归测试范围

Phase 4 删除的 Spring `@EventListener` 与替代 Handler 一一回归，同输入下副作用与现网等价。ONS 发布顺序约束见 [plan §5.1](./event-divergence-plan.md#51-stock--token-迁移对照与-ons-执行顺序强制)（实现侧，**不要求**单独顺序类单测）。

| 删除的 Listener | 替代 Handler | 管内 `event_type` |
|-----------------|--------------|-------------------|
| `StockPriceRecordEventListener` | `StockPriceRecordHandler` | `stock_price_record` |
| `ThemeMarketDataProcessor`（`@EventListener`） | `ThemeMarketDataRefreshHandler` | `theme_market_data_refresh` |
| `StockRankingEventListener` | `StockRankingHandler` | `stock_ranking_sync` |
| `StockEsSyncEventListener` | `StockEsSyncHandler` | `stock_es_sync` |
| `StockTaEventListener` | `StockTaHandler` | `stock_ta` |
| `TokenRankingEventListener` | `TokenRankingHandler` | `token_ranking_sync` |
| `TokenEsSyncEventListener` | `TokenEsSyncHandler` | `token_es_sync` |
| `TokenTaEventListener` | `TokenTaHandler` | `token_ta` |
| `Token52WeekPriceEventListener` | `Token52WeekPriceHandler` | `token_52w_price_sync` |

**回归测试策略（强制分层，禁止双跑 Spring 链）：**

| 层级 | 手段 | 验证点 |
|------|------|--------|
| **L1 单测** | 各 `*Handler` Mock 单测（`StockHandlerParityTest` / `TokenHandlerParityTest` 或等价类） | 与原 Listener 相同输入下，调用相同 Service、相同标志位（`skipRankingUpdate`、`fromWebsocket` 等） |
| **L2 集成/预发** | 真 ONS 或冒烟链路 + **日志 grep**（下表） | 副作用异步完成后出现对应成功日志；**不**引入统一 `Diffusion side effect done` 类汇总日志 |

**成功日志 grep 对照（L2 佐证；跳过路径不打成功日志）：**

| 管内 `event_type` | Handler | 成功日志关键字（`grep` / 日志平台） | 备注 |
|-------------------|---------|-------------------------------------|------|
| `stock_price_record` | `StockPriceRecordHandler` | `processPriceHistory:` | 异步入口；无单独 `finished` 行；休市等分支可能提前 return |
| `theme_market_data_refresh` | `ThemeMarketDataRefreshHandler` → `ThemeMarketDataProcessor` | `Theme market data refreshed:` | 限流跳过为 `Theme market data refresh skipped` |
| `stock_ranking_sync` | `StockRankingHandler` | `Stock ranking refresh finished` | `skipRankingUpdate` 时为 `Skip ranking update for stock` |
| `stock_es_sync` | `StockEsSyncHandler` | `Stock ES sync event published` | — |
| `stock_ta` | `StockTaHandler` | `Stock TA processing listener processed event asynchronously` | 窗口/锁跳过为 `Skip Stock TA calculation` |
| `token_ranking_sync` | `TokenRankingHandler` | `Token ranking refresh finished` | `skipRankingUpdate` 时为 `Skip ranking update for token` |
| `token_es_sync` | `TokenEsSyncHandler` | `Token ES sync event published` | — |
| `token_ta` | `TokenTaHandler` | `Token TA processing listener processed event asynchronously` | 窗口/锁跳过为 `Skip Token TA calculation` |
| `token_52w_price_sync` | `Token52WeekPriceHandler` | `Updated ES and cache with 52 week price` 或 `Price broke 52 week range, updated ES` | 首次拉取 CoinGecko 为 `Fetched 52 week price from Coingecko` |

各 Handler 入口均有 `Diffusion handler consume, handler=...`；仅表示消费开始，**不能**作为副作用完成依据。

**示例（预发日志）：**

```bash
# Stock 价量管线（按 symbol 过滤）
grep -E 'processPriceHistory:|Theme market data refreshed:|Stock ranking refresh finished|Stock ES sync event published|Stock TA processing listener processed event asynchronously' app.log

# Token 管线（按 tokenId 过滤）
grep -E 'Theme market data refreshed:|Token ranking refresh finished|Token ES sync event published|Token TA processing listener processed event asynchronously|Updated ES and cache with 52 week price|Price broke 52 week range' app.log
```

## 7. 未来增强（可选）

- **复合事件 / 事件发现机制**：模板驱动、图谱扩散等产品能力仍在 **`design.md`** 规划范围，**不由本文扩散流水线章节承载**。


---

## 验收标准

| 编号 | 验收项 | 可验证标准 |
|------|--------|------------|
| A1 | 事件结构可用于下游交互 | 文档给出 `ProactiveEvent v1` JSON 形状、字段约束、RawEvent 兼容映射 |
| A2 | 每个事件有判断逻辑 | **§4.2 落地可行性标记**中的每个 `event_type` 在 **§4.3 及后续**有可落地的判断逻辑说明 |
| A3 | 工程可定位 | 文档按事件类别给出实现逻辑、数据依赖与出站约束，工程落点可据此映射到对应领域模块 |
| A4 | 业务层职责清晰 | 业务层只负责发布原始主事件到 ONS；递归与出站由各系统 Listener（opendata：`OpenDataListener`；mixture：`MixtureDiffusionListener`）+ Handler 调度 |
| A5 | 规则集中化 | price/volume/price_volume 类事件统一由 Handler 处理，不按单个 event_type 分散新增 publisher |
| A6 | 高频行情可控 | 核心规则链中禁止逐事件远程查询，统一依赖 Snapshot 与缓存；ONS 持久化保证不丢事件；递归链路具备明确终止条件或等价保护 |
| A7 | News 事件判断可控 | News 类候选事件必须经过 event_type 白名单、置信度阈值、维度来源校验和去重（详见 **§4.8**） |
| A8 | 无未完成标记 | 全文不包含 TBD/TODO/待确认/占位符 |
| A9 | 跨域技术挑战可追溯 | **§4.13** 给出高频行情、News/LLM、出站 topic、ONS 消费模式、消息递归的设计决策与理由，并与各事件实现细则互补 |
| A10 | ONS 可靠性保证 | 消息持久化、应用重启不丢消息；背压由 ONS 队列缓冲，不再出现线程池队列满丢事件问题 |
| A11 | 原 EventListener 行为等价 | **§6.2** 所列 Listener→Handler 回归通过 |
