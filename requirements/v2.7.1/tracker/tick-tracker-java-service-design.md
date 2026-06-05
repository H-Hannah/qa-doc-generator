# Proactive Tracker Java 服务技术规格文档

## 1. 设计背景与目标

### 1.1 背景
随着业务发展，原有的 Python 服务 `edgen-tick` 逐渐暴露出性能和扩展性瓶颈。为了承载更复杂的 Proactive Tracker 需求，包括大规模用户召回、算法打分、定时任务追踪等，现计划新建一个 Java 服务来统一承载相关业务逻辑。

### 1.2 核心目标
1. **统一事件管线**：接收归一化后的事件，支持系统级 Proactive 和用户级 Tracker 匹配。
2. **高效用户召回**：支持基于 Tracker 条件的精准召回和基于活跃度的全量召回。
3. **高性能评分机制**：优化算法打分流程，支持大规模用户并发预测。
4. **可靠定时任务**：实现基于用户意图的定时任务发现、调度与执行。
5. **高可扩展架构**：模块化设计，支持规则、过滤器、评分策略的灵活扩展。

---

## 2. 整体架构设计

### 2.1 架构图

```mermaid
graph TB
    subgraph Upstream["上游系统"]
        OD["Opendata (行情/异动)"]
        MIX["Mixture (宏观/研报)"]
        ED["Event Discovery (复合事件)"]
    end

    subgraph JavaService["Proactive Tracker Java Service"]
        direction TB
        MQ_IN["MQ Consumer (normalized.events)"]
        
        subgraph Pipeline["事件处理主流程"]
            VAL["Event Validator (模板校验)"]
            STRAT["Strategy Match<br/>(delivery_strategies)"]
            ES["Entity Stream Append<br/>(entityStreamAppend)"]
            
            subgraph Recall["用户召回层"]
                TR["Tracker Recall (MatchEngine)"]
                AR["Active User Recall (edgen_event 2天活跃)"]
            end
            
            subgraph Filter["过滤与筛选层"]
                PRE_FILTER["预筛选 (userId/KSocial/KMember/VIP)"]
            end
            
            subgraph Scoring["算法预测层"]
                SCORE_OPT["Algorithm Scoring (批量)"]
                ALGO_CLI["Algorithm Client"]
            end
            
            FREQ["频控过滤 (5层并发)"]
            
            GATE["Gate Decision (阈值/必推)"]
            DEL["Delivery (搭车+去重+投递)"]
            
            DROP["丢弃<br/>(无匹配策略)"]
        end

        subgraph TrackerFlow["Tracker 管理与调度"]
            T_API["Tracker CRUD Dubbo"]
            T_DB[("OTS 表")]
            SCHEDULER["ScheduleTriggerCalculator"]
            DELAY_Q["ONS 延时队列"]
        end

        subgraph BriefStream["Tracker 产品侧 AI 文案"]
            APP["App / Web"]
            AI_SSE["ai-agent<br/>GET /v2/ai/chat/completions<br/>SSE Stream"]
        end
    end

    subgraph Downstream["下游系统"]
        PX["Perplexica (研究+投递)"]
        AI["AI Service (任务执行)"]
        KN["knotify (卡片推送)"]
    end

    APP -->|"type=TRACKER_HEADER_SUMMARY"| AI_SSE
    APP -->|"type=TRACKER_CATCH_UP_STREAM"| AI_SSE
    AI_SSE -.->|"Dubbo 拉上下文<br/>（Tracker/Record）"| T_API

    OD & MIX & ED --> MQ_IN
    MQ_IN --> VAL
    VAL --> STRAT
    STRAT -->|命中策略| ES
    STRAT -.->|无匹配| DROP
    ES --> TR & AR
    TR & AR --> PRE_FILTER
    PRE_FILTER --> SCORE_OPT
    SCORE_OPT --> ALGO_CLI
    ALGO_CLI --> FREQ
    FREQ --> GATE
    GATE --> DEL
    DEL --> PX
    PX --> KN

    T_API --> T_DB
    T_API --> BRIEF
    BRIEF --> AI
    SCHEDULER --> T_DB
    SCHEDULER --> DELAY_Q
    DELAY_Q --> AI
```

### 2.2 策略匹配（delivery_strategies）

事件通过模板校验后，必须先在本管线内解析得到 **唯一生效的一条** `delivery_strategies` 策略记录（第一版可从内存加载的配置清单匹配；后续可为数据库）。匹配维度至少包含当前事件的 **`event_category`、`event_name`**（及其他可选条件见 **§3.1**）。

- **命中**：将 **`event_name`** 绑定到本次流水线上下文，后续召回、`recall_rule`、`presentation_rules`、`allowed_actions`、`allowed_merge_event_names`、频控分流等均使用该策略。
- **未命中**：**整条事件流水线终止**，不落召回、不打分、不投递；记录审计日志（含 `event_id`）便于排查「上游发布了暂无策略承接的事件」。

### 2.3 核心处理时序图

以下时序图展示了从接收到事件开始，经历去重、匹配、双路召回、特征补充、打分、频控、携带合并，直到最终投递的完整流转机制。

```mermaid
sequenceDiagram
    autonumber
    participant MQ as 上游 MQ
    participant Java as Proactive Java 服务
    participant DB as 阿里云OTS (Tablestore)
    participant Redis as Redis (缓存/去重/频控)
    participant Edgen as edgen_event
    participant Social as opensocial / memory
    participant Algo as 算法打分服务
    participant Push as 下游 (knotify/Perplexica)

    MQ->>Java: 接收标准化 TrackerEvent
    Java->>Redis: 消费级去重校验 (SETNX event_id)
    Java->>Java: Schema 校验 & delivery_strategies 策略匹配
    Java->>Redis: 追加事件到实体事件流 (EntityStreamAppend)
    
    par 1. Tracker 召回
        Java->>DB: OTS多元索引(SearchIndex)粗筛候选 Tracker
        DB-->>Java: 返回候选列表
        Java->>Java: MatchEngine 内存精确求值 (多个 condition AND/OR 聚合)
    and 2. 活跃用户召回
        Java->>Edgen: 分页拉取活跃用户 (按 active_period 粒度桶)
        Edgen-->>Java: 返回活跃用户列表 (含 max_interactions_per_day)
    end
    
    Java->>Java: 双路合并去重 (Map userId → RecallUser, 保留 Tracker/Active 标记)
    
    Java->>Java: 预筛选：纯数字 userId + KSocial owner 校验 + 语言填充
    alt 策略要求 VIP
        Java->>KSocial: 批量查询 owner profiles
        KSocial-->>Java: 返回 owner 信息
        Java->>KMember: 检查非 Tracker 用户的会员身份
        KMember-->>Java: 返回批量会员状态
    end
    
    Java->>Algo: 批量 POST 请求算法打分 (event + users + allowed_actions)
    Algo-->>Java: 返回用户分数 (Score) 与 Target Scores
    
    Java->>Redis: 并发频控校验：全局日上限 → 策略日上限 → 令牌桶 → 全局短窗 → 策略短窗
    
    alt 高分但触发频控
        Java->>Redis: 写入可携带暂存池 (Pending Piggyback)
    end
    
    Java->>Java: Gate Decision (score > threshold OR trackerMatched)
    
    Java->>Redis: 读取暂存池 & 实体流可合并低优子事件
    Java->>Java: 按 allowedMergeEventNames 打包合并至 DeliveryEnvelope
    
    Java->>Redis: 用户级投递去重 (SETNX {eventId}:{userId}, 1天 TTL)
    
    opt 未重复投递
        Java->>Push: 组装 ProactiveDeliverItem 投递至 Perplexica
        Push-->>Perplexica: REST POST /api/agent/proactive/deliver
    end
```

### 2.4 基于流程引擎的核心代码模型 (类图)

系统的主流程采用**流程引擎（如 LiteFlow）或责任链模式**进行构建。通过「上下文（Context） + 节点（Handler） + 编排器」的三层模型，实现各模块高度解耦、可插拔及支持并行处理。

以下为基于 LiteFlow 框架设计的核心类图：

```mermaid
classDiagram
    %% 核心上下文 Context
    class EventProcessContext {
        -TrackerEventDTO event
        -DeliveryStrategyDTO strategy
        -Map~String, RecallUser~ recalledUsers
        -List~RecallUser~ filteredUsers
        -List~ScoredUser~ scoredUsers
        -List~DeliveryEnvelope~ finalDeliveries
        -boolean terminate
    }

    %% LiteFlow 基础类
    class NodeComponent {
        <<abstract>>
        +process() void
        +isAccess() boolean
        +getContextBean(Class) T
    }

    %% 具体的 Handlers (继承 NodeComponent)
    class EventValidateHandler {
        -RedisTemplate~String,String~ redisTemplate
        +process() void
    }
    
    class StrategyMatchHandler {
        -DeliveryStrategyService deliveryStrategyService
        +isAccess() boolean
        +process() void
    }

    class EntityStreamAppendHandler {
        -EntityEventStreamService entityEventStreamService
        +process() void
    }

    class TrackerRecallHandler {
        -MatchEngine matchEngine
        +isAccess() boolean
        +process() void
    }

    class ActiveUserRecallHandler {
        -EdgenEventGrpcClient edgenEventGrpcClient
        +isAccess() boolean
        +process() void
    }

    class MergeRecallResultHandler {
        +process() void
    }

    class PreFilterHandler {
        -KSocialReference kSocialReference
        -KMemberReference kMemberReference
        +process() void
        -isAllDigitsUserId(String) boolean
    }

    class AlgorithmScoringHandler {
        -AlgorithmReference algorithmReference
        -AlgorithmScoreAssembler algorithmScoreAssembler
        +process() void
    }

    class FrequencyControlHandler {
        -RedisRateLimiter redisRateLimiter
        -ProactiveTokenBucket proactiveTokenBucket
        -PiggybackPendingService piggybackPendingService
        -ExecutorService frequencyControlExecutor
        +process() void
        -passesFrequencyControl() boolean
    }

    class GateDecisionHandler {
        +process() void
    }

    class DeliveryHandler {
        -PerplexicaReference perplexicaReference
        -ProactiveDeliveryAssembler proactiveDeliveryAssembler
        -PiggybackPendingService piggybackPendingService
        -EntityEventStreamService entityEventStreamService
        +process() void
        -resolveAllowedMergeEventNames() List~String~
    }

    %% 数据实体类
    class TrackerEvent {
        +String event_id
        +String event_type
        +String event_category
        +Map dimensions
        +Map metrics
    }

    class DeliveryStrategy {
        +String event_name
        +JsonNode recall_rule
        +JsonNode presentation_rules
        +JsonNode allowed_actions
    }

    class RecallUser {
        +String userId
        +boolean isTrackerMatched
        +boolean isActiveMatched
        +String trackerId
        +String language
        +Float maxInteractionsPerDay
    }

    class ScoredUser {
        +String userId
        +double score
        +List~TargetScore~ targetScores
        +List~Action~ topActions
    }

    class DeliveryEnvelope {
        +String userId
        +ScoredUser scoredUser
        +boolean trackerMatched
        +String trackerId
        +List~NormalizedEventPayload~ piggybackCompoundSources
    }

    %% 关系映射
    NodeComponent <|-- EventValidateHandler
    NodeComponent <|-- StrategyMatchHandler
    NodeComponent <|-- EntityStreamAppendHandler
    NodeComponent <|-- TrackerRecallHandler
    NodeComponent <|-- ActiveUserRecallHandler
    NodeComponent <|-- MergeRecallResultHandler
    NodeComponent <|-- PreFilterHandler
    NodeComponent <|-- AlgorithmScoringHandler
    NodeComponent <|-- FrequencyControlHandler
    NodeComponent <|-- GateDecisionHandler
    NodeComponent <|-- DeliveryHandler

    %% Context 与实体关联
    EventProcessContext "1" *-- "1" TrackerEventDTO
    EventProcessContext "1" *-- "1" DeliveryStrategyDTO
    EventProcessContext "1" *-- "*" RecallUser
    EventProcessContext "1" *-- "*" ScoredUser
    EventProcessContext "1" *-- "*" DeliveryEnvelope

    %% Handlers 依赖 Context
    EventValidateHandler ..> EventProcessContext : Read/Write
    StrategyMatchHandler ..> EventProcessContext : Write
    TrackerRecallHandler ..> EventProcessContext : Write
    ActiveUserRecallHandler ..> EventProcessContext : Write
    PreFilterHandler ..> EventProcessContext : Read/Write
    AlgorithmScoringHandler ..> EventProcessContext : Read/Write
    FrequencyControlHandler ..> EventProcessContext : Read/Write
    GateDecisionHandler ..> EventProcessContext : Read/Write
    DeliveryHandler ..> EventProcessContext : Read
```

**类图设计要点说明**：
1. **`NodeComponent` 基类**：LiteFlow 框架的核心。所有的 `XxxHandler` 重写其 `process()` 方法实现业务逻辑；若需要中途阻断（如未命中策略或触发全局限流），可在代码中设置 Context 的 `terminate` 标志或重写 `isAccess()`。
2. **`EventProcessContext` (上帝对象)**：贯穿流水线的上下文，业务数据（如事件、策略、过滤后的用户集）随流程逐步丰富。各 Handler 只通过该对象进行输入输出，彻底解耦。
3. **外部服务依赖倒置**：每个 Handler 仅依赖其专属的 Client/Repo（如 `OTSClient`、`AlgorithmClient`），保证单一职责原则。
4. **支持并行与组合**：框架原生支持 `TrackerRecallHandler` 与 `ActiveUserRecallHandler` 等节点的并发执行（通过引擎 `WHEN` 关键字），执行完毕后再由 `MergeRecallResultHandler` 汇总去重。

#### 2.4.1 LiteFlow 规则配置（EL 编排）

以下与 **§3.2 事件处理主流程** 对齐：`normalized.events` 消费入口绑定链名 **`proactiveEventChain`**。组件 `id`（LiteFlow `@LiteflowComponent` 的 value）建议与 Handler 一一对应，便于检索与排障。

**主链 EL（顺序 + 双路召回并行）**：

```text
THEN(
  eventValidate,
  strategyMatch,
  WHEN(trackerRecall, activeUserRecall),
  mergeRecallResult,
  preFilter,
  algorithmScoring,
  frequencyControl,
  gateDecision,
  mergeAndPiggyback,
  delivery
);
```

**与 `recall_rule.recall_mode` 的配合**：EL 仍保持 `WHEN(trackerRecall, activeUserRecall)` 不变；`trackerRecall`、`activeUserRecall` 在 **`isAccess()`** 中读取命中策略的 **`recall_rule.recall_mode`**（§3.1.1），对未启用的通路直接跳过；缺省或非法值按 `both` 处理（实现时在校验层统一归一化）。

| 组件 `id` | 对应类 / 职责（与 §3.2 对齐） |
| :--- | :--- |
| `eventValidate` | `EventValidateHandler`：消费级去重、`event_id` Redis、Schema 校验 |
| `strategyMatch` | `StrategyMatchHandler`：`delivery_strategies` 唯一命中，未命中则终止整条链 |
| `trackerRecall` | `TrackerRecallHandler`：MatchEngine（OTS 初筛 + 内存精确求值） |
| `activeUserRecall` | `ActiveUserRecallHandler`：`edgen_event` 过去 2 天活跃用户 |
| `mergeRecallResult` | `MergeRecallResultHandler`：双路合并去重，保留 Tracker 命中标记 |
| `preFilter` | `PreFilterHandler`：owner、会员、硬规则等 |
| `algorithmScoring` | `AlgorithmScoringHandler`：并发单用户打分、`allowed_actions` |
| `frequencyControl` | `FrequencyControlHandler`：§4.2 全局 / 路径分流 / Signal RL |
| `gateDecision` | **Gate 决策**（可独立 `GateDecisionHandler`，或与 `DeliveryHandler` 内聚二选一）：分数阈值 + Tracker 必推 |
| `mergeAndPiggyback` | `MergeAndPiggybackHandler`：§3.1.2 高分被限暂存与可推时合并 |
| `delivery` | `DeliveryHandler`：用户级投递去重、`DeliveryEnvelope`、调用 `knotify` |

**可选节点**：若在初筛前需集中拉取 `UserBucketResponse` / opensocial / memory 等（见 §6.1），可在 `mergeRecallResult` 与 `preFilter` 之间插入，例如 `THEN(..., mergeRecallResult, userBucketCache, preFilter, ...)`。

**规则文件示例**（`resources/liteflow/proactive-event.el.xml`，实际路径以工程为准）：

```xml
<?xml version="1.0" encoding="UTF-8"?>
<flow>
  <chain name="proactiveEventChain">
    THEN(
      eventValidate,
      strategyMatch,
      WHEN(trackerRecall, activeUserRecall),
      mergeRecallResult,
      preFilter,
      algorithmScoring,
      frequencyControl,
      gateDecision,
      mergeAndPiggyback,
      delivery
    );
  </chain>
</flow>
```

**中途终止与跳过**：无策略、校验失败、消费去重命中等场景，在对应组件内设置上下文终止标志（或 LiteFlow 提供的结束语义），后续节点通过重写 **`isAccess()`** 读取 `EventProcessContext` 判断是否执行，避免为每种失败单独拆 `IF` 分支导致 EL 与业务条件重复。

**Tracker 定时任务（§3.3）**：与 MQ 事件管线分离，**不经过 LiteFlow 发现链**；在 Tracker CRUD 保存时计算 `next_trigger_time` 并投递 ONS 延时消息，消费侧 `DelayTaskConsumer` 校验状态/活跃度后触发 AI，循环任务在消费成功后续投下一次。

---

## 3. 核心流程与策略

### 3.1 策略管理与触达编排 (Strategy & Delivery Orchestration)

为了实现系统的高可扩展性和灵活的运营配置，新增策略表（`delivery_strategies` 或类似结构），在管理端进行统一的编排和配置。

**备注**：第一版开发时可将策略规则定义为 JSON 配置文件，在服务启动时加载至内存中读取使用；后续当业务需要通过运营管理端进行频繁介入和配置时，再将其迁移至数据库中维护。

#### 3.1.1 策略表核心维度设计
一个策略应包含以下四个核心维度：

1. **事件定义与模板 Schema**：
   - 绑定特定的 `event_id`、`event_name`、`event_category`、`source_system`。
   - 定义优先级 `priority` 权重。
   - 绑定下发的 Payload 模板结构（前端卡片解析所需的 Schema）。

2. **召回与过滤条件 (Recall Rules)**：
   - **召回通路**：`recall_rule` JSON 内子字段 **`recall_mode`** 控制仅 Tracker、仅活跃用户，或双路并行（取值见下表 `recall_rule` 说明）；管线在并行召回前解析，避免无效 RPC。
   - **身份与资产限制**：是否仅限会员（is_vip=true）。
   - **匹配数据源**：`match_source` (必须命中 `theme`, `ticker`, `topic` 等)。
   - **活跃周期与状态**：`active_period` (活跃周期数组，如2天内活跃)、`isOnchat` (用户是否当前处于对话中)。
   - **Tracker 限制**：最大可合并/触发的 tracker 数量限制等。

3. **渠道与展示规则 (Channel & Presentation)**：
   - 推送渠道的路由（App Push、In-App Message 等，具体视下游航博对接规范而定）。
   - 卡片的展示规则及动态参数填充。

4. **关联与可合并规则 (Allowed Merge Strategy)**：
   - 定义该事件策略作为“主条目”时，允许携带/合并哪些低优事件产生的“子条目” (`allowed_merge_event_names`)。

**`delivery_strategies` (策略配置表) 结构定义：**

| 字段名 | 类型 | 约束 | 说明 |
| :--- | :--- | :--- | :--- |
| `event_name` | VARCHAR(128) | PK | 绑定的具体事件名称/类型，全局唯一标识 |
| `status` | VARCHAR(20) | NOT NULL, INDEX | ACTIVE / INACTIVE / DRAFT |
| `priority` | VARCHAR(20) | NOT NULL | 优先级权重 (如 high, normal, low) |
| `event_category` | VARCHAR(32) | NOT NULL | 绑定的事件大类 (如 price_action, earnings) |
| `event_schema` | JSONB | NULL | 事件入站/载荷的校验与模板约定（如 JSON Schema 或内部 schema 版本与字段约束；可含过滤指标、来源系统等扩展），供 Validator 与运营配置对齐 |
| `recall_rule` | JSONB | NOT NULL | 召回与过滤条件 JSON。其中子字段 **`recall_mode`**（字符串枚举）控制用户召回通路：`tracker_only`（仅 MatchEngine / Tracker）、`active_user_only`（仅 edgen_event 活跃用户）、`both`（双路 `WHEN` 并行后 `mergeRecallResult` 合并去重）。**未配置或非法值**时实现按 **`both`** 处理（加载策略时归一化）。另有 is_vip、match_source（ticker/theme/topic 等）、active_period（数组）、isOnchat 等。解析后可将归一化后的 `recall_mode` 写入 `EventProcessContext`，`trackerRecall` / `activeUserRecall` 在 **`isAccess()`** 中按该值短路。 |
| `presentation_rules` | JSONB | NOT NULL | 渠道与展示规则 (对应维度3，如 航博路由, 卡片模板) |
| `allowed_actions` | JSONB | NULL | 允许的交互按钮配置 (透传给算法打分，选出 Top2) |
| `allowed_merge_event_names` | JSONB | NULL | 关联与可携带规则 (允许携带合并的其他低优先级 event_name 列表等) |
| `created_at` | TIMESTAMPTZ | NOT NULL | |
| `updated_at` | TIMESTAMPTZ | NOT NULL | |
| `created_by` | VARCHAR(64) | NOT NULL | 操作人 |

#### 3.1.2 “高分被限流转携带”机制
为最大化高价值事件的触达率，设计如下状态扭转机制：
1. 当某个事件经过计算，**算法打分（Score）满足阈值，但用户当前的推送频率（Token Bucket 或 Signal RL）已达上限**时，不直接丢弃该事件。
2. 将该高分事件及相关的卡片意图缓存至 **Redis 暂存池（Pending Piggyback Pool）**，设置合理的过期时间（如 12~24 小时）和最大缓存条数（如 3 条）。
3. 当该用户的**下一个高优且允许推送的事件**到达，并通过了频控和分发 Gate 时。
4. 系统在下发前，检查该用户的暂存池，若发现有符合“可携带模板”规则的历史高分记录，则将其取出，合并进本次的下发 Payload 中，一并发送给下游 `knotify`。

### 3.2 事件处理主流程

1. **事件接收与校验**：
   - 消费 `tracker.ons-topic-tracker-event` Topic。
   - **消费级去重 (Idempotency)**：基于 `event_id` 判断。使用 `RedisDistributedLock`（最长等 60s）保序；消费完成后，将 `event_id` 存入 Redis consumed key，TTL 1 天。若 Redis 中已存在该 `event_id`，则视为重复消息直接提交。
   - **Validator**：当前仅校验 `eventId` 非空；**Schema 模板校验为 TODO**（代码中预留注释）。

2. **策略匹配（delivery_strategies）**：
   - 从 classpath `delivery/delivery-strategies.yml` 加载策略配置（由 `DeliveryStrategyService.loadFromClasspath()` 在 `@PostConstruct` 时初始化到 `ConcurrentHashMap`）。
   - 依据事件的 **`event_category`、`eventType`** 匹配 **恰好一条** 生效（`STATUS=ACTIVE`）策略；绑定策略至流水线上下文。
   - **无任何策略命中**：`context.terminate = true`，流水线终止。

3. **实体事件流写入（EntityStreamAppend）**：
   - 策略匹配成功后，将当前 `TrackerEvent` 追加到 Redis 实体事件流（`EntityEventStreamService`），供后续搭车合并（Piggyback）时检索历史低优子事件。

4. **双路用户召回与合并去重**：
   - **路径 A (Tracker 召回)**：调用 **MatchEngine**。
     - **候选集裁剪**：利用阿里云 OTS 的多元索引 (SearchIndex) 查询。
       - 例如使用 Java SDK 构造 `BoolQuery`，使用 `TermsQuery` 或嵌套的 `Should` 查询条件，匹配 `match_key=ticker` 且 `match_values` 包含 "AAPL" 的记录，或者匹配 `match_key=theme` 且 `match_values` 包含 "AI" 的记录。
     - **精确求值**：对候选 Tracker 的所有 Condition 进行布尔运算。
       - **TagMatch**: 检查 `event.dimensions[match_key]` 是否与 `match_values` 有交集。
       - **Numeric**: 使用 `BigDecimal` 进行精确比较。
       - **Semantic**: 向量检索 (OTS KnnVectorQuery) 相似度 >= threshold。
   - **路径 B (活跃用户召回)**：调用 `edgen_event` gRPC 接口，获取过去 2 天内有活跃记录的用户列表。
   - **合并去重**：Tracker 召回与活跃用户召回可能会命中同一个用户。系统会将两路结果进行合并去重（内部保留该用户是否命中 Tracker 的标记），确保后续每个用户只会调用一次算法打分。注意：**命中 Tracker 的用户不受最终打分结果的限制，必定会触发推送**，其参与算法打分仅用于辅助决策（如选出更优的 Action 按钮）和数据沉淀。

5. **预筛选（Pre-Filter）**：
   - **userId 纯数字过滤**：仅保留纯 ASCII 数字的 `userId`，剔除虚拟/游客 ID（`Pattern \\d+` 预编译）。
   - **Owner 校验与语言填充**：批量调用 `KSocialReference.batchGetOwnerProfiles()` 获取 owner 生效状态与语言偏好。
   - **VIP 检查**：若策略 `recallRule.isVip` 为 `true`，对非 Tracker 命中的用户调用 `KMemberReference.batchIsVipMember()` 校验会员状态；命中 Tracker 的用户豁免 VIP 限制。
   - 过滤后列表为空则管线 `terminate = true`。

6. **算法批量打分（Algorithm Scoring）**：
   - 将预筛用户列表与事件、策略 `allowedActions` 组装为 **批量** `AlgorithmScoreRequest`，调用 `AlgorithmReference.score()` HTTP POST。
   - 请求体包含事件 Payload + 用户数组；响应返回每用户的 `score` 与 `targetScores`。
   - **降级**：请求失败时仅 `log.warn`，`scoredUsers` 置空，不终止流水线。

7. **分层频控（Frequency Control）**：
   - 使用 `frequencyControlExecutor` 线程池对 `scoredUsers` **并发**校验 5 层频控（`CompletableFuture.allOf` 同步等待）：
     - **① 全局日推送上限**：`RedisRateLimiter.checkGlobalDailyLimit()` INCR 自增计数。
     - **② 策略日推送上限**：按 `strategy.presentationRules.maxPushes` + `windowSeconds` 独立计数。
     - **③ 动态令牌桶**：仅针对 activeUserRecall 路径。`capacity = ceil(R)`、`refill_rate = R/86400`；Lua 脚本 `proactive_token_bucket.lua` 实现。
     - **④ 全局同类事件短窗限流**：同 `eventCategory:eventType` 窗口内只推一次。
     - **⑤ 策略同类事件窗口限流**：按 `presentationRules.windowSeconds`。
   - 未通过用户移除；满足 Gate 条件的高分被限流用户写入暂存池（`PiggybackPendingService.enqueue()`）。

8. **Gate 决策（Gate Decision）**：
   - **条件**：`user.score > scoreThreshold`（默认 0.5）**或** 用户命中 Tracker（必推）。
   - 通过者组装为 `DeliveryEnvelope` 写入 `finalDeliveries`；无合格用户时 `terminate = true`。

9. **搭车合并与最终投递（Delivery）**：
   - **搭车合并来源**（每路最多 2 条，按 eventId 去重，暂存池优先）：
     - 频控暂存池：`PiggybackPendingService.consume()`
     - 实体事件流：`EntityEventStreamService.queryMergeableLowPriorityEvents()`
   - 搭车源注入 `DeliveryEnvelope.piggybackCompoundSources`。
   - **用户级投递去重**：`SETNX tracker:delivered:{eventId}:{userId}`，TTL 1 天。
   - **投递**：`ProactiveDeliveryAssembler.assemble()` → `ProactiveDeliverItem` → `PerplexicaReference.deliver()` 分页 POST `/api/agent/proactive/deliver`。

### 3.3 Tracker 流程与定时任务

1. **Tracker 生命周期**：
   - **创建**：支持从卡片点击创建（带上下文）或 AI 对话意图解析创建。
   - **存储**：落库 `trackers` 和 `tracker_conditions` 表。
   - **管理**：提供 standard CRUD 接口，支持用户查看、更新、暂停或删除自己的 Tracker。

2. **定时任务调度（Schedule Task，事件驱动，无扫描 Job）**：
   - **入队时机**：`createTracker` / `updateTracker` 保存 `schedule` 条件时，由 `ScheduleTriggerCalculator` 计算 `next_trigger_time` 写入 OTS，并由 `TrackerScheduleEnqueueService` 投递 ONS 延时消息。
     - **一次性 (`match_op=once`)**：`match_values[0]` 或 `schedule_expr` 为 ISO-8601 时间戳；仅当触发时间晚于当前时间时入队。
     - **循环 (`match_op=recurring`)**：`schedule_expr` 或 `match_values[0]` 为 Cron 表达式（5 段）；计算当前时刻之后的下一次触发时间。
   - **延迟执行**：`DelayQueueProducer` → ONS Topic（`deliverTime = triggerTime`）。
     - **消息载荷**：`DelayTaskMessage { tracker_id, owner_id, trigger_time, task_type="schedule", payload }`
   - **更新/暂停**：更新 schedule 会写入新的 `next_trigger_time` 并重新入队；旧消息以 `trigger_time != next_trigger_time` 判定为过期并丢弃。`status != ACTIVE` 时 Consumer 直接跳过。
   - **幂等与去重**：Redis `SETNX tracker:schedule:consume:{trackerId}_{triggerTime}`，防止重复执行。

3. **任务消费（`DelayTaskConsumer`）**：
   - 校验 Tracker `ACTIVE`、消息 `trigger_time` 与 DB `next_trigger_time` 一致。
   - **活跃校验（执行时）**：调用 `edgen_event` 拉取近 N 天（默认 2）活跃用户；不活跃则跳过 AI，**循环任务仍续投下一次**。
   - 幂等通过后调用 AI；`recurring` 任务成功后更新 `next_trigger_time` 并再次投递 ONS。

---

## 4. 核心模块详细设计

### 4.1 MatchEngine 落地细节

MatchEngine 负责判断实时流入的 `TrackerEvent` 究竟命中了全网哪些 `Tracker`。为兼顾性能和灵活性，采用 **「OTS 多元索引初筛 + 内存精确求值」** 的两阶段匹配架构。

#### 4.1.1 Step 1: OTS 多元索引初筛 (候选集裁剪)
目的：避免全表扫描，快速捞出“可能”命中该事件的 Tracker 集合。
筛选主要依赖事件中的 `dimensions` 和 `text_summary` (的 embedding)。

**查询条件构造规则 (基于 OTS Java SDK `SearchQuery`)**：
构造一个外层的 `BoolQuery`，将事件中携带的各个维度组装成多个 `Should` 子句（OR 关系），只要命中任一条件，该 Tracker 即作为候选被召回。

1. **TagMatch 召回**：
   遍历事件的 `dimensions` 字典（如 `{"ticker":["AAPL"], "theme":["AI"]}`），针对每个键值对构造一个 `BoolQuery` (内部为 MUST 关系)，包含：
   - `TermQuery`: `condition_type` == "tag_match"
   - `TermQuery`: `match_key` == "ticker" (当前遍历的维度名)
   - `TermsQuery`: `match_values` IN ["AAPL"] (因为 match_values 在 OTS 中是数组，用 TermsQuery 判断包含关系)

2. **Semantic 召回**：
   如果事件带有 `embedding` 向量，通过 OTS 的 `KnnVectorQuery` 发起向量检索：
   - `fieldName` = "semantic_embedding"
   - `topK` = 1000 (或根据集群规模配置)
   - `float32QueryVector` = event.embedding

将所有 TagMatch 和 Semantic 的查询条件放入顶层 `BoolQuery` 的 `shouldQueries` 列表中，执行 OTS `Search` 接口，拉取符合条件的 `tracker_id` 及其名下的所有 Condition 列表。

#### 4.1.2 Step 2: 内存精确求值 (Condition 树遍历)
OTS 初筛只代表“某个条件可能满足”，但一个 Tracker 可能包含多个条件（且受 `condition_logic` 约束）。因此，需要在应用内存中，按 Tracker 为单位，对其包含的所有 Condition 进行精确求值。

对单条 `Condition` 的求值规则如下：

**1. `tag_match` (标签匹配)**
- **判断逻辑**：获取事件 `dimensions` 字典下 key 为 `condition.match_key` 的字符串数组 `event_values`。判断 `event_values` 与 `condition.match_values` 是否有交集。
- **示例**：
  - Condition: match_key="ticker", match_values=["AAPL", "TSLA"]
  - Event: dimensions={"ticker":["AAPL", "MSFT"]}
  - 结果：有交集 "AAPL"，**匹配成功**。

**2. `numeric` (数值匹配)**
- **判断逻辑**：获取事件 `metrics` 字典下 key 为 `condition.match_key` 的数值 `event_value`。使用 `BigDecimal` 进行高精度比较，避免浮点数精度丢失。
- **支持的操作符 (`condition.match_op`)**：
  - `>`: `event_value.compareTo(condition_value) > 0`
  - `>=`: `event_value.compareTo(condition_value) >= 0`
  - `<`: `event_value.compareTo(condition_value) < 0`
  - `<=`: `event_value.compareTo(condition_value) <= 0`
  - `==`: `event_value.compareTo(condition_value) == 0`
  - `!=`: `event_value.compareTo(condition_value) != 0`
- **容错处理**：如果事件的 metrics 中缺少对应的 field，或者类型无法强转为数值，该 Condition 直接判定为 **匹配失败**。

**3. `semantic` (语义匹配)**
- **判断逻辑**：
  - OTS 在 Step 1 中通过 `KnnVectorQuery` 召回了相关 Condition，并在查询结果中返回了相似度得分（Score）。
  - Java 侧判断：若 `Score >= condition.semantic_threshold`，则判定为 **快通道匹配成功**。
  - *(可选)* 深度判定兜底：若 OTS 召回但分数刚好略低于阈值，可通过调用大模型（LLM），拼接 `event.text_summary` 与 `condition.semantic_intent`，让 LLM 进行最终的相关性推理判断。

**Tracker 级聚合逻辑**：
对 Tracker 下的所有 Condition 逐一求值后，根据 `tracker.condition_logic` 进行最终判定：
- `AND`：所有 Condition 必须全部匹配成功。
- `OR`：任意一个 Condition 匹配成功即可。
满足聚合逻辑的 Tracker，即被认定为 **真正命中**。

### 4.2 频控能力详设 (Redis Implementation)

本节约定：**一次「可推送」判定**在通过 Gate 且实际写入投递 outbox / 调用 knotify 前执行频控；各层按顺序短路（任一层失败则本 `(user, event, recall_channel)` 不再推送）。召回路径指该候选用户对当前事件是来自 **Tracker MatchEngine** 还是 **edgen_event 活跃用户接口**。

#### 4.2.0 分层与生效顺序

| 顺序 | 规则 | 适用对象 | 参数来源 |
| :--- | :--- | :--- | :--- |
| ① | 全局兜底日 / 24h 上限 | **全体用户** | 配置中心：`proactive.global_max_pushes_per_day`（默认 20，可配置） |
| ②-A | 事件维度令牌桶 + 日交互上限 | **仅 edgen_event 召回** | gRPC 返回的 `max_interactions_per_day`；桶容量、补充与 4.2.2 节一致 |
| ②-B | Tracker / 策略日条数上限 | **仅 Tracker 召回** | 事件策略（或 Tracker 绑定的策略模板）中的「每日最多推送条数」配置 |
| ③ | 同类事件短窗限流 | **全体用户** | 固定短窗（如 3h），见 4.2.5 节 |

说明：**① 与 ②-A / ②-B 同时生效**——先校验全局兜底，再按召回路径进入对应子规则；②-A 与 ②-B **互斥**（同一候选只会命中其一）。

#### 4.2.1 全局兜底：24h / 自然日推送上限（可配置）

- **业务语义**：对所有 Proactive / Tracker 管线触发的**推送条数**（以成功进入投递为准）设置硬上限，防止异常放量或上游风暴；**默认每天最多 20 条**，数值与「按自然日还是滑动 24 小时」均走配置（建议与自然日 `stat_date` 对齐便于运营对账，可选滑动 24h）。
- **自然日实现（推荐）**  
  - **Key**: `tick:proactive:global_daily:{user_id}:{yyyyMMdd}`  
  - **操作**：`INCR`；首次写入时 `EXPIREAT` 到当日 UTC（或业务时区）结束 + 缓冲（如 +48h），避免边界时钟漂移。  
  - **判定**：`current_count < global_max_pushes_per_day` 才允许继续后续频控与投递；否则记 `reject_reason=global_daily_cap`。
- **滑动 24h 实现（可选）**  
  - **Key**: `tick:proactive:global_sliding:{user_id}` (Sorted Set，member 为 `delivery_id` 或雪花 ID，score 为毫秒时间戳)  
  - **操作**：`ZREMRANGEBYSCORE` 剔除 `now-86400000` 之前成员；`ZCARD` 与上限比较；通过后 `ZADD`。需控制 zset 最大长度 ≈ 配置上限 + 小冗余，并设 TTL。
- **配置项**：`proactive.global_max_pushes_per_day`（int，默认 20）；`proactive.global_cap_window`（`CALENDAR_DAY` | `SLIDING_24H`）。

#### 4.2.2 令牌桶通用算法（Lua）

以下被 **4.2.3 节（edgen_event）** 复用；参数 `capacity` / `refill_per_day` 由调用方按路径注入。

- **Key**: `tick:proactive:token_bucket:{scope}` (Hash)，`scope` 在 4.2.3 中展开。
- **字段**：`tokens`（当前余额）、`last_refill_at`（上次补充时间，Unix 秒）。
- **Lua 原子逻辑**：
    1. 读取 `tokens`、`last_refill_at`；若不存在则初始化为 `capacity` 与 `now`。
    2. `rate = refill_per_day / 86400`（按秒均匀补充；`refill_per_day` 通常等于 `capacity` 即「每日可交互上限」）。
    3. `delta = now - last_refill_at`，`tokens = min(capacity, tokens + rate * delta)`，写回 `last_refill_at = now`。
    4. 若 `tokens >= consume_amount`（一般 1），则扣减并返回成功；否则返回失败。
- **过期**：Key TTL 建议 7 天无访问则删除，避免僵尸 Key；若 `scope` 含自然日，可缩短为「日 Key + 次日过期」。

#### 4.2.3 edgen_event 召回：`max_interactions_per_day` + 令牌桶

- **数据来源**：活跃用户召回接口（edgen_event）返回的用户候选上携带 **`max_interactions_per_day`**（若无则使用协议默认值或配置 `proactive.edgen_event_default_max_interactions_per_day`）。
- **scope 设计**（二选一，实现阶段定稿）：  
  - **按事件粒度**（更贴合「单事件频控」）：`{user_id}:{event_id}` 或 `{user_id}:{source_event_key}`，避免不同事件互相抢额度。  
  - **按事件类型粒度**（更省 Key）：`{user_id}:{event_type}`，与上游产品约定一致即可。
- **参数绑定**：`capacity = refill_per_day = max_interactions_per_day`（来自事件或默认）；仍建议与 **4.2.1 节** 全局计数同时校验，取「更严」一侧已在顺序上保证。
- **与全局兜底关系**：全局 20 条为**用户总推送**上限；本桶限制**单事件 / 单类型**维度在一天内的交互次数，两者独立计数、串联执行。

#### 4.2.4 Tracker 召回：事件策略「每日最多推送条数」

- **数据来源**：当前事件在 **Tracker / Proactive 事件策略**（配置中心或 DB，与 MatchEngine 使用的策略版本一致）中的字段，例如 `strategy.max_pushes_per_day`（命名以实际配置为准）。
- **计数维度**：建议 **`{user_id, tracker_id, yyyyMMdd}`**——同一用户多个 Tracker 分别占用额度，避免单 Tracker 刷满用户全天配额；若产品要求「用户维度所有 Tracker 共享一条日池」，则改为仅 `user_id` + 日期（需在策略层说明）。
- **Redis 实现**：与 4.2.1 节类似使用 `INCR` + 日界 `EXPIREAT`，Key 形如 `tick:proactive:tracker_daily:{user_id}:{tracker_id}:{yyyyMMdd}`；阈值为策略配置的 `max_pushes_per_day`。
- **缺失策略**：若无 Tracker 策略或字段为空，使用 `proactive.tracker_default_max_pushes_per_day`，并打 Metrics 便于治理。

#### 4.2.5 同类事件兜底限流 (Signal Rate Limit)

- **Key**: `tick:signal:rl:{user_id}:{event_hash}`
- **Hash 算法**：`event_hash = sha256(event_type + event_category).substring(0, 16)`（与 §3.2 节事件主流程中 `event_type` + `category` 语义对齐时，以归一化字段 `event_category` 为准）。
- **策略**：使用 Redis `SET key 1 EX 10800 NX`（3 小时过期，仅在不存在时设置）；窗口长度可配置。
- **目的**：防止同一类事件（如同一只股票的多次小幅波动）在短时间内连续触发推送。

### 4.3 按实体维度的时序队列（Redis Key 约定）

> **开发备忘**：若需将「某一实体上的事件」按时间写入 Redis Stream / ZSET 等队列，**Key 命名必须与本节一致**，避免与频控 Key（§4.2）混用或各服务自行约定导致联调困难。事件四元组中 **source** 的语义与取值见同目录 **[event-decomposition.md](./event-decomposition.md)**。

**单实体一条流（当前默认）**

- 本阶段**不实现**「多 source 合并为一条复合流」的队列 Key。
- 每条流只对应 **一个** `(source_type, source_id)`，与拆解文档中的实体类型对齐：`ticker` / `theme` / `topic` / `guru`。
- **Key 形态（建议前缀与本文其他 `tick:` 键一致）**：

```text
tick:entity_stream:{source_type}:{source_id}
```

- `source_id` 须为**稳定标识**（如 ticker 符号、theme/topic 的配置 id）；若上游仅有展示名，映射层需在入队前解析为 id，避免改名导致「新队列」。

**仅跟踪某一类 `event_type` 时（可选）**

```text
tick:entity_stream:{source_type}:{source_id}:event:{event_type}
```

与 MQ 契约中的 `event_type`（或内部归一化后的 `name`）对齐即可，实现阶段二选一。

**多 source 事件：分开存储**

若归一化事件携带多个 source（如同时含 ticker 与 theme），**不得**拼成一条混合 Key；应对解析出的**每一个** `(source_type, source_id)` **分别**写入对应 `tick:entity_stream:...`，同一 `event_id` 可在多条流中各有一条记录（载荷相同或带轻量引用），便于按实体订阅与回放；联合视图由上游或查询层用 `event_id` 关联。

**队列成员载荷（非 Key）建议**

至少包含：`event_id`、`event_type` / `event_category`、业务时间戳、`dimensions` / `metrics` 摘要；可将完整 `source` 列表冗余在字段中供审计。时间序实现：Redis Stream 使用消息 ID 的毫秒序，或 ZSET 以业务时间戳为 score、`event_id` 为 member（注意去重策略）。

### 4.4 Tracker 产品侧 AI 文案（ai-agent Stream）

App 直连 **ai-agent** `GET /v2/ai/chat/completions`（SSE）生成 Tracker 产品文案：**顶栏**为基于 Tracker/Record 的事实向短摘要（`TRACKER_HEADER_SUMMARY`），**全屏汇报**为基于 Tracker/Record 的情绪化流式汇报文案（`TRACKER_CATCH_UP_STREAM`），各用独立 Prompt，流式输出纯文本。ai-agent 经 Dubbo 向 **edgen-tracker** 拉取 Tracker/Record。顶栏支持 SSE 短缓存（冷却期间直接返回缓存文本）；全屏汇报在冷却期间直接返回错误（由前端决定是否展示兜底文案）。全屏文案生成成功即视为“已读”（无需未读/任务数等外部状态输入）。

```mermaid
sequenceDiagram
    participant App as App/Web
    participant AI as ai-agent
    participant TR as edgen-tracker

    App->>AI: GET /v2/ai/chat/completions?type=… (SSE)
    Note over App,AI: TRACKER_HEADER_SUMMARY | TRACKER_CATCH_UP_STREAM
    AI->>TR: Dubbo Tracker + Record
    AI-->>App: 流式纯文案
```

#### 4.4.1 顶栏摘要（事实向）

| 项 | 约定 |
| :--- | :--- |
| `AgentTypeEnum` | `TRACKER_HEADER_SUMMARY` |
| Processor | `TrackerHeaderSummaryCompletionsProcessor` |
| Prompt | `TRACKER_HEADER_SUMMARY_PROMPT`：基于 `owner_id`、语言、Tracker 列表、近期 `tracker_record` 等，生成** Tracker 详细数据的短摘要**（字数/结构以产品 Prompt 为准） |
| 触发 | 进入 Tracker 主屏/顶栏时建立 SSE，断开即结束 |

#### 4.4.2 全屏汇报（情绪化）

| 项 | 约定 |
| :--- | :--- |
| `AgentTypeEnum` | `TRACKER_CATCH_UP_STREAM` |
| Processor | `TrackerCatchUpStreamCompletionsProcessor` |
| Prompt | `TRACKER_CATCH_UP_STREAM_PROMPT`：基于 `owner_id`、语言、Tracker 列表、近期 `tracker_record` 等上下文，生成**情绪化实时汇报文案**（Ed 人设，以产品 Prompt 为准） |
| 触发 | 全屏 Catch-up 展示时建立 SSE（与顶栏流独立，可并行或按需） |

#### 4.4.3 接口契约（含冷却与端上处理）

- **入口**：`GET {ai-agent}/v2/ai/chat/completions?type=TRACKER_HEADER_SUMMARY | TRACKER_CATCH_UP_STREAM`，`produces: text/event-stream`
- **鉴权/限流/积分**：与现网 Stream 一致（`JwtUtils.checkAuth`、`ai:stream-rate-limit:{ownerId}`；积分按 `type` 配置）
- **SSE 输出**：仅增量文本 `data`，流结束 `complete`
- **冷却策略**：
  - `TRACKER_HEADER_SUMMARY`：冷却期间返回缓存文本
  - `TRACKER_CATCH_UP_STREAM`：冷却期间直接返回错误
- **已读语义**：`TRACKER_CATCH_UP_STREAM` 文案生成成功即视为已读
- **端上处理**：
  - 顶栏：直接展示 SSE（或冷却命中的缓存返回）
  - 全屏：若冷却报错，按产品策略不展示/兜底展示

**opensocial**：若网关统一出口，可透传 SSE 至 ai-agent（`text/event-stream`），非 JSON 包装。

---

## 5. 接口契约与数据字典

### 5.1 上游 MQ 契约 (TrackerEvent)
这是进入本系统 `normalized.events` Topic 的归一化事件契约。所有消费方（MatchEngine, Proactive Pipeline 等）均基于此结构进行处理。

| 字段名 | 类型 | 约束 | 说明 |
| :--- | :--- | :--- | :--- |
| `event_id` | VARCHAR(64) | 非空，唯一 | 全局唯一标识，用于幂等和审计 |
| `source_system` | VARCHAR(32) | 非空 | 来源系统 (如 opendata, mixture, event_discovery) |
| `event_category` | VARCHAR(32) | 非空 | 事件大类 (如 price_action, earnings, compound) |
| `event_type` | VARCHAR(64) | 非空 | 具体事件类型 (如 price_change, earnings_flash) |
| `priority` | VARCHAR(16) | 非空 | 优先级 (high, normal, low) |
| `timestamp` | TIMESTAMPTZ | 非空 | 事件发生的业务时间 |
| `dimensions` | JSONB | 默认可空 | 通用维度字典，Key 为维度名 (ticker, theme, topic 等)，Value 为字符串数组 |
| `metrics` | JSONB | 默认可空 | 通用数值指标字典，Key 为指标名 (change_pct, volume_ratio 等)，Value 为数值或布尔 |
| `text_summary` | TEXT | 可空 | 事件的人类可读摘要，供语义匹配和展示使用 |
| `embedding` | VECTOR(1536) | 可空 | `text_summary` 的向量表征，用于语义快通道匹配 |
| `raw_payload` | JSONB | 可空 | 原始数据引用，供下游 AI 系统深度处理使用 |
| `compound_sources` | TEXT[] | 可空 | 若为复合事件，记录原始事件 ID 列表 |
| `compound_context` | TEXT | 可空 | 复合事件的关联/因果上下文说明 |

### 5.2 内部模块定义与算法服务契约

本节聚合：**MatchEngine 匹配上下文 JSON**、**打分请求示例**，以及 **算法服务 HTTP 集成契约**（单用户并发调用时的请求/响应格式）。

#### MatchEngine 匹配上下文
```json
{
  "event_id": "string",
  "matched_trackers": [
    {
      "tracker_id": "string",
      "owner_id": "string",
      "matched_condition_ids": ["string"]
    }
  ]
}
```

#### 算法批量打分请求 (AlgorithmScoreRequest) — 落地版本
```json
{
  "events": {
    "event_id": "string",
    "event_type": "string",
    "event_category": "string",
    "source": { "ticker": ["AAPL"] },
    "dimensions": { "ticker": ["AAPL"], "theme": ["AI"] },
    "metrics": { "change_pct": 5.2 },
    "text_summary": "string",
    "allowed_actions": ["click_detail", "add_to_tracker"]
  },
  "user": [
    { "owner_id": "string", "language": "zh" }
  ]
}
```

#### 响应 (List<AlgorithmScoreResponseItem>)
```json
[
  {
    "owner_id": "user_1",
    "score": 0.85,
    "targets": [
      { "target": "click_detail", "score": 0.9 },
      { "target": "add_to_tracker", "score": 0.6 }
    ]
  }
]
```

#### 算法服务集成契约（HTTP）
- **端点**：`POST {baseUrl}/{scorePath}`（可配置，支持 `{taskId}` 占位符）。
- **配置**：`tracker.algorithm.base-url` / `tracker.algorithm.score-path` / `tracker.algorithm.api-key`。
- **调用方式**：**批量请求**（将所有用户一次 POST），由算法服务侧并行处理。
- **请求体**：`AlgorithmScoreEventPayload` + `List<AlgorithmScoreUserPayload>`（user 数组）。
- **降级策略**：连续请求失败时仅记日志，`scoredUsers` 置空列表，由 Gate 自然无投递对象；不触发熔断。

### 5.3 对外契约

本系统对外暴露 **Dubbo RPC** 作为主要接口；事件入站以 **MQ** 驱动。面向 App / Web 前端的 **Tracker HTTP** 由 **opensocial-notify** 模块暴露（网关前缀 `/v2/notify/`），经 Dubbo 转发至 edgen-tracker。

- **Tracker CRUD + Record（HTTP）**：见下节 **§5.3.1**（已实现 8 个端点；OpenAPI 与代码以 opensocial 仓库为准）。
- **Tracker 顶栏/全屏 AI 文案**：不走本服务 HTTP；见 **§4.4**（ai-agent `TRACKER_HEADER_SUMMARY` / `TRACKER_CATCH_UP_STREAM` SSE）。
- **Tracker Record 创建**：仅 Dubbo `createTrackerRecord`（管线写入）；**无对应 HTTP**。
- **事件入站**：ONS Topic `tracker.ons-topic-tracker-event`，由 `TrackerEventConsumer` 消费。
- **调试接口**：`ProactiveEventDebugController`（REST，仅用于手动测试），非生产功能。

**Ingest API（如 `POST /tick/v1/ingest`）在本阶段的实现范围外**。

#### 5.3.1 opensocial Tracker HTTP 接口（前端联调）

> **源码位置**（opensocial 仓库，非本仓库）  
> - OpenAPI：`opensocial-notify/src/main/resources/openapi.yaml`（`paths` 中 `/trackers`、`/tracker-records`）  
> - Controller：`opensocial-notify/.../openapi/controller/TrackerApi.java`（生成）  
> - 实现：`opensocial-notify/.../web/delegate/TrackerApiDelegateImpl.java` → `TrackerServiceReference` / `TrackerRecordServiceReference` → edgen-tracker Dubbo  

**Base URL**

```
https://{region}-{environment}.opensocial.{domain}/v2/notify/
```

示例：`https://public-beta.opensocial.xyz/v2/notify/trackers`

**鉴权**

| Header / Security | 说明 |
| :--- | :--- |
| `authentication` | 用户登录态（OpenAPI `security` 声明） |
| `os-api-version` | 客户端 API 版本 |
| `owner_id` | 写操作与列表：服务端优先取登录态 `ospOwnerId`；未登录时 body/query 中的 `owner_id` 必填；已登录时资源 `owner_id` 必须与当前用户一致，否则 `FORBIDDEN` |

**统一响应包装**（`BaseResponse`）

```json
{
  "code": 0,
  "msg": "ok",
  "data": { },
  "errors": []
}
```

下列「响应 `data`」均指 `data` 字段内容；单资源接口为对象，列表接口为分页对象。

---

**接口一览**

| # | 方法 | 路径（相对 `/v2/notify/`） | operationId | edgen-tracker Dubbo | 状态 |
| :---: | :--- | :--- | :--- | :--- | :--- |
| 1 | `POST` | `/trackers` | `createTracker` | `IRemoteTrackerService.createTracker` | ✅ 已实现 |
| 2 | `GET` | `/trackers` | `listTrackers` | `IRemoteTrackerService.listTrackersByOwner` | ✅ 已实现 |
| 3 | `GET` | `/trackers/{tracker_id}` | `getTracker` | `IRemoteTrackerService.getTracker` | ✅ 已实现 |
| 4 | `PATCH` | `/trackers/{tracker_id}` | `updateTracker` | `IRemoteTrackerService.updateTracker` | ✅ 已实现 |
| 5 | `GET` | `/trackers/{tracker_id}/records` | `listTrackerRecords` | `IRemoteTrackerRecordService.listTrackerRecords` | ✅ 已实现 |
| 6 | `GET` | `/tracker-records/{record_id}` | `getTrackerRecord` | `IRemoteTrackerRecordService.getTrackerRecord` | ✅ 已实现 |
| 7 | `PATCH` | `/tracker-records/{record_id}` | `updateTrackerRecord` | `IRemoteTrackerRecordService.updateTrackerRecord` | ✅ 已实现 |
| 8 | `DELETE` | `/tracker-records/{record_id}` | `deleteTrackerRecord` | `IRemoteTrackerRecordService.deleteTrackerRecord` | ✅ 已实现 |
| 9 | `GET` | `（ai-agent）/v2/ai/chat/completions?type=TRACKER_HEADER_SUMMARY \| TRACKER_CATCH_UP_STREAM` | `streamTrackerCopy` | `IRemoteTrackerService.listTrackersByOwner` + `IRemoteTrackerRecordService.listTrackerRecords` | 🟡 规划（SSE） |

---

**1. 创建 Tracker — `POST /trackers`**

- **Body**（`CreateTrackerRequest`，`application/json`）

| 字段 | 类型 | 必填 | 说明 |
| :--- | :--- | :---: | :--- |
| `title` | string | ✅ | 标题，max 200 |
| `owner_id` | string | ✅ | 可与登录态一致；已登录时以 token 为准 |
| `condition_logic` | `AND` \| `OR` | ✅ | 条件组合 |
| `conditions` | `TrackerCondition[]` | ✅ | 至少 1 条 |
| `description` | string | | 可选 |
| `created_by` | `USER_CLICK` \| `AI_DIALOG` | | 创建来源 |

- **响应 `data`**：`{ "tracker_id": "string" }`

**`TrackerCondition`（创建/更新共用）**

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `condition_id` | string | 更新时传已有 ID；创建可不传 |
| `condition_type` | `tag_match` \| `numeric` \| `semantic` \| `schedule` | 条件类型 |
| `match_key` | string | tag：维度名；numeric：指标名；semantic/schedule 可空 |
| `match_op` | string | tag：`in` 等；numeric：`>=` / `<=`；schedule：`once` / `recurring` |
| `match_values` | string[] | 标签值、阈值、语义关键词或调度时间 |
| `schedule_expr` | string | UTC ISO-8601 或 cron |
| `schedule_payload` | string | 调度触发时传给下游的上下文 |
| `semantic_threshold` | float | 语义余弦相似度阈值 |

---

**2. 列表 Tracker — `GET /trackers`**

- **Query**（OpenAPI `ListTrackersRequest`，`style=simple` + `explode=true`，即扁平 query 参数）

| 参数 | 类型 | 必填 | 默认 | 说明 |
| :--- | :--- | :---: | :--- | :--- |
| `owner_id` | string | ✅ | | 用户 ID |
| `offset` | int | | `0` | 分页偏移 |
| `limit` | int | ✅ | `20` | 页大小，最大 100 |
| `sort_field` | `created_at` \| `last_triggered_at` \| `next_triggered_at` \| `total_triggers` | | | 排序字段 |
| `sort_order` | `ASC` \| `DESC` | | | 未传时服务端默认 `created_at DESC` |

- **响应 `data`**（`TrackerPagination`）

```json
{
  "rows": [ { /* Tracker，见下表 */ } ],
  "offset": 0,
  "limit": 20
}
```

**`Tracker` 对象（详情/列表行）**

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `tracker_id` | string | |
| `owner_id` | string | |
| `title` | string | |
| `description` | string | |
| `status` | `ACTIVE` \| `PAUSED` \| `COMPLETED` \| `DELETE` | |
| `condition_logic` | `AND` \| `OR` | |
| `conditions` | `TrackerCondition[]` | |
| `created_at` / `updated_at` | int64 | 毫秒时间戳 |
| `expires_at` | int64 | 可选 |
| `last_triggered_at` / `next_triggered_at` | int64 | |
| `total_triggers` | int64 | |
| `created_by` | `USER_CLICK` \| `AI_DIALOG` | |
| `total_record` | int64 | **列表接口**填充：记录总数 |
| `last_record_at` | int64 | **列表接口**填充：最近一条记录时间 |

---

**3. 查询 Tracker — `GET /trackers/{tracker_id}`**

- **Path**：`tracker_id`
- **响应 `data`**：单个 `Tracker`（含 `conditions`）

---

**4. 更新 Tracker — `PATCH /trackers/{tracker_id}`**

- **Path**：`tracker_id`
- **Body**（`UpdateTrackerRequest`）

| 字段 | 类型 | 必填 | 说明 |
| :--- | :--- | :---: | :--- |
| `owner_id` | string | ✅ | 鉴权用 |
| `status` | 同上枚举 | | `status` 与 `conditions` 至少传其一 |
| `conditions` | `TrackerCondition[]` | | 传则**全量替换**条件列表 |

- **响应 `data`**：空对象（`BaseResponse` 成功即可）

---

**5. 列表 Tracker 记录 — `GET /trackers/{tracker_id}/records`**

- **Path**：`tracker_id`
- **Query**（`ListTrackerRecordsRequest`）

| 参数 | 类型 | 必填 | 默认 | 说明 |
| :--- | :--- | :---: | :--- | :--- |
| `limit` | int | ✅ | `20` | 最大 100 |
| `next_token` | string | | | OTS 搜索翻页 token；首页不传 |
| `owner_id` | string | | | 可选过滤 |
| `read` | boolean | | | `true`=已读，`false`=未读，不传=不过滤 |

- **响应 `data`**（`TrackerRecordPagination`）

```json
{
  "rows": [ { /* TrackerRecord */ } ],
  "limit": 20,
  "total": 100,
  "next_token": "string"
}
```

**`TrackerRecord`**

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `id` | string | 记录 ID |
| `tracker_id` | string | |
| `owner_id` | string | |
| `event_id` | string | 触发事件 ID |
| `created_at` / `updated_at` | int64 | |
| `content` | string | 卡片/正文 |
| `read_at` | int64 | 已读时间；未读为 null |

---

**6. 查询记录 — `GET /tracker-records/{record_id}`**

- **Path**：`record_id`
- **响应 `data`**：单个 `TrackerRecord`

---

**7. 更新记录 — `PATCH /tracker-records/{record_id}`**

- **Body**（`UpdateTrackerRecordRequest`）：`tracker_id`、`owner_id`、`event_id`、`content`、`read_at`（传非空 `read_at` 即标记已读，幂等）

- **响应 `data`**：空对象

---

**8. 删除记录 — `DELETE /tracker-records/{record_id}`**

- **响应 `data`**：空对象

---

**与本仓库 Dubbo 的对应关系（供后端对照）**

| HTTP（opensocial） | Dubbo 接口 |
| :--- | :--- |
| Tracker CRUD / 列表 | `IRemoteTrackerService` |
| Tracker Record 读/改/删/列表 | `IRemoteTrackerRecordService` |
| Record 创建 | 仅内部 / Dubbo `createTrackerRecord`，**无 HTTP** |
| 顶栏/全屏 AI 文案（§4.4） | **ai-agent** 两套 SSE；edgen-tracker 仅 Dubbo 供上下文 |

**edgen-tracker 本地调试 HTTP**（非前端生产路径）：`POST /internal/tracker/event/process`（需 `tracker.debug.proactive-event-api.enabled=true`），见 `ProactiveEventDebugController`。

**Dubbo 接口定义（`edgen-tracker-api` 模块）：**

```java
public interface IRemoteTrackerService {
    String createTracker(CreateTrackerRequest request);
    TrackerDTO getTracker(String trackerId);
    boolean updateTracker(UpdateTrackerRequest request);
    List<TrackerDTO> listTrackersByOwner(String ownerId, int page, int size);
    List<String> listApprovedTopics();
}

public interface IRemoteTrackerRecordService {
    String createTrackerRecord(CreateTrackerRecordRequest request);
    TrackerRecordDTO getTrackerRecord(String id);
    boolean updateTrackerRecord(UpdateTrackerRecordRequest request);
    boolean deleteTrackerRecord(String id);
    List<TrackerRecordDTO> listTrackerRecordsByTrackerId(String trackerId, int page, int size);
}
```

### 5.4 投递协议 — ProactiveDeliverItem

Gate 决策通过后，通过 `ProactiveDeliveryAssembler` 组装为 `ProactiveDeliverItem`，投递至 Perplexica `POST /api/agent/proactive/deliver`：

```json
{
  "event": {
    "event_id": "string",
    "event_type": "string",
    "event_category": "string",
    "source": { "ticker": ["AAPL"] },
    "dimensions": { "ticker": ["AAPL"] },
    "metrics": { "change_pct": 5.2 },
    "text_summary": "string",
    "business": { "type": "ticker", "id": "AAPL" },
    "compound_sources": [
      { "event_id": "sub_evt_1", "event_type": "volume_surge", "metrics": { "volume_ratio": 3.2 } }
    ],
    "timestamp": "2026-05-15T09:00:00Z"
  },
  "user": {
    "user_id": "string",
    "tracker_id": "string (optional)",
    "target_scores": [
      { "target": "click_detail", "score": 0.9 },
      { "target": "add_to_tracker", "score": 0.6 }
    ]
  }
}
```

- `compound_sources`：搭车合并的低优子事件（最多 4 条），由 `allowedMergeEventNames` + `PiggybackPendingService` + `EntityEventStreamService` 填充。
- `target_scores`：透传算法打分结果，供 Perplexica 个性化推送决策。
- Perplexica `202 Accepted` 即视为投递成功（异步研究 + 推送）。

### 5.5 数据库 Schema 详设

#### 5.5.1 `trackers` (追踪器主表)
| 字段名 | 类型 | 约束 | 说明 |
| :--- | :--- | :--- | :--- |
| `tracker_id` | VARCHAR(64) | PK | 唯一标识 |
| `owner_id` | VARCHAR(64) | NOT NULL, INDEX | 创建者 ID |
| `title` | VARCHAR(200) | NOT NULL | 追踪器标题 |
| `description` | TEXT | NULL | 追踪器描述，由上游接口传入 |
| `status` | VARCHAR(20) | NOT NULL, INDEX | ACTIVE / PAUSED / EXPIRED / COMPLETED |
| `condition_logic` | VARCHAR(3) | NOT NULL | AND / OR |
| `created_at` | TIMESTAMPTZ | NOT NULL | |
| `updated_at` | TIMESTAMPTZ | NOT NULL | |
| `expires_at` | TIMESTAMPTZ | NULL | 过期时间 |
| `last_triggered_at` | TIMESTAMPTZ | NULL | 最近触发时间 |
| `total_triggers` | BIGINT | DEFAULT 0 | 累计触发次数 |
| `created_by` | VARCHAR(32) | NOT NULL | USER_CLICK / AI_DIALOG |

#### 5.5.2 `tracker_conditions` (追踪条件表)
| 字段名 | 类型 | 约束 | 说明 |
| :--- | :--- | :--- | :--- |
| `condition_id` | VARCHAR(64) | PK | |
| `tracker_id` | VARCHAR(64) | FK, INDEX | |
| `condition_type` | VARCHAR(20) | NOT NULL, INDEX | tag_match / numeric / semantic / schedule |
| `match_key` | VARCHAR(128) | NULL, INDEX | tag_match:dimension / numeric:numeric_field |
| `match_op` | VARCHAR(32) | NULL | tag_match:in / numeric:比较符 / schedule:once或recurring |
| `match_values` | TEXT[] | NULL, SearchIndex | 匹配值 (tag_match:标签值 / numeric:数值 / semantic:关键词) |
| `semantic_embedding` | VARCHAR(16384) | NULL, VectorIndex | 向量数据(Tablestore Float32向量) |
| `schedule_expr` | VARCHAR(128) | NULL | schedule执行时间(utc时间戳)或cron表达式 |
| `schedule_payload` | TEXT | NULL | 调度任务的上下文说明或执行指令，到达执行时间时传递给下游 |

#### 5.5.3 `tracker_record` (触发记录表)
主要也就是发送记录表。

| 字段名 | 类型 | 约束 | 说明 |
| :--- | :--- | :--- | :--- |
| `id` | VARCHAR(64) | PK | 主键 ID |
| `tracker_id` | VARCHAR(64) | FK, INDEX | 关联的追踪器 ID |
| `event_id` | VARCHAR(64) | NOT NULL, INDEX | 触发事件 ID |
| `created` | TIMESTAMPTZ | NOT NULL | 创建时间 |
| `updated` | TIMESTAMPTZ | NOT NULL | 更新时间 |

内容卡片字段暂定。

### 5.6 错误码定义 (Error Codes)
| 错误码 | HTTP 状态码 | 说明 |
| :--- | :--- | :--- |
| `INVALID_PARAMETER` | 400 | 参数校验失败 |
| `UNAUTHORIZED` | 401 | 未授权或 Token 失效 |
| `FORBIDDEN` | 403 | 无权操作该资源 |
| `NOT_FOUND` | 404 | 资源不存在 |
| `CONFLICT` | 409 | 资源冲突 (如幂等键重复) |
| `RATE_LIMITED` | 429 | 接口限流 |
| `INTERNAL_ERROR` | 500 | 系统内部错误 |

### 5.7 语义向量转换模块 (Embedding Module)

在现有的架构流中增加向量嵌入（Embedding）转换能力，主要用于以下两个场景的语义相似度匹配。此模块**不改变现有顶层架构图**，作为系统内部的工具类/服务方法加以实现：

1. **Tracker 创建/更新时**：
   - 触发时机：用户提交/更新 Tracker，且包含 `condition_type="semantic"`。
   - 实现方式：提取传入的 `match_values`（通常为语义意图文本），通过 HTTP/RPC 客户端调用公司内部的 AI 网关或大模型提供商（如 OpenAI / 阿里云 DashScope / 智谱等）的文本 Embedding API 接口。组装请求体传递指定模型及文本载荷，解析返回的 JSON 获取 Float 浮点数数组形式的向量数据（如 768 / 1024 维），将其存入本条规则的 `semantic_embedding` 字段并落库。
2. **事件流入时**：
   - 触发时机：MQ 收到新的新闻事件，进入 Match Engine 进行规则匹配阶段。
   - 实现方式：提取事件正文摘要（如 `text_summary`）或标题内容，调用完全一致的文本 Embedding API 接口，将文本实时转换为特征向量（Float 数组）。在与带有 `semantic` 的 Tracker 规则进行匹配时，使用向量相似度计算算法（计算两个 Float 数组的余弦相似度 Cosine Similarity），将当前事件的向量与预先存入的 Tracker `semantic_embedding` 向量进行比对。如果余弦相似度得分符合匹配的阈值要求，则判定为语义匹配命中。

---

## 6. 性能优化与非功能要求 (NFR)

系统在主流程中需要与多个外部系统频繁交互，大量 RPC 调用极易成为性能瓶颈，因此制定了以下专项优化策略。

### 6.1 外部系统交互优化策略
1. **调用 `edgen_event` 召回用户**：
   - 下游 `edgen_event` 系统中会把活跃用户保存在内存中，本系统每次按照给定的活跃窗口（如过去2天）进行**分页召回**即可，并且可直接过滤掉无用的游客 ID，降低网络开销。
2. **调用 `edgen_event` 获取 `UserBucketResponse`**：
   - 由于查询频繁，在此环节**增加 Redis 缓存**，减少对下游底层服务的实时拉取压力。
3. **调用 `opensocial` 获取会员和 owner**：
   - 推动下游提供**批量调用的接口**，坚决避免 N+1 循环调用；同时在本地**增加 Redis 缓存**，抵挡瞬间的大量并发查询。
4. **调用算法进行打分 (Scoring)**：
   - **并发调用**：由于算法接口层面**只支持单个用户调用**（不支持批量请求），本系统采用**并发线程池**（推荐结合 Java 21 虚拟线程）进行海量并发调用。
   - **N 减量**：通过前置的活跃度召回和强规则过滤，尽量将进入算法层的最终用户量从百万级降至千级/万级。
5. **调用 `memory` 服务**：
   - 同样采用**并发调用**机制获取用户记忆/偏好；并且**增加 Redis 缓存**，利用短期缓存抵抗针对同类用户的密集事件冲击。

### 6.2 数据库查询优化
- **倒排索引**：在阿里云 OTS 中对 `tracker_conditions` 的 `match_key` 和 `match_values` 开启多元索引 (SearchIndex)，以支持高性能的包含查询。
- **缓存热点 Tracker**：将高频被匹配的 Tracker（如 Ticker=AAPL）缓存至 Redis，减少 OTS 读写压力。

### 6.3 非功能性要求 (NFR)
- **性能目标**：
    - **MatchEngine**: 单事件匹配耗时 < 50ms (10,000 Tracker 规模)。
    - **Ingest**: 支持 2000 TPS 并发入站。
    - **Scoring**: 算法返回延迟控制在 500ms 内。
- **可观测性 (Metrics)**：
    - `tick.ingest.throughput`: 入站吞吐量。
    - `tick.match.latency`: MatchEngine 匹配耗时。
    - `tick.proactive.recall.size`: 每次事件召回的用户数。
    - `tick.scoring.latency`: 算法服务调用延迟。
- **可靠性**：
    - **消费级幂等**：MQ 消费入口基于 `event_id` 防重，处理完成的事件存入 Redis 保留 3 小时，直接拦截短时间内重复的事件流。
    - **投递级幂等 (用户级去重)**：使用 `{event_id}:{user_id}` 组合 Key 在 Redis 中记录发送状态，保证同一事件绝对不会对同一用户发送两次；同时向外所有投递携带 `delivery_id` 供下游去重。
    - **熔断**：算法服务连续失败 5 次后，Proactive 流水线自动降级，仅推送 Tracker 命中部分。

---

## 7. 实施状态

| Phase | 名称 | 状态 |
|-------|------|------|
| 1 | 基础骨架与数据模型 (CRUD) | ✅ 已完成 |
| 2 | 事件管线与 MatchEngine | ✅ 已完成 |
| 3 | 召回合并与打分集成 | ✅ 已完成 |
| 4 | 频控、决策与投递 | ✅ 已完成 |
| 5 | 定时任务与延迟队列（ONS 事件驱动，无扫描 Job） | ✅ 已完成 |
| 6 | Tracker Brief（`getBrief`、§4.4） | 待实施 |

> 详细实施计划与每个 Phase 的任务清单见 [`plan.md`](./plan.md) 及 `plan/` 目录下的子文档。

---

## 8. 验收标准

- [ ] **架构合规**：实现双路召回（Tracker + Active User）且逻辑清晰。
- [ ] **性能达标**：单事件处理延迟（含 1000 人打分）控制在 2s 以内。
- [ ] **功能完备**：支持 Tracker CRUD、定时任务调度、卡片推送全链路。
- [ ] **可靠性**：定时任务执行成功率 > 99.9%，支持幂等去重。
- [ ] **可观测性**：各阶段（召回、过滤、评分、推送）均有详细的 Metrics 监控。
