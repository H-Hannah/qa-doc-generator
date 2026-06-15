# 技术规格：Brief 池子后端

## 文档变更记录

| 版本 | 日期 | 作者 | 状态 | 说明 |
|------|------|------|------|------|
| 1.0 | 2026-06-08 | zhaibo | 草稿 | 初始化 |
| 1.1 | 2026-06-10 | zhaibo | 草稿 | §4.2.3 补充 `dimensions`（`market`/`asset_type`），供前端页面跳转 |

## 目录

- [1. 需求分析](#1-需求分析)
- [2. 现有系统分析](#2-现有系统分析)
- [3. 方案架构](#3-方案架构)
- [4. 详细设计](#4-详细设计)
- [5. 非功能需求](#5-非功能需求)
- [6. 实施计划](#6-实施计划)
- [7. 验收标准](#7-验收标准)
- [8. 未来增强（可选）](#8-未来增强可选)

## 1. 需求分析

本文基于旧版 `tick-tracker-java-service-design.md` 与当前代码，设计 V2.7.2 Brief 后端池子能力。

### 1.1 概述（本期做）

1. 业务事件入池：去重、过滤已 Track，按算法团队返回分数降序排序。
2. 池子分页查询。
3. Free 用户每日 5 张额度。
4. 卡片已读标记。
5. `tracker_draft` 改为前端点击 Track 时同步生成（调用 `trackers-draft`）；入池阶段不生成草稿，用户首次已读时再落库 `tracker_record`。

### 1.2 本期不做

1. F6 History 页面与历史查询。
2. F8 Push 扫描与系统推送。

## 2. 现有系统分析

| 现有能力 | 代码位置 | 本次使用方式 |
| :--- | :--- | :--- |
| Proactive 事件主链路 | `liteflow/proactive-event.el.xml` | 现有流程只负责算出哪些用户值得生成 Brief 卡 |
| Tracker 召回 | `TrackerRecallHandler` | 不直接复用 Handler，只复用其底层 `MatchEngine` |
| Tracker 条件匹配 | `MatchEngine.match(event)` | 判断用户是否已有匹配 Tracker，用于过滤已 Track 用户 |
| Tracker 记录 | `tracker_record` / `RemoteTrackerRecordServiceImpl` | 复用为 Brief 已读归档存储（非入池主存） |
| Tracker 已读 | `Tracker.unread_count` | 不复用；Brief 需要单卡 `read_at` |
| 会员判断 | `KMemberReference` | 复用判断 Pro/Free |

关键判断：

1. Brief 未读池主存储在 Redis；`tracker_record.tracker_id = "0"` 用于已读归档记录。
2. Track 成功后，不修改该卡 `tracker_id`；只将池子卡标记为已读并归档，因此它从未读 Brief 池查询中移出。
3. 已有真实 Tracker 命中类似事件时，`MatchEngine.match(event)` 会返回该用户的 ACTIVE Tracker，后续 Brief 生成前可据此过滤。
4. `content` 字段由 Perplexica 生成，格式为 `<dynamic_ui ...>...</dynamic_ui>`，本系统只透传与存储，不解析内部结构。
5. 图片处理规则：Perplexica 在 `content` 的 `dynamic_ui.props` 中补充 `source/eventCategory/eventType/metrics/business`；前端按 `eventCategory` 分流取图。

## 3. 方案架构

```mermaid
sequenceDiagram
  autonumber
  
  %% 定义参与者
  participant UP as 上游业务事件(opendata/mixture)
  participant TR as edgen-tracker
  participant PX as Perplexica
  participant REDIS as Redis
  participant OS as opensocial
  participant APP as App

  UP->>TR: TrackerEventConsumer 接收事件
  
  %% 核心内处理高亮
  note over TR: 核心流转: Validate -> Match -> Append
  TR->>TR: eventValidate -> strategyMatch -> entityStreamAppend
  TR->>TR: trackerRecall/activeUserRecall -> mergeRecallResult -> preFilter
  TR->>TR: algorithmScoring -> gateDecision

  %% 使用 RGB 颜色或透明度优化分支流向
  rect rgb(240, 248, 255)
    note right of TR: 【分支】命中 Tracker 投递
    alt 命中 Tracker 投递
      TR->>TR: frequencyControl
      TR->>TR: delivery
    end
  end

  rect rgb(245, 245, 245)
    note right of TR: 【分支】命中 Brief 生成 (LLM 异步交互)
    alt 命中 Brief 生成
      TR->>TR: gateDecision(brief)
      TR->>PX: 发起 Brief 生成任务(携带 priority/score/event_type/source)
      PX->>TR: 回传 title/description/content/importance/stop/push
      TR->>REDIS: 写入 tracker:proactive:record + tracker:proactive:pool（仅 Redis）
      TR->>REDIS: 刷新 tracker:proactive:pool 缓存索引
    end
  end

  TR->>TR: 主流程：若 stop=true，则更新对应 tracker 状态

  %% 客户端与网关交互区
  rect rgb(253, 245, 230)
    APP->>OS: 查询/生成Draft/创建Tracker/已读
    OS->>TR: 点击 Track 时同步生成 tracker_draft
    OS->>TR: 已读时写 tracker_record 归档
    OS->>REDIS: 读写池子/额度缓存
    OS-->>APP: 返回 Brief 结果
  end
```

说明：

1. Push 仍走原 `frequencyControl -> delivery`。
2. Brief 不走系统 Push；`gateDecision` 通过只表示该用户需要生成 Brief 卡。
3. 算法结果中的 `priority/score/event_type/source` 输入到 `delivery`（投递字段定义见 10.1 E）。
4. Perplexica 回调 `title/description/content/importance/stop/push` 到达后，先写 Redis 卡片主数据与池索引。
5. 回调字段 `importance/push/stop` 在写 Redis 时一并持久化。
7. `stop=true` 时在主流程内更新对应 tracker 状态。
8. `push` 字段本期仅记录，不触发推送（更新卡片发推送能力本期不实现）。
9. 真正入池发生在 Redis 写入成功后；`tracker_record` 仅在首次已读时归档。

## 4. 详细设计

### 4.1 tracker_record 扩展

在现有 `tracker_record` 上扩展字段，避免新建 Brief 表。

| 字段 | 类型 | 索引 | 说明 |
| :--- | :--- | :--- | :--- |
| `read_at` | long | 新增 | 单卡已读时间；null 表示未读 |
| `description` | string | 新增 | 卡片摘要文案，UI 主卡展示 `title + description` |
| `importance` | long | 新增 | 重要性字段，用于排序与展示 |
| `stop` | bool | 新增 | 是否结束对应 tracker（`true` 时在主流程更新 tracker 状态） |
| `push` | bool | 新增 | 是否建议推送（本期只记录，不触发推送） |

`tracker_id`、`owner_id`、`event_id`、`title`、`content` 等字段沿用 `tracker_record` 现有定义，不在本节重复展开。

### 4.2 业务事件入池

入池相关数据存储方案（按业务逻辑内聚说明）：

| Redis Key | 数据结构 | 存储内容 |
| :--- | :--- | :--- |
| `tracker:proactive:record:{userId}` | HASH（field=`recordId`） | 卡片完整内容（`title/description/content/event_type/tracker_key/importance/stop/push/createdAt`） |
| `tracker:proactive:pool:{userId}` | ZSET | 未读池索引（member=`recordId`，score=`pool_score`，由 `importance + event_time` 组合计算） |
| `tracker:proactive:dedupe:{userId}:{eventDedupeKey}` | STRING（TTL **1h**） | 入池去重占位（值可固定为 `1`）；卡在池期间靠 SET NX 防重，**已读/淘汰出池时主动 DEL**，TTL 仅兜底孤儿 key（不拉长至池子 30d，避免 Redis 内存膨胀） |
| `tracker:proactive:quota:{userId}` | HASH | 已读额度状态（`read/dailyLimit/lastReadAt`） |
| `tracker:proactive:draft:{userId}:{recordId}` | STRING | 草稿缓存（`TrackerDraftDTO` JSON），同一 record 幂等返回相同预生成 `id` |

已读归档：`tracker_record(tracker_id=0)`（仅首次已读时写入）。

清理规则：池子淘汰或已读移除 `tracker:proactive:pool:{userId}` 成员时，同步 `HDEL tracker:proactive:record:{userId} {recordId}`，并 `DEL tracker:proactive:dedupe:{userId}:{eventDedupeKey}`（`eventDedupeKey` 一般为 `eventId`）。

#### 4.2.1 过滤规则

| 顺序 | 过滤项 | 规则 |
| :--- | :--- | :--- |
| 1 | 去重 | edgen-tracker 保存 record 前校验同一用户同一 `eventDedupeKey` 只保留一张卡 |
| 2 | 已 Track 精确过滤 | 同一 `event_id` 已创建真实 Tracker，不生成 Brief 卡 |
| 3 | 已 Track 相似过滤 | `MatchEngine.match(event)` 返回该 user 的 ACTIVE Tracker，不入池 |
| 4 | 容量过滤 | 池子超过 30 张时淘汰最低 `pool_score` 卡（即低 importance 优先淘汰；importance 相同则更旧事件优先淘汰） |
| 5 | tracker_key 校验 | 无法从 `content.props.source` 解析出有效 `tracker_key` 的回调拒绝入池 |

#### 4.2.2 trackerId=0 如何达到“推送卡片”效果

1. `algorithmScoring` 对候选用户打分。
2. `gateDecision` 判断用户达到 Brief 生成阈值。
3. edgen-tracker 向 Perplexica 发起 Brief 生成任务，任务中携带 `tracker_id="0"`、`priority/score/event_type/source`。
4. Perplexica 回调 `title/description/content/importance/stop/push` 后写入 Redis 卡片数据。
5. edgen-tracker 在写 Redis 时执行两件事：写入 `importance`、按 `stop` 更新 tracker 状态。
7. `push` 本期仅写入记录，不触发推送动作。
8. 保存 Redis 卡片成功后，才将该 record 同步到 Brief 池查询索引。
9. App 通过池子查询接口看到这些记录，就等价于“卡片进入 Brief 池”。

#### 4.2.3 卡片图片出图逻辑

Perplexica 在 `content`（`dynamic_ui`）的 `props` 中补充以下机器可读字段，前端据此决定图片来源：

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `source` | object | 事件主体信息（如 `ticker/theme/guru/...`） |
| `business` | object | 业务来源信息（对齐 opendata/mixture 出站：`type` + `id`） |
| `dimensions` | object | 扩展维度（`Map<String, List<String>>`）；`business.type` 为 `STOCK`/`TOKEN` 时，前端据此读取 `ticker`、`market`、`asset_type` 完成标的详情页跳转 |
| `eventCategory` | string | 图片分流类别（`NEWS` / `THEME` / `INSTITUTIONAL` / 其他） |
| `eventType` | string | 事件类型（用于兜底图片名，等价于历史 `event_type` 语义） |
| `metrics` | object | 扩展指标（NEWS 场景从中读取 `media_url`） |

图片分流规则（按 `eventCategory`）：

| eventCategory | 图片路径处理规则 |
| :--- | :--- |
| `NEWS` | 直接使用 `metrics.media_url` 作为图片路径 |
| `THEME` | 从 `source.theme` 取值，标准化为 `xxx_xxx` 后拼接 `{image_domain}/{image_key}` |
| `INSTITUTIONAL` | 从 `source.guru` 取值，标准化为 `xxx_xxx` 后拼接 `{image_domain}/{image_key}` |
| 其他 | 使用 `eventType`（即 `event_type` 语义）作为图片名称拼接 `{image_domain}/{eventType}` |

页面跳转（按 `business.type` + `dimensions`）：

| business.type | 跳转所需 dimensions | 说明 |
| :--- | :--- | :--- |
| `STOCK` | `ticker`、`market`、`asset_type` | 跳转股票详情页 |
| `TOKEN` | `ticker`、`asset_type` | 跳转 Token 详情页 |
| 其他 | — | 本期不走标的详情页跳转 |

`dimensions` 由 Perplexica 从上游 `ProactiveEvent.dimensions` 透写入 `props`，结构与 opendata/mixture 出站一致。标的类事件至少包含：

```json
"dimensions": {
  "ticker": ["NVDA"],
  "market": ["US"],
  "asset_type": ["STOCK"]
}
```

- `ticker`：标的代码，与 `source.ticker` 一致（上游 enrich 从 `source` 复制）。
- `market`：股票市场，如 `US`、`HK`（仅 `STOCK` 场景由上游 enrich 填充）。
- `asset_type`：资产大类，`STOCK` 或 `TOKEN`（与 `business.type` 为标的类时应对齐）。

补充约束：

1. 标准化规则统一为：去特殊符号、去空格、转小写、下划线连接（`xxx_xxx`）。
2. `THEME/INSTITUTIONAL` 场景若对应 source 字段缺失，降级走“其他”规则（使用 `eventType`）。
3. `NEWS` 场景若 `metrics.media_url` 缺失，降级走“其他”规则（使用 `eventType`）。
4. `image_domain` 由前端配置中心统一下发，后端不感知环境域名差异。
5. resize 参数由前端根据页面位（卡片流/详情）拼接，后端不参与。

`record.content`（`dynamic_ui`）修改后结构示例：

```json
<dynamic_ui collapsed="false" tracker_id="328261038229160471">{
  "root": "container",
  "elements": {
    "container": {
      "type": "NotificationCardContainer",
      "props": {
        "label": "Track for you",
        "title": "Broadcom财报后暴跌12%拖累半导体板块...",
        "generatedAtMs": 1780574119534,
        "trackerId": "328261038229160471",
        "source": {
          "ticker": "NVDA",
          "theme": "ai & tech",
          "guru": "warren buffett",
          "topic": "semiconductor cycle"
        },
        "business": {
          "type": "STOCK",
          "id": "NVDA"
        },
        "dimensions": {
          "ticker": ["NVDA"],
          "market": ["US"],
          "asset_type": ["STOCK"]
        },
        "eventCategory": "NEWS",
        "eventType": "price_change",
        "metrics": {
          "media_url": "https://cdn.example.com/news/nvda.png",
          "change_pct_1d": 12.3
        }
      },
      "children": [
        "notice-text"
      ]
    },
    "notice-text": {
      "type": "NotificationText",
      "props": {
        "text": "..."
      },
      "children": []
    }
  }
}</dynamic_ui>
```

`business` 字段取值约束（对齐 opendata/mixture 现网契约）：

1. 出站仅包含 `type` 与 `id`；`type` 业务类型按现网枚举取值：
   - opendata：`STOCK`、`TOKEN`、`THEME`、`OPPORTUNITY`、`NEWS`、`COVERAGE`
   - mixture：`STOCK`、`TOKEN`、`OPPORTUNITY`、`NEWS`
   - Brief 契约按并集接收：`STOCK`、`TOKEN`、`THEME`、`OPPORTUNITY`、`NEWS`、`COVERAGE`
2. `asset_type` 写在 `dimensions.asset_type`，不作为 `business` 子字段出站。

#### 4.2.4 tracker_draft 的 condition 生成规则（点击 Track 同步生成）

`tracker_draft` 由前端点击 Track 时调用 `POST /v2/tracker/trackers-draft` 同步生成。condition 统一采用“按 source 全事件监听”：

- 主体范围：`source_key/source_values`
- 触发逻辑：统一全事件监听（不下发具体指标阈值）

统一约束：

1. `condition_logic` 默认 `AND`。
2. 主体范围按事件类型唯一映射写入 `source_key/source_values`（`ticker/theme/guru/topic` 四选一，不同时存在）。
3. `match_key` 直接承载主体类型（`ticker/theme/guru/topic`）。
4. Brief 草稿不生成具体 numeric 阈值条件。
5. 推荐统一表达：`condition_type=tag_match, match_key={source_key}, match_values=["{source_value}"]`（按主体精确监听）。

按事件族模板：

| source 类型 | 主体范围（source） | 触发条件（condition） |
| :--- | :--- | :--- |
| ticker | `source_key=ticker` | `condition_type=tag_match, match_key=ticker, match_values=["{ticker}"]` |
| theme | `source_key=theme` | `condition_type=tag_match, match_key=theme, match_values=["{theme}"]` |
| guru | `source_key=guru` | `condition_type=tag_match, match_key=guru, match_values=["{guru}"]` |
| topic | `source_key=topic` | `condition_type=tag_match, match_key=topic, match_values=["{topic}"]` |

点击 Track 同步生成要求：

1. 点击 Track 时必须同步生成：`tracker_draft`（含完整 `conditions`）。
2. `tracker_draft` 必须是可直接调用 createTracker 的完整请求体（包含 `source_key/source_values` 与完整 `conditions`）。
3. 如条件提取失败，edgen-tracker 回退到最小可用草稿（主体范围与 `tag_match` 主体条件保持一致），避免出现不可 Track 卡片。
4. 草稿仅用于当前创建流程，不作为 Brief 入池字段持久化。

固定文案模板：

1. `source=ticker`
   - title 模板: `Track {ticker} updates`
   - description 模板: `We will help you track {ticker} price, news, research, earnings, and other important events.`
2. `source=theme`（仅 `sector_rotation`、`theme_change`）
   - title 模板: `Track {theme} momentum updates`
   - description 模板: `We will help you track {theme} rotation and theme price movement events.`
3. `source=guru`（仅 `13f_new_position`、`13f_increase`、`13f_decrease`、`13f_exit`）
   - title 模板: `Track {guru} position change updates`
   - description 模板: `We will help you track {guru} position change events and major holding adjustments.`
4. `source=topic`
   - title 模板: `Track {topic} updates`
   - description 模板: `We will help you track {topic} related news, sentiment shifts, and regulatory developments.`

说明：上述为固定句式，必须替换为具体 source 值（例如 `Track NVDA updates`、`Track AI momentum updates`、`Track Warren Buffett position change updates`）。

#### 4.2.5 condition 生成实现步骤

为保证可实现、可回放、可排障，点击 Track 时按以下步骤同步生成 `tracker_draft.conditions`：

1. **读取输入**：根据 `record_id` 从 `tracker:proactive:record:{userId}` 读取 `event_type/event_source/metrics/dimensions/content` 与用户信息。
2. **标准化事件**：映射为统一结构 `NormalizedEvent`（主体候选 `ticker/theme/guru/topic`）。
3. **选择主体范围**：按事件类型唯一映射生成 `source_key/source_values`（`ticker/theme/guru/topic` 四选一）；为空则直接走降级模板。
4. **命中规则模板**：按 source 类型命中固定模板，确定固定文案与全事件监听条件。
5. **生成固定文案**：按 source 类型套用固定句式，并将具体 source 值替换进 `title/description`（不替换指标变量）。
6. **组装草稿**：生成完整 `tracker_draft`（`title/description/condition_logic/conditions`），其中 `conditions` 统一为 `tag_match` 主体条件（`match_key={source_key}, match_values=["{source_value}"]`）。

#### 4.2.6 高阶门控：进入算法打分前的事件阈值（delivery-strategies.yml）

为降低高频价格/成交量事件噪音，可在 `delivery-strategies.yml` 的每个事件下补充：

```yaml
eventSchema:
  constraints:
    scoringGate:
      enabled: true
      mode: all   # all=AND，any=OR
      rules:
        - field: change_pct_1d
          source: metrics
          op: abs_gte
          value: 10
```

约束说明（简版）：
1. `rules` 仅 1 条时，不涉及 OR/AND；该条件必须满足。
2. `mode=all` 表示多条件 AND；`mode=any` 表示多条件 OR。
3. 阈值门控仅影响“是否进入算法打分”，不改变已命中 Tracker 的优先语义。
4. 实现：LiteFlow 节点 `scoringGate`（位于 `algorithmScoring` 之前），配置挂载于 `delivery-strategies.yml` 的 `eventSchema.constraints.scoringGate`。

已配置事件（其余事件暂不配置）：

| 类别 | `event_type` | 规则摘要 |
| :--- | :--- | :--- |
| 价格 | `price_change` / `price_52w_extreme` / `price_gap` / `price_breakout` | `change_pct_1d` `abs_gte` 10 |
| 成交量 | `volume_surge` | `volume_ratio_vs_avg` `gte` 2 |
| 成交量 | `volume_anomaly` | `volume_ratio_vs_20d` `gte` 2 |
| 成交量 | `volume_shrink` | `volume_ratio_vs_20d` `lte` 0.5 |
| 价量组合 | `price_volume_resonance` / `price_volume_divergence` | `change_pct_1d` `abs_gte` 10 **且** `volume_ratio_vs_avg` `gte` 2 |

### 4.3 排序策略

排序由 AI 团队输出 `importance`，edgen-tracker 基于 `importance + 事件时间` 计算池子排序分，保证同重要性下“新事件优先”。

#### 4.3.1 ZSET score 设计

1. 使用事件时间秒级值：`event_ts_sec = floor(event_time_ms / 1000)`。
2. 对 `importance` 做边界收敛：`importance_norm = min(max(importance, 0), 1000000)`。
3. 组合分数公式：`pool_score = importance_norm * 1000000000 + event_ts_sec`。
4. 写入 Redis：`ZADD tracker:proactive:pool:{userId} pool_score recordId`。
5. 排序语义：按 `pool_score DESC` 返回；当 `importance` 相等时，`event_ts_sec` 越大（事件越新）越靠前。

#### 4.3.2 职责边界

| 模块 | 职责 |
| :--- | :--- |
| 算法服务 | 产出 `importance` 分数（含策略迭代与调参） |
| edgen-tracker | 负责将 `importance + event_time` 组合为 `pool_score` 并写入 ZSET |
| opensocial 查询层 | 按 `pool_score DESC` 返回分页结果 |

#### 4.3.3 兜底策略

1. `importance` 缺失时默认 `0`；`event_time` 缺失时回退 `createdAt`（秒）。
2. 分页游标使用 `pool_score + record_id`，避免顺序抖动。

### 4.4 Free 每日 5 张额度

| 规则 | 设计 |
| :--- | :--- |
| 计数口径 | 卡片进入视口后调用已读接口 |
| Free 上限 | 每用户本地自然日 5 张 |
| Pro 用户 | 不限，但仍写 `read_at` |
| Mode A/B | 共用同一个日额度 |
| 幂等 | 同一卡重复已读不重复计数 |

额度以 Redis `tracker:proactive:quota:{userId}` 为在线事实源；`tracker_record.read_at` 仅作已读归档参考。

Hash 字段定义：

| 字段 | 类型 | 含义 |
| :--- | :--- | :--- |
| `read` | int | 当日已读计数 |
| `dailyLimit` | int | 当日额度上限（Free=5；Pro 不限时不写入限制语义） |
| `lastReadAt` | long | 最近已读时间（epoch ms），列表经 Dubbo `getProactiveLastReadAt` 透传为 `data.last_read_at` |

列表 `data.total`：固定返回 `tracker:proactive:pool:{userId}` 的 ZSET 大小（池子总卡数），与额度是否耗尽无关。

额度耗尽时的接口语义（不抛业务异常）：

| 接口 | 行为 |
| :--- | :--- |
| 列表 `GET .../trackers/0/records` | `rows=[]`，`total`=池子大小，`last_read_at` 仍返回 |
| 草稿 `POST .../trackers-draft` | 返回 `200`，`data=null`（空数据） |
| 已读 `PATCH .../records/{id}` | 返回 `200`，`remaining_quota=0`，不移除池内卡片 |

更新规则（首次 read 命中时）：

1. `HINCRBY read 1`。
2. `HSET lastReadAt {nowMs}`。
3. `HSET dailyLimit {limit}`（Free 写入当日上限）。

Redis 丢失时，可按已读归档离线修正，但在线口径以 Redis 为准。

### 4.5 卡片已读标记
1. 若卡片仍在 Redis 未读池，则判定为首次 read。
2. 首次 read 时执行：从 Redis 未读池移除、更新 `tracker:proactive:quota:{userId}`、归档写入 `tracker_record(read_at=now)`。
3. 若卡片已不在 Redis 未读池，直接返回成功，不重复扣额度。
4. 已读接口响应返回 `remaining_quota`：Free 返回剩余额度；不限用户返回 `-1`。
5. 已读后该卡不再出现在池子查询结果中。
6. 列表查询时经 `getProactiveLastReadAt` 将 `tracker:proactive:quota:{userId}.lastReadAt` 透传到 `data.last_read_at`。
7. Free 额度耗尽后，列表不返回 `rows`，但 `total` 仍返回池子规模；草稿/已读接口返回空数据或 `remaining_quota=0`，不抛异常。

### 4.6 Track 流程（点击按钮同步生成草稿）
1. 前端查询 Brief 列表，仅获取卡片展示字段（不含 `tracker_draft`）。
2. 用户点击 Track，前端调用 `POST /v2/tracker/trackers-draft` 同步生成草稿。
3. 前端展示草稿（title/description/conditions）供用户确认。
4. 用户确认后，前端调用现有创建 Tracker 接口。
5. 创建成功后，前端调用已读接口将卡片标记已读并移出池子。

效果：

1. 当前卡仍保留 `tracker_id=0`，但因 `read_at` 有值，不再出现在未读 Brief 池查询中。
2. 后续同一 event 通过“已创建真实 Tracker”的精确过滤拦截，不再入池。
3. 后续类似 event 通过 `MatchEngine.match(event)` 命中真实 Tracker 进行软过滤，避免语义近似重复。

### 4.7 API 变更汇总

复用 Tracker 路径承载 Brief 查询能力。

| 功能 | 变更 |
| :--- | :--- |
| Draft 生成（外部） | 新增同步草稿接口 `POST /v2/tracker/trackers-draft` |
| Perplexica 投递（内部） | 请求体含 `event/user`（不包含 `tracker_draft`） |
| Perplexica 回调（内部） | 回传 `title/description/content/importance/stop/push` |
| 池子分页查询 | 分页返回未读卡，按 `pool_score DESC`（importance 相同按事件时间倒序），并返回 `tracker_key` 与 `data.last_read_at` |
| 已读标记 | 幂等移除 Redis 未读池并归档写 `read_at`，响应返回 `remaining_quota`（不限为 `-1`） |
| Track 成功 | 草稿接口 + 创建 Tracker + 已读接口；前端三次调用：生成草稿、创建 Tracker、标记已读 |

#### 4.7.1 接口契约明细

Swagger 路径：
[https://gitlab.com/Keccak256-evg/gwave-dev/opensocial/-/blob/ospdev_20260608_brief/opensocial-tracker/src/main/resources/openapi.yaml?ref_type=heads](https://gitlab.com/Keccak256-evg/gwave-dev/opensocial/-/blob/ospdev_20260608_brief/opensocial-tracker/src/main/resources/openapi.yaml?ref_type=heads)


#### A. 池子分页查询

```http
GET /v2/tracker/trackers/{id}/records?owner_id={ownerId}&limit={limit}&next_token={token}
```

请求参数：

| 参数 | 位置 | 类型 | 必填 | 约束 |
| :--- | :--- | :--- | :--- | :--- |
| `id` | path | string | 是 | Tracker 标识（Brief 场景固定传 `0`） |
| `limit` | query | int | 是 | 默认 `20`，范围 `1~100` |
| `next_token` | query | string | 否 | 首次查询不传；翻页时原样透传上次响应中的 `data.next_token`（BASE64 不透明游标，前端无需解析） |
| `owner_id` | query | string | 否 | 按 owner 过滤 |

响应体（示例）：

```json
{
  "code": 0,
  "msg": "success",
  "data": {
    "rows": [
      {
        "id": "r_123",
        "tracker_id": "0",
        "owner_id": "u_123",
        "event_id": "evt_abc",
        "created": 1780801111000,
        "modified": 1780801111000,
        "title": "NVDA is now investor's darling of growth stocks",
        "description": "NVIDIA 受 AI 需求驱动，估值与交易热度同步抬升。",
        "content": "<dynamic_ui ...>...</dynamic_ui>",
        "tracker_key": "dGlja2VyOk5WREE="
      }
    ],
    "limit": 20,
    "total": 1,
    "next_token": "eyJzIjoxMDAwLCJpZCI6InJfMTIzIn0=",
    "last_read_at": 1780801111000
  }
}
```

响应字段说明：

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `code` | int | 响应状态码 |
| `msg` | string | 响应信息 |
| `data.rows` | array | 当前页记录列表 |
| `data.limit` | int | 分页大小 |
| `data.total` | int | 总量（可用时返回） |
| `data.next_token` | string/null | 下一页游标（BASE64 编码的不透明字符串）；无更多数据时为空；客户端透传即可 |
| `data.last_read_at` | long/null | 最近已读时间（epoch ms） |

`data.rows` 内关键字段：

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `id` | string | 卡片唯一标识 |
| `title` | string | 卡片标题 |
| `description` | string | 卡片摘要文案，供主卡直接展示 |
| `tracker_key` | string | Track 按钮判定键，对外 BASE64 编码（明文如 `ticker:NVDA`） |
| `content` | string | dynamic_ui 详情内容，透传且其 `props` 内包含 `source/eventCategory/eventType/metrics` 供前端取图 |

---

#### B. 卡片已读标记

```http
PATCH /v2/tracker/records/{id}
```

请求参数：无请求体（仅 path 参数 `id`）。

响应参数：

| 字段 | 类型 | 说明 |
| :--- | :--- | :--- |
| `code` | int | 响应状态码 |
| `msg` | string | 响应信息 |
| `data.remaining_quota` | int | 剩余额度；Free 返回 `0~5`，不限用户返回 `-1` |

语义约束：

1. 幂等：同一卡重复调用保持成功，不重复计数。
2. 归属校验：仅允许卡片 `owner_id` 本人调用。
3. `id` 必须属于 `tracker_id="0"` 的 Brief 记录。

---

#### C. Track Draft 同步生成

```http
POST /v2/tracker/trackers-draft
```

请求体：

```json
{
  "record_id": "r_123"
}
```

响应体（示例）：

```json
{
  "code": 0,
  "msg": "success",
  "data": {
    "title": "Track NVDA updates",
    "description": "We will help you track NVDA price, news, research, earnings, and other important events.",
    "condition_logic": "AND",
    "conditions": [
      {
        "condition_type": "tag_match",
        "match_key": "ticker",
        "match_op": "in",
        "match_values": [
          "NVDA"
        ],
        "source_key": "ticker",
        "source_values": [
          "NVDA"
        ]
      }
    ]
  }
}
```

语义约束：

1. 归属校验：仅允许卡片 `owner_id` 本人调用。
2. 输入校验：`record_id` 必须属于 `tracker_id="0"` 且仍在 Brief 池中。
3. 幂等性：同一 `record_id` 多次调用返回等价草稿（含相同预生成 `id`、条件与文案）；服务端以 Redis `proactive:draft:{ownerId}:{recordId}` 缓存。
4. 防重复创建：`createTracker` 使用草稿返回的 `id` 作为主键幂等（同一 `id` 重复创建返回已有 `tracker_id`）；**无需再传 `record_id`**。
5. 失败兜底：条件提取失败时返回最小可用草稿。

---

#### D. createTracker（外部复用）

```http
POST /v2/tracker/trackers
```

请求体（示例）：

```json
{
  "title": "Track NVDA updates",
  "owner_id": "u_123",
  "description": "We will help you track NVDA price, news, research, earnings, and other important events.",
  "condition_logic": "AND",
  "conditions": [
    {
      "condition_type": "tag_match",
      "match_key": "ticker",
      "match_op": "in",
      "match_values": [
        "NVDA"
      ],
      "source_key": "ticker",
      "source_values": [
        "NVDA"
      ]
    }
  ],
  "id": "pre-gen-tracker-id",
  "created_by": "USER_CLICK",
  "request_id": "brief-r_123-u_123"
}
```

请求字段说明（与 OpenAPI `CreateTrackerRequest` 对齐）：

| 字段 | 类型 | 必填 | 说明 |
| :--- | :--- | :--- | :--- |
| `title` | string | 是 | Tracker 标题（maxLength=200） |
| `owner_id` | string | 是 | 用户 ID；若前端传入必须与鉴权用户一致 |
| `condition_logic` | string | 是 | 条件组合逻辑：`AND`/`OR` |
| `conditions` | array | 是 | 条件数组，最少 1 条（元素结构见 `TrackerCondition`） |
| `id` | string | 否（Brief 必填） | 草稿预生成的 tracker ID，作为创建主键（幂等） |
| `description` | string | 否 | Tracker 描述 |
| `payload` | string | 否 | 业务载荷（JSON string） |
| `created_by` | string | 否 | 创建来源：`USER_CLICK`/`AI_DIALOG` |
| `request_id` | string | 否 | 幂等键；重复请求应返回幂等成功语义 |

响应体（示例）：

```json
{
  "code": 0,
  "msg": "success",
  "data": {
    "tracker_id": "328261038229160471"
  }
}
```

语义约束：

1. 成功创建返回 HTTP `201`（Created），响应体含 `data.tracker_id`。
2. 若传 `request_id`，重复请求应按幂等语义处理（可返回同一 `tracker_id`）。
3. Brief 流程须传草稿返回的 `id`；同一 `id` 重复创建返回同一 `tracker_id`（无需传 `record_id`）。
4. Brief 流程中该接口由前端在草稿确认后调用；本设计不新增 createTracker 的后端实现，仅复用现有契约。

---

#### E. Perplexica 回调（内部）

```http
POST /internal/brief/records/callback
```

请求体关键字段：

| 字段 | 类型 | 必填 | 说明 |
| :--- | :--- | :--- | :--- |
| `title` | string | 是 | 卡片标题 |
| `description` | string | 是 | 卡片摘要 |
| `content` | string | 是 | 卡片 dynamic_ui 内容 |
| `importance` | long | 是 | 排序分值 |
| `stop` | bool | 是 | 是否结束对应 tracker |
| `push` | bool | 是 | 是否建议推送（本期仅记录） |

---

#### F. Perplexica 投递（内部）

```http
POST /api/agent/proactive/deliver
```

请求体关键字段（数组项 `ProactiveDeliverItem`）：

| 字段 | 类型 | 必填 | 说明 |
| :--- | :--- | :--- | :--- |
| `event.eventId` | string | 是 | 事件唯一标识 |
| `event.eventType` | string | 是 | 事件类型 |
| `event.eventCategory` | string | 是 | 事件分类 |
| `event.source` | object | 是 | 主体信息（ticker/theme/guru/topic 等） |
| `event.dimensions` | object | 否 | 扩展维度 |
| `event.metrics` | object | 否 | 扩展指标 |
| `event.textSummary` | string | 否 | 事件摘要 |
| `event.business` | object | 否 | 业务来源信息 |
| `event.timestamp` | string | 是 | 事件时间（ISO-8601） |
| `user.userId` | string | 是 | 投递用户 |
| `user.trackerId` | string | 否 | 关联 tracker 标识（Brief 场景可为 `"0"`） |
| `user.targetScores` | array | 否 | 分数信息（target/score） |

#### 4.7.2 组件关系

```mermaid
classDiagram
  class BriefPoolRecordHandler {
    +processScoredEvent(event, users)
    -filterTracked()
    -resolveImportance()
    -buildPoolScore()
    -applyTrackerLifecycle()
  }

  class TrackerDraftService {
    +createTrackerDraft(recordId, ownerId)
    -resolveSourceScope()
    -buildTagMatchCondition()
  }

  class TrackerRecordRepository {
    +save(record)
    +update(record)
    +listTrackerRecords(trackerId, ownerId, token, limit)
  }

  class BriefPoolCache {
    +zadd(userId, recordId, importance)
    +remove(userId, recordId)
    +quota(userId, localDay)
  }

  class MatchEngine {
    +match(event)
  }

  class OpensocialTrackerApi {
    +listRecords(trackerId)
    +createDraft(recordId)
    +updateRecord(recordId)
  }

  BriefPoolRecordHandler --> MatchEngine
  BriefPoolRecordHandler --> TrackerRecordRepository
  BriefPoolRecordHandler --> BriefPoolCache
  TrackerDraftService --> BriefPoolCache
  OpensocialTrackerApi --> TrackerRecordRepository
  OpensocialTrackerApi --> BriefPoolCache
  OpensocialTrackerApi --> TrackerDraftService
```

## 5. 非功能需求

| 模块 | 变更 |
| :--- | :--- |
| edgen-tracker-dal | `TrackerRecordDO` 增加 `read_at/description/importance/stop/push` |
| edgen-tracker-server | 增加 Brief 生成决策、Track 按钮同步草稿生成、Redis 未读池主存、首次已读归档落库、tracker 生命周期更新 |
| edgen-tracker-api | 扩展 `TrackerRecordDTO`（含 `description/tracker_key/importance/stop/push`）、`UpdateTrackerRecordRequest` |
| opensocial-tracker | 在 OpenAPI YAML 中补充 Brief 接口契约（路径定义见 10.1），由代码生成流程产出模型与接口代码 |
| Perplexica | 生成 `title/description/content(dynamic_ui)/importance/stop/push` 回调保存 Brief record |
| Redis | 作为池子主存、去重与额度在线事实层 |

## 6. 实施计划

### 阶段 1：入池与查询主链路

**任务：**
1. 实现入池链路：去重、已 Track 过滤、Perplexica 回调写 Redis、池子索引写入。
2. 实现查询链路：`GET /v2/tracker/trackers/0/records` 分页返回，按 `pool_score DESC` 稳定翻页。
3. 完成 Redis 数据结构接入：`tracker:proactive:record`、`tracker:proactive:pool`、`tracker:proactive:dedupe`。

**验收标准：**
- 入池链路可完成去重与过滤，重复事件不重复入池。
- 查询链路返回字段与接口契约一致，且不包含 `tracker_draft`。
- 同 `importance` 下按事件时间倒序返回，`next_token` 可稳定翻页。
- 列表在 `data.last_read_at` 返回最近已读时间，用于前端最近已读时间展示。

**依赖：**
- Perplexica 回调字段 `title/description/content/importance/stop/push` 稳定可用。
- Redis 集群与 key 前缀配置可用。

**风险：**
- 回调抖动导致短时入池延迟。
- Redis 热 key 或慢命令影响查询时延。

### 阶段 2：Track 与已读闭环

**任务：**
1. 实现草稿接口：`POST /v2/tracker/trackers-draft`，基于 `record_id` 同步生成草稿。
2. 实现已读接口幂等行为：`PATCH /v2/tracker/records/{id}`，首次已读移池并归档。
3. 打通 Track 闭环：草稿生成 -> createTracker -> 已读移池。

**验收标准：**
- 草稿接口返回 `BaseResponse + data(TrackerDraft)` 结构，字段与 YAML 一致。
- 已读接口重复调用不重复计数，`remaining_quota` 返回符合约定（不限为 `-1`）。
- Track 成功后当前卡片不再出现在未读池中。

**依赖：**
- opensocial 现有 createTracker 接口可复用。
- `tracker:proactive:quota:{userId}` 在线计数口径可用。

**风险：**
- 前端多次点击导致并发请求，需要依赖接口幂等与前端防抖。
- createTracker 成功但已读调用失败导致短暂状态不一致。

### 阶段 3：联调与压测验收

**任务：**
1. 完成端到端联调：入池、查询、draft、createTracker、已读、二次过滤。
2. 执行核心接口压测：`GET /v2/tracker/trackers/0/records`、`PATCH /v2/tracker/records/{id}`。
3. 验证降级与稳定性：回调失败重试、Redis 短时抖动场景。

**验收标准：**
- 联调覆盖通过：图片规则、Track 按钮流程、已读后移池行为符合设计。
- 压测输出包含吞吐、成功率、错误码分布、P50/P90/P95/P99。
- Redis 指标（命中率、慢命令、内存、key 增速）在可接受范围内。

**依赖：**
- 压测环境与生产拓扑关键配置一致。
- 完整埋点与日志可观测能力可用。

**风险：**
- 流量模型与真实用户行为不一致导致结果偏差。
- 外部依赖波动影响压测结论稳定性。

## 7. 验收标准

| 编号 | Given | When | Then | 验证方式 |
| :--- | :--- | :--- | :--- | :--- |
| AC-1 | 同一用户同一事件重复进入 | 再次入池 | 只保留一张 record | 单元测试 |
| AC-2 | 用户已有真实 Tracker 命中该事件 | 入池处理 | 不创建 `tracker_id=0` record | Mock `MatchEngine` |
| AC-4 | 事件通过 scoring/gate | Perplexica 回调保存 | 写入 Redis 卡片主数据并进入池子 | 集成测试 |
| AC-5 | 池子有 30 张 | 新卡入池 | 最低 `pool_score` 卡被淘汰（importance 相同时更旧事件先淘汰） | Redis/OTS 测试 |
| AC-6 | 查询池子接口 | 用户有未读卡 | 按 `pool_score DESC` 分页返回（importance 相同按事件时间倒序） | API 测试 |
| AC-7 | Free 用户首次 read 第 5 张 | 调已读接口 | 响应返回 `remaining_quota=0` | API 测试 |
| AC-8 | 不限用户调用已读接口 | 调已读接口 | 响应返回 `remaining_quota=-1` | API 测试 |
| AC-9 | 同一卡重复 read | 连续 `PATCH records/{id}` | quota 只增加一次 | 幂等测试 |
| AC-11 | 用户点击 Track | 先调 `POST /v2/tracker/trackers-draft`，再调 createTracker | 草稿同步生成成功且可直接用于创建 Tracker | API 测试 |
| AC-12 | 用户确认创建成功 | 调现有创建 Tracker 接口后再调已读接口 | 池子查询不再返回该卡 | API 测试 |
| AC-13 | 前端按规则渲染图片 | 查询 briefs | `NEWS` 用 `metrics.media_url`，`THEME` 用 `source.theme`，`INSTITUTIONAL` 用 `source.guru`，其他用 `eventType` | 联调测试 |
| AC-14 | Perplexica 回调 stop=true | 回调保存 | 在主流程更新对应 tracker 状态，并完成字段持久化 | 集成测试 |
| AC-15 | 回调返回 importance 与事件时间 | record 保存 | 生成 `pool_score` 并用于 ZSET 排序；同 importance 按事件时间倒序 | 集成测试 |
| AC-16 | Perplexica 回调 push=true | 回调保存 | 字段持久化，但不触发推送 | 集成测试 |
| AC-17 | Draft 接口输入有效 `record_id` | 调 `POST /v2/tracker/trackers-draft` | 返回合法 `tracker_draft`（含 title/description/conditions） | API 测试 |
| AC-18 | 用户存在最近已读时间 | 调列表接口 | `data.last_read_at` 返回，且值等于 quota 的 `last_read_at` | API 测试 |
| AC-19 | 用户列表存在同主体多卡 | 调列表接口后创建一张 Track | 响应内 `tracker_key` 可用于前端统一隐藏同主体卡片 Track 按钮 | 联调测试 |

### 7.3 设计约束

1. Brief 未 Track 卡片统一使用 `tracker_id="0"`。
2. Track 成功后不得修改 Brief record 的 `tracker_id`，只标记 `read_at`。
3. `description` 用于 Brief 主卡摘要展示；`content` 为 Perplexica dynamic_ui，edgen-tracker 不解析。
4. `tracker_draft` 仅在点击 Track 时同步生成，不在入池阶段生成，也不在 Perplexica 回调链路透传落库。
5. 图片规则统一：`content.props` 提供 `source/eventCategory/eventType/metrics/business`；`NEWS` 取 `metrics.media_url`，`THEME` 取 `source.theme`，`INSTITUTIONAL` 取 `source.guru`，其他取 `eventType` 作为图片名。
6. 池子排序字段统一为 `pool_score`（由 `importance + event_time` 组合生成），importance 相同按事件时间倒序。
7. 回调字段 `stop` 在主流程执行 tracker 生命周期更新；`push` 本期仅记录，不执行推送。
8. Redis 是未读池在线事实层；`tracker_record` 仅承担已读归档。
9. History 和 Push 不出现在本期 API 与后台任务中。
10. 现有真实 Tracker 的 `unread_count` 不用于 Brief 卡片已读。
11. opensocial 侧接口定义仅修改 OpenAPI YAML（契约优先），不手写接口模型代码；由生成流程产出代码。

## 8. 未来增强（可选）

本节暂无（按当前需求范围不新增未来增强项）。
