# 技术规格：Moves 信号卡图表数据与 metrics 补充

## 文档变更记录


| 版本  | 日期         | 作者     | 状态  | 说明   |
| --- | ---------- | ------ | --- | ---- |
| 1.0 | 2026-06-22 | zhaibo | 草稿  | 初始版本 |
| 1.1 | 2026-06-22 | — | 修订  | 图表序列改由 edgen-tracker 回调时从 opendata 补充，Perplexica 不再写入序列 |
| 1.2 | 2026-06-22 | — | 修订  | 移除单卡 metrics 字节体积上限（原 BG-2）；仅保留序列条数截断（≤30 点） |


## 目录

- [1. 需求分析](#1-需求分析)
  - [1.8 改动结论](#18-改动结论)
- [2. 现有系统分析](#2-现有系统分析)
- [3. 方案架构](#3-方案架构)
- [4. 详细设计](#4-详细设计)
- [5. 非功能需求](#5-非功能需求)
- [6. 实施计划](#6-实施计划)
- [7. 验收标准](#7-验收标准)
- [8. 不在本文范围](#8-不在本文范围)

---

## 1. 需求分析

### 1.1 概述与范围

- **任务类型：** feature
- **输入来源：** V2.8.1 Invest Tab Moves PRD（卡片图表部分）、代码现状分析
- **关联项目：** opendata、edgen-tracker、mixture（metrics 生产）；Perplexica（卡片 `content` 文案 / `dynamic_ui` 布局，**不含**图表序列）

**本文只回答两件事：**

1. **卡片图表数据怎么出** — 与 [Brief §3](../20260603-financial-planner/20260607-v280-brief/design.md) 共用 proactive 主链路；**仅「命中 Tracker 投递」**（召回结果带真实 `trackerId`）时，**edgen-tracker** 在 `createTrackerRecord(trackerId≠"0")` 回调入 OTS 前通过 Dubbo 调 opendata 将 `sparkline` / `ohlcv` / `ema` / `macd_series` 写入 `props.metrics`，再经 `ChartMetricsSnapshotNormalizer` 校验/截断。前端只读 `content.props.metrics`。
2. **metrics 怎么补** — 各 `event_type` 在 opendata/mixture 扩散出站时应带哪些**标量**字段；带时间序列的 event 由 **edgen-tracker `TrackerRecordContentEnricher`** 在回调时补充（图表序列 opendata、theme 展示名 opendata、电话会总结 mixture）。

**架构原则：** 上游扩散仅出站**标量** metrics。Perplexica 投递卡片时只携带标量 `props.metrics`；edgen-tracker 在真实 Tracker 回调入 OTS 前：**先 enrich**（拉序列 / theme 名 / 电话会正文）→ **再 normalize**（时刻对齐与长度裁剪）。Brief 入池（`tracker_id="0"`）见 [Brief 设计](../20260603-financial-planner/20260607-v280-brief/design.md)，**不在本文范围**。

### 1.2 范围

- 14 个 Moves 卡片 `event_type` 的 metrics 契约（标量 + 其中 3 个的时间序列快照键，见 §4.2 / §4.3）
- opendata 出站标量 metrics 补充与裁剪（`ProductMetricsMapper`、`TaSignalMapper`、proactive EMA）
- edgen-tracker：真实 Tracker 回调（`trackerId≠"0"`）入 OTS 前校验/截断 `props.metrics` 内序列
- opendata：`earnings_flash` 标量修复与扩展；mixture：`ai_pick_published` 标量补充；`earnings_call_ready` 改至 AI 总结后扩散出站 `metrics.title` / `metrics.transcripts`（§4.2 #13）

### 1.3 业务目标


| 编号   | 目标            | 可度量指标                                                                            | 目标值     |
| ---- | ------------- | -------------------------------------------------------------------------------- | ------- |
| BG-1 | 图表快照可查        | 命中 Tracker 投递且含序列的 event（§4.3 #1/#7/#8）回调后 `props.metrics` 含约定序列键                | ≥ 99%   |
| BG-3 | 图表与事件时刻一致     | 序列最后一根 K 线 `time` / sparkline `timestamp` ≤ `event.timestamp`（或 `generatedAtMs`） | 100%    |
| BG-4 | 财报 metrics 完整 | `earnings_flash` 出站含 `eps_surprise_pct` / `revenue_surprise_pct`                 | 100%    |


### 1.4 核心功能与优先级


| 编号  | 名称                           | 描述                                                                                                              | 优先级 |
| --- | ---------------------------- | --------------------------------------------------------------------------------------------------------------- | --- |
| F-1 | event_type → metrics 契约      | 对齐现有出站字段；标明缺口                                                                                                   | P0  |
| F-2 | metrics 出站修复                 | opendata `EarningsService`、`ProductMetricsMapper`（52w / 量能透传）、`TaSignalMapper`（MACD / EMA 标量）                   | P0  |
| F-7 | `ticker_icon` 出站             | `DimensionsEnricher` 写入 `metrics.ticker_icon`（§4.2 **ticker_icon**）                                             | P0  |
| F-9 | 图表 metrics 回调补充              | 真实 Tracker 回调（`trackerId≠"0"`）入 OTS 前 `TrackerRecordContentEnricher` 调 opendata 写序列；`ChartMetricsSnapshotNormalizer` 校验/截断 | P0  |
| F-6 | proactive EMA 出站             | `ta_ema_cross` **仅**由 `ProactiveEmaCrossUtil` 产出 EMA(7,14)；proactive 链路不再将 SMA 交叉映射为 `ta_ema_cross`             | P0  |
| F-5 | mixture / opendata 侧 metrics | `ai_pick_published` 补 `entry_price`、`expected_return_pct`；`stop_loss_price` 有则写、无则省略（§4.2 #14）；`earnings_call_ready` **AI 总结完成后**扩散出站 `metrics.title` + `metrics.transcripts`（均 `en-US`，§4.2 #13） | P1  |
| F-8 | `sector_rotation` 跨 theme 配对 | 废弃单主题 `constituent_volume_*` 扇出；`SectorRotationPairingService` 出站 id；回调 `TrackerRecordContentEnricher` 按用户语言补 `*_name` | P1  |


### 1.5 技术约束


| 约束项                           | 描述                                                                                               |
| ----------------------------- | ------------------------------------------------------------------------------------------------ |
| 扩散事件 metrics 仅标量              | opendata MQ 出站不写序列；序列在 `createTrackerRecord(trackerId≠"0")` 回调时由 edgen-tracker 调 opendata 补充 |
| 图表仅命中 Tracker 投递              | `trackerRecall` 命中真实 `trackerId` 且走 `delivery` 的卡片才回填序列                                          |
| 前端只读 `props.metrics`          | 信号卡图表与标量均来自 `content.props.metrics`                                                              |
| 快照时刻                          | 图表序列以 `content.generatedAtMs` / 事件 `timestamp` 为截止，最后一根为触发时刻                                     |
| `ta_ema_cross` 跟 EMA(7,14) 语义 | proactive **仅** `ProactiveEmaCrossUtil` 产出；与 Perplexica 附图周期一致；Agent TA 报告 SMA 不走 `ta_ema_cross` |
| MACD 默认 (12,26,9)             | 与 `OhlcMetricUtil` 一致                                                                            |
| 下线 event 不设计                  | `pillar`_*、`price_ath`、`price_breakout`                                                          |


### 1.6 方案决策

采用 **回调 enrich + 落 metrics 快照**：edgen-tracker 回调时从 opendata/mixture 补充序列与展示字段；再校验/截断；前端只读 `content.props.metrics`。


| 维度   | 说明                                              |
| ---- | ----------------------------------------------- |
| 技术路线 | edgen-tracker `TrackerRecordContentEnricher` 回调 enrich；`ChartMetricsSnapshotNormalizer` 截断 |
| 优势   | **触发时刻快照**；前端一次读 `content`；历史卡一致                |
| 劣势   | 单卡体积增大；需在回调前裁剪序列长度                              |


### 1.7 缺口与风险


| 编号     | 描述                                                                                                          | 处理                                                                                               |
| ------ | ----------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------ |
| GAP-1  | 命中 Tracker 的卡片未写入 `props.metrics` 序列                                                                        | F-9：`TrackerRecordContentEnricher` 回调调 opendata；`ChartMetricsSnapshotNormalizer` 校验截断       |
| GAP-2  | Bug                                                                                                         | `EarningsService` 发布 `earnings_flash` 时 `epsSurprisePct/revenueSurprisePct` 恒为 null              |
| GAP-3  | 缺失                                                                                                          | `price_52w_extreme` 出站仅 `price_52w_high/low`，`price`/`high_52w`/`low_52w`/`change_pct_1d` 缺失或被裁剪 |
| GAP-4  | 缺失                                                                                                          | `ai_pick_published` 出站 metrics 为空                                                                |
| GAP-5  | 缺失                                                                                                          | `earnings_flash` 出站缺 actual/estimate 四元组                                                         |
| GAP-6  | 缺失                                                                                                          | `ai_pick_published` 出站缺 `entry_price` / `expected_return_pct`；`stop_loss_price` 可选、有则写           |
| GAP-7  | 语义错误                                                                                                        | 现网 `sector_rotation` 为单主题成分放量/缩量占比，非 A→B 资金轮动                                                    |
| GAP-8  | proactive `ta_ema_cross` 仍由 SMA 映射，与设计 EMA(7,14) 不符                                                         | F-6：新建 `ProactiveEmaCrossUtil`；proactive 停用 `TaSignalMapper.mapMaCross` → `ta_ema_cross`         |
| GAP-9  | 量能 event 出站缺 `volume` / `avg_volume`（`ProductMetricsMapper` 仅映射 ratio）                                      | F-2：`volume_surge` / `volume_shrink` 透传；`volume_anomaly` 管内补写后透传                                 |
| GAP-10 | `ta_macd_cross` 出站缺 `macd_signal` / `macd_histogram`；`ta_ema_cross` 缺 `ema_7` / `ema_14` / `ema_cross_type` | F-2 / F-6                                                                                        |
| GAP-11 | 现网 `earnings_call_ready` 在 **raw transcript 落库后**即扩散，此时 AI 总结未就绪；出站 `metrics` 为空 | F-5：事件改至 **ai-agent 总结落库后**触发扩散；`metrics.title` + `metrics.transcripts` 带 `en-US` 正文；回调由 `TrackerRecordContentEnricher` 按用户语言覆盖（§4.2 #13） |
| RISK-1 | 单卡 metrics 含序列后体积增大                                                                                       | 序列条数上限（ohlcv/sparkline ≤ 30 点，含当日）；**不设**整卡字节体积上限                                                    |


### 1.8 改动结论

> 落地以 `event_type` + 卡片 `content.props.metrics` 契约为准。逐 event 见 **§4.2**，实施见 **§6**。

- opendata：`price_52w_extreme` 补全标量快照 metrics（§4.2 #1）
- opendata：`volume_surge` / `volume_shrink` / `volume_anomaly` 出站透传 `volume`、`avg_volume`（§4.2 #2–#4）
- opendata：`ta_macd_cross` 补 `macd_signal`、`macd_histogram`（§4.2 #7）
- opendata：`ta_ema_cross` 仅 `ProactiveEmaCrossUtil` 产出 EMA(7,14)（§4.2 #8）
- opendata：`earnings_flash` 修 surprise 并补四元组（§4.2 #12）
- mixture：`ai_pick_published` 补 `entry_price`、`expected_return_pct`；`stop_loss_price` 可选（§4.2 #14）
- opendata：`earnings_call_ready` 由 **AI 总结完成后**扩散（`metrics.title` / `metrics.transcripts` = `en-US`）；`saveTranscriptRaw` 仅落 raw、不发事件（§4.2 #13）
- edgen-tracker：`earnings_call_ready` 回调由 `TrackerRecordContentEnricher` 按 `ownerId` 语言覆盖 `props.metrics.title` / `props.metrics.transcripts`（§4.2 #13）
- opendata：出站 `metrics.ticker_icon`（§4.2 **ticker_icon**）
- opendata：`sector_rotation` 跨 theme 配对出站（§4.2 #11）；废弃单主题 `constituent_volume_`* 逻辑
- edgen-tracker：真实 Tracker 回调前 `TrackerRecordContentEnricher` 调 opendata 补图表序列；`ChartMetricsSnapshotNormalizer` 校验/截断；`sector_rotation` / `earnings_call_ready` 等由 `TrackerRecordContentEnricher` 统一 enrich（§4.1 / §4.2）

**公共约定：**

- **标量** → opendata 扩散出站 → Perplexica 写入 `content.props.metrics`。
- **序列** → 仅 **命中 Tracker 投递**（`ProactiveDeliverItem.user.trackerId≠"0"`）时，Perplexica 写入 `props.metrics` 同名键。
- 页眉 **logo** → `metrics.ticker_icon`（opendata 出站）；ticker 代码 → `source.ticker[0]`。
- 量能双柱用 `volume_ratio_`* 与 `1.0` 归一化，**不需** `ohlcv` 序列；但柱旁绝对量文案（如「52M / 20M」）依赖标量 `volume`、`avg_volume`（§4.2 #2–#4）。
- 卡片底部持仓提示、纪要解读段落 → 见 §8，不进 metrics。

---

## 2. 现有系统分析

### 2.1 相关模块


| 系统                | 本文相关能力                                                                                            |
| ----------------- | ------------------------------------------------------------------------------------------------- |
| **opendata**      | 事件生产、标量 metrics 出站；`EarningsProactivePublisher`（`earnings_call_ready` 改至 AI 总结后触发） |
| **ai-agent**      | `EarningsCallSummaryCompletionsProcessor` 生成多语言总结落 mixture；总结成功后触发 `earnings_call_ready` 扩散 |
| **edgen-tracker** | `proactiveEventChain`、`createTrackerRecord`、`TrackerRecordContentEnricher`、`ChartMetricsSnapshotNormalizer`、`TrackerRecordContentEnricher`（回调 enrich 统一入口） |
| **Perplexica**    | `POST /api/agent/proactive/deliver` 生成 `content`（`dynamic_ui` 文案布局）；回调 `createTrackerRecord`（**不写**图表序列）           |
| **mixture**       | `EarningsService`、`OpportunityServiceImpl.getOpportunity` → 财报 / AI Pick 扩散与纪要拉取              |


**主链路（命中 Tracker 投递段，与 Brief §3 共用前置链路）：**

`上游事件` → `proactiveEventChain`（validate → match → recall → scoring → gate → frequencyControl → delivery）→ Perplexica 生成 `content`（`props.metrics` **标量**）→ 回调 `createTrackerRecord(trackerId≠"0")` → `TrackerRecordContentEnricher`（opendata 图表序列 / theme 名 / mixture 电话会）→ `ChartMetricsSnapshotNormalizer` 校验/截断 → 写入 OTS `tracker_record`。

**标量出站路径：** opendata/mixture → `ProductMetricsMapper` → `delivery` 载荷 → Perplexica → `props.metrics` 标量。

**Reference Map：**


| 能力                         | 现有状态                                                                     |
| -------------------------- | ------------------------------------------------------------------------ |
| opendata OHLCV/EMA/MACD 计算 | ✅ `OHLCVSpi` / `StockTASpi` / `OhlcMetricUtil`（供 Perplexica 或内部拉数）       |
| Perplexica `content` 图表字段  | ⚠️ 待约定 `props.metrics.sparkline` / `ohlcv` / `ema` / `macd_series` 键名与结构 |
| tracker 回调校验 metrics 序列    | ❌ `createTrackerRecord(trackerId≠"0")` 未校验/截断序列                          |
| 前端读 `props.metrics` 渲染图表   | ⚠️ 待 Perplexica 写入序列键；前端按契约解析                                            |


### 2.2 Moves 卡片 event

14 个 Moves 卡片 `event_type` 见 **§4.2**；其中 **#1 / #7 / #8** 含时间序列图表（§4.3），其余为标量驱动的 gauge / 柱图等组件。

---

## 3. 方案架构

命中 Tracker 投递时，Perplexica 将价格序列写入 `props.metrics`；真实 Tracker 回调入 OTS 前校验/截断。

```mermaid
sequenceDiagram
  autonumber

  participant UP as 上游业务事件(opendata/mixture)
  participant TR as edgen-tracker
  participant PX as Perplexica
  participant OTS as tracker_record(OTS)
  participant APP as App

  UP->>TR: TrackerEventConsumer 接收事件

  note over TR: Validate → Match → Recall → Scoring → Gate
  TR->>TR: eventValidate → strategyMatch → entityStreamAppend
  TR->>TR: trackerRecall → mergeRecallResult → preFilter
  TR->>TR: algorithmScoring → gateDecision → frequencyControl → delivery

  rect rgb(240, 248, 255)
    note right of TR: 命中 Tracker 投递（trackerId≠"0"）
    TR->>PX: POST /api/agent/proactive/deliver（user.trackerId=真实 ID）
    PX->>PX: 生成 dynamic_ui（props.metrics 标量 + 序列）
    PX->>TR: createTrackerRecord(trackerId≠"0")
    note over TR: ChartMetricsSnapshotNormalizer：校验/截断 props.metrics 序列
    TR->>OTS: 写入 tracker_record，更新 Tracker 未读
  end

  rect rgb(253, 245, 230)
    APP->>TR: listTrackerRecords(trackerId)
    TR-->>APP: content.props.metrics（标量 + 序列）
  end
```



---

## 4. 详细设计

### 4.1 前端取数（公共约定）

Moves / Tracker 信号卡渲染 **仅一次读库**：解析 `NotificationCardContainer` 的 `props.metrics`。


| 数据           | 来源             | 路径                                                                                                                                    |
| ------------ | -------------- | ------------------------------------------------------------------------------------------------------------------------------------- |
| 标量           | 所有卡片           | `content` → `elements[]` → `NotificationCardContainer.props.metrics`                                                                  |
| 图表序列         | 命中 Tracker 的卡片 | `content` → `elements[]` → `NotificationCardContainer.props.metrics`                                                                  |
| ticker / 板块名 | 同级 props       | ticker → `props.source`；`sector_rotation` 板块名 → `props.metrics.from_theme_name` / `to_theme_name`（回调后），id → `from_theme` / `to_theme` |
| 事件时刻         | content 元数据    | `props.generatedAtMs` 或 `props.timestamp`                                                                                             |


#### 图表序列入 `props.metrics`（命中 Tracker 投递）

**触发条件：** `ProactiveDeliverItem.user.trackerId≠"0"`（`trackerRecall` 等召回命中用户 Tracker）。

**edgen-tracker（回调 enrich，非 Perplexica）：**

**触发条件：** `createTrackerRecord` 且 `trackerId≠"0"`；`event_type` ∈ §4.3 时补充图表序列。

**edgen-tracker：**

**触发点：** Perplexica 回调 `createTrackerRecord` → `RemoteTrackerRecordServiceImpl` 持久化（写 OTS 或入 Brief Redis 池）**之前**。

**流程：**

1. 解析 `request.content` 中 `<dynamic_ui>` JSON，定位 `NotificationCardContainer.props`。
2. **`TrackerRecordContentEnricher`**（统一回调 enrich，按 `eventType` 分支）：
   - 公共：按 `request.ownerId` → `KSocialReference` 取用户 `language`（缺省 `en-US`）。
   - **图表类**（`price_52w_extreme` / `ta_macd_cross` / `ta_ema_cross`，仅 `trackerId≠"0"`）：`TrackerRecordContentEnricher` → Dubbo `IRemoteStockService.listStock`（`withSparkline` / `withOhlcv` / `withMacd` / `withEma`）→ 写入 `props.metrics` 序列键；按 `generatedAtMs` 过滤。
   - `sector_rotation`：Dubbo `IRemoteThemeService` 将 `from_theme` / `to_theme`（id）解析为展示名 → `from_theme_name` / `to_theme_name`，同步 `props.dimensions.theme`（**不覆盖** id）。
   - `earnings_call_ready`：按 `props.business.id` 调 mixture `getOpportunity(language)`（ADMIN 权限）→ 覆盖 `props.metrics.title` 与 `props.metrics.transcripts`。
   - 后续 event 仅在本类增分支，不新增平行 enrich 组件。
3. **`ChartMetricsSnapshotNormalizer`**（仅 `trackerId≠"0"` 且带图 event）：校验约定序列键；截断至 ≤30 点。
4. 写回 `content` 后持久化 `tracker_record` / 入 Brief 池，并更新未读（真实 Tracker）。

`**props.metrics` 序列键（edgen-tracker 写入路径 = 前端读取路径）：**


| 键             | 写入路径                        | 元素结构                                                                          | 适用 event |
| ------------- | --------------------------- | ----------------------------------------------------------------------------- | -------- |
| `sparkline`   | `props.metrics.sparkline`   | `[{timestamp, price}]`（`PricePoint`）                                          | #1       |
| `ohlcv`       | `props.metrics.ohlcv`       | `[{time, open, high, low, close, volume [, volumeUsd]}]`（`OHLC`）              | #7、#8    |
| `ema`         | `props.metrics.ema`         | `[{timePeriod, values}]`，`values` 为 number 数组，与 `ohlcv` 同序；周期 `[7,14]`（`EMA`） | #8       |
| `macd_series` | `props.metrics.macd_series` | `{macd:[], signal:[], histogram:[]}`，与 ohlcv 等长                               | #7       |


> **不使用 `props.chart`。** 标量与序列均在 `props.metrics`。

**装饰图（非时间序列）：**


| metrics 键   | 写入方                                    | 说明                                                        |
| ----------- | -------------------------------------- | --------------------------------------------------------- |
| `media_url` | edgen-tracker `MediaUrlResolver`（入池链路） | `sector_rotation` 等板块卡页眉装饰图；与 `ticker_icon` 勿混用（§4.2 #11） |


**序列长度上限（回调前截断）：**


| 键                     | 上限           | 说明                                            |
| --------------------- | ------------ | --------------------------------------------- |
| `sparkline`           | 30 点         | `period=30d`，含当日共 30 个交易日点（T−29 … T）          |
| `ohlcv`               | 30 根         | 日线 `period=30d`，含当日共 30 根                     |
| `ema` / `macd_series` | 与 `ohlcv` 等长 | opendata `StockTASpi` 计算；edgen-tracker 按 ohlcv 长度 tail 对齐 |


**与 opendata 扩散的边界：** MQ 出站 **仅标量**；序列仅存在于命中 Tracker 的 `tracker_record.content`。

---

### 4.2 Moves 卡片 event（14 个）

约定：

- **出站示例** → 仅 opendata / mixture 扩散**标量** `metrics`（不含时间序列键）。
- **图表序列补充** → 仅列 Tracker 投递（`trackerId≠"0"`）时写入 `props.metrics` 的序列键（#1/#7/#8）；标量见「出站示例」。
- 字段注释 `**[现有]`** = 代码已产出；`**[本期补充]**` = 本文待实现。
- **标量** → 扩散出站 → Perplexica 写入 `props.metrics`。
- **序列** → `createTrackerRecord(trackerId≠"0")` 回调时，edgen-tracker 将 §4.3 约定序列键写入 `props.metrics`。
- **时间序列图表**仅 **#1 / #7 / #8**（§4.3）。
- 页眉 **ticker 代码** → `source.ticker[0]`；页眉 **logo** → 见 **ticker_icon** 公共约定。

#### ticker_icon（14 个 event 公共）

Moves 卡片页眉需展示标的圆形 icon（如 NVDA logo）。图标在 opendata 出站写入标量 `ticker_icon`，随 Perplexica 进入 `content.props.metrics`，**不**依赖图表序列。

**适用范围：**


| 分组          | event（§4.2 #）         | 页眉 icon 字段            | 说明                                                                                 |
| ----------- | --------------------- | --------------------- | ---------------------------------------------------------------------------------- |
| 单 ticker 标的 | #1–#10、#12–#14        | `metrics.ticker_icon` | `source.ticker` 非空                                                                 |
| 板块主题        | #11 `sector_rotation` | **不用** `ticker_icon`  | 页眉展示板块名；装饰图走 tracker 写入的 `metrics.media_url`（`MediaUrlResolver`，`imageMode=theme`） |


**生产（opendata，本期补充）：**

在 `DimensionsEnricher.ensureEnriched`（或等价统一 enrich 步骤）中，按 `source.ticker[0]` + `resolvePipelineAssetType()` 反查资产档案 logo，写入管内 `metrics`，随 `toProactiveEvent()` 出站：


| `asset_type` | 数据源                                                  | 写入键           |
| ------------ | ---------------------------------------------------- | ------------- |
| `STOCK`（默认）  | `StockReadService.searchBySymbols` → `StockDTO.logo` | `ticker_icon` |
| `TOKEN`      | `TokenReadServiceV2.searchTokens` → `TokenDTO.logo`  | `ticker_icon` |


规则：

- **主标的：** `source.ticker[0]`（trim、非空）；多 ticker 时仅取第一个。
- **快照：** 写入触发时刻档案中的 logo URL；logo 变更不回写历史卡片。
- **透传：** `ProductMetricsMapper` 白名单映射须**保留** `ticker_icon`（或在 enrich 后、`toProductMetrics` 之后合并，避免被裁剪）。
- **缺省：** 查不到 logo 时不写该键；前端按无图占位处理。

**出站示例（叠加在各 event metrics 上）：**

```json
{
  "ticker_icon": "https://cdn.example.com/stock/nvda.png"
}
```

> `metrics.media_url` 为 tracker 装饰图（theme/guru 模板），与 `ticker_icon` 勿混用。

---

#### 1. `price_52w_extreme`

**生产：** `PriceVolumeRuleEngine.evaluate52wExtreme` → `ProductMetricsMapper.mapPrice52wExtreme`

**出站示例（52w 新高，仅标量；`price` / `change_pct_1d` / `high_52w` / `low_52w` 为 [本期补充]）：**

```json
{
  "price": 198.42,              // 现价 [本期补充]
  "change_pct_1d": 2.73,        // 日涨跌% [本期补充]
  "price_52w_high": 198.42,     // 52w 新高标记 [现有]
  "high_52w": 198.42,           // 52w 最高价 [本期补充]
  "low_52w": 142.50             // 52w 最低价 [本期补充]
}
```

52w 新低时：`price_52w_low` 替代 `price_52w_high`（其余键同上）。

**图表序列补充：**

```json
{
  "sparkline": [{"timestamp": 1715500800000, "price": 190.1}, "..."]
}
```

> 标量键见上表「出站示例」；卡片 `props.metrics` = 出站标量 + 上表序列。

**取数逻辑：**

- 页眉现价、涨跌、52w 高低 → `props.metrics` 中 `price`、`change_pct_1d`、`high_52w`、`low_52w`；新高/新低标记 → `price_52w_high` / `price_52w_low`
- 迷你折线 → `props.metrics.sparkline`（§4.1）

---

#### 2. `volume_surge`

**生产：** `PriceVolumeRuleEngine.evaluateVolumeSurge` → `ProductMetricsMapper`

**出站示例：**

```json
{
  "volume_ratio_vs_avg": 2.5,   // 当日量 / 20 日均量 [现有]
  "volume": 52000000,           // 当日成交量 [本期补充]
  "avg_volume": 20800000        // 20 日均量 [本期补充]
}
```

**取数逻辑：**

- 量比标签、双柱 → `volume_ratio_vs_avg`（当前柱=ratio，基准柱=1.0）
- 绝对量文案（可选）→ `volume`、`avg_volume`
- 无图表序列

---

#### 3. `volume_anomaly`

**生产：** `PriceVolumeRuleEngine.evaluateVolumeAnomaly` → `ProductMetricsMapper`

**出站示例：**

```json
{
  "volume_ratio_vs_20d": 3.2,   // 量比 [现有]
  "volume_zscore": 2.2,         // |ratio-1| [现有]
  "volume": 48000000,           // 当日成交量 [本期补充]
  "avg_volume": 15000000        // 20 日均量 [本期补充]
}
```

**取数逻辑：**

- ① 量比、异常强度 → 上表键
- 绝对量文案（可选）→ `volume`、`avg_volume`
- 无图表序列

---

#### 4. `volume_shrink`

**生产：** `PriceVolumeRuleEngine.evaluateVolumeShrink` → `ProductMetricsMapper`

**出站示例：**

```json
{
  "volume_ratio_vs_20d": 0.45,  // 相对 20 日均量，<1 为缩量 [现有]
  "volume": 9000000,            // 当日成交量 [本期补充]
  "avg_volume": 20000000        // 20 日均量 [本期补充]
}
```

**取数逻辑：**

- ① 缩量比例 → `volume_ratio_vs_20d`
- 绝对量文案（可选）→ `volume`、`avg_volume`
- 无图表序列

---

#### 5. `ta_rsi_extreme`

**生产：** `TaSignalMapper.mapRsi`

**出站示例（超买）：**

```json
{
  "rsi": 72.5,              // RSI 值 [现有]
  "rsi_overbought": true    // 超买；超卖时为 rsi_oversold: true [现有]
}
```

**取数逻辑：**

- ① gauge 指针、色带 → `rsi` + `rsi_overbought` / `rsi_oversold`
- 无图表序列

---

#### 6. `ta_kdj_extreme`

**生产：** `TaSignalMapper.mapStochastic`

**出站示例（超买）：**

```json
{
  "kdj_value": 85.2,        // KDJ / Stochastic 值 [现有]
  "kdj_overbought": true    // 超买；超卖时为 kdj_oversold: true [现有]
}
```

**取数逻辑：**

- ① gauge → `kdj_value` + 方向布尔
- 无图表序列

---

#### 7. `ta_macd_cross`

**生产：** `TaSignalMapper.mapMacd`

**出站示例（金叉，仅标量；`macd_signal` / `macd_histogram` 为 [本期补充]）：**

```json
{
  "macd": "0.42",                    // DIF [现有]
  "macd_signal": "0.38",             // DEA [本期补充]
  "macd_histogram": "0.04",          // 柱 [本期补充]
  "macd_cross_type": "golden_cross", // [现有]
  "macd_golden_cross": true          // [现有]
}
```

**图表序列补充：**

```json
{
  "ohlcv": [{"time": 1715500800000, "open": 195, "high": 198, "low": 194, "close": 197, "volume": 52000000}, "..."],
  "macd_series": {"macd": [], "signal": [], "histogram": []}
}
```

> 标量键见上表「出站示例」；卡片 `props.metrics` = 出站标量 + 上表序列。

**取数逻辑：**

- 页眉 DIF/DEA/柱、交叉语义 → `props.metrics` 中 `macd`、`macd_signal`、`macd_histogram`、`macd_cross_type`
- 蜡烛底图 → `props.metrics.ohlcv`（**每根含 `volume`**）；MACD 副图 → `props.metrics.macd_series`（§4.1）

---

#### 8. `ta_ema_cross`

**生产：** **仅** proactive `ProactiveEmaCrossUtil`（EMA 7/14 交叉检测 + 标量写出）。`TaSignalExpansionHandler` / `TaSignalMapper.mapMaCross` 产生的 SMA 交叉**不再**映射为 `ta_ema_cross`。

**出站示例（仅标量；全部由 `ProactiveEmaCrossUtil` [本期补充]）：**

```json
{
  "ema_7": 196.2,
  "ema_14": 194.8,
  "ema_cross_type": "golden_cross"
}
```

`ema_cross_type` 取值：`golden_cross` | `death_cross`。

**图表序列补充：**

```json
{
  "ohlcv": [{"time": 1715500800000, "open": 195, "high": 198, "low": 194, "close": 197, "volume": 52000000}, "..."],
  "ema": [{"timePeriod": 7, "values": [196.2, 195.8, "..."]}, {"timePeriod": 14, "values": [194.8, 194.5, "..."]}]
}
```

> 标量键见上表「出站示例」；卡片 `props.metrics` = 出站标量 + 上表序列。

**取数逻辑：**

- 页眉 EMA7/EMA14、交叉方向 → `props.metrics` 中 `ema_7`、`ema_14`、`ema_cross_type`
- 蜡烛 + 叠线 → `props.metrics.ohlcv`（**每根含 `volume`**）+ `props.metrics.ema`（§4.1）

---

#### 9. `ta_outlook_bullish`

**生产：** `TaSignalMapper.mapOverallOutlook`（`STRONG_BUY`）

**出站示例：**

```json
{
  "ta_score": 0.82,                  // 综合 TA 分 [现有]
  "bullish_signal_count": 7,         // 看多信号数 [现有]
  "bearish_signal_count": 3,         // 看空信号数 [现有]
  "outlook_timeframe": "short_term"  // 研判窗口 [现有]
}
```

**取数逻辑：**

- ① 多空条、分数 → 上表四键
- 无图表序列

---

#### 10. `ta_outlook_bearish`

**生产：** `TaSignalMapper.mapOverallOutlook`（`STRONG_SELL`）

**出站示例：**

```json
{
  "ta_score": 0.25,                  // [现有]
  "bullish_signal_count": 2,         // [现有]
  "bearish_signal_count": 8,         // [现有]
  "outlook_timeframe": "short_term"  // [现有]
}
```

**取数逻辑：** 同 #9。

---

#### 11. `sector_rotation`

**产品定义：** 资金从 **A theme 流向 B theme**（对齐 [event-decomposition §3.6 / SECTOR_ROTATION](../20260506-proactive-tracker/event-decomposition.md)）。

**生产（本期重构）：** `SectorRotationPairingService`（新建）— 在主题市场数据预热完成后，按**同一 market + assetType** 扫描全量 theme 排行并配对，发布 `sector_rotation`（`directPush=true`）。

**废弃（不得再作为 `sector_rotation` 出站）：**


| 旧逻辑                                                                                                    | 位置                                                                               | 处理                                                                |
| ------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------- | ----------------------------------------------------------------- |
| 单主题 `theme_market_data_updated` → `sector_rotation` 扇出                                                 | `ThemeMarketDataHandler.rotationMetricsMet` / `rotationMetrics`                  | **删除**扇出分支                                                        |
| 单主题成分放量/缩量占比判定                                                                                         | `ThemeConstituentVolumeAggregator` + `ThemeMetrics.meetsSectorRotationThreshold` | **停用**轮动触发；aggregator 可保留作内部分析，**不得**写入 `sector_rotation` metrics |
| 出站 `constituent_volume_inflow_ratio` / `constituent_volume_outflow_ratio` / `constituent_volume_delta` | 旧 `sector_rotation`                                                              | **禁止**出站；不得映射为 UI 双格 −35% / +40%                                  |


`theme_change`（单主题 24h 涨跌幅 超阈）逻辑**不变**，与 `sector_rotation` 独立。

**配对规则（v1，可配置）：**

1. **触发时机：** `ThemeMarketPreheatJob` 完成一轮 STOCK（US/HK）/ TOKEN 刷新后，调用 `SectorRotationPairingService.scanAndPublish(market, assetType)`。
2. **候选池：** 读取 Redis `THEME_PRICE_CHANGE_RANK`（或批量 `theme_meta.priceChangePercent`）。
3. **配对：** `from_theme` = 24h 涨跌幅**最低** theme；`to_theme` = 24h 涨跌幅**最高** theme（同 market、同 assetType）。
4. **阈值：** `to_pct - from_pct ≥ sectorRotationSpreadThresholdPct`（默认建议 5%，配置项 `opendata.proactive-rules.sector-rotation-spread-threshold-pct`）。
5. **去重：** 同一 `(from_theme, to_theme, market, assetType)` 在 `sectorRotationCooldownHours`（默认 24h）内不重复发布。
6. **指标口径（v1）：** `outflow_volume_pct_1d` = `from_theme` 的 24h 涨跌幅 × 100；`inflow_volume_pct_1d` = `to_theme` 的 24h 涨跌幅 × 100。键名保留 `volume_pct` 后缀以兼容 UI 契约；v2 可切换为 theme 级 `totalVolume` 日环比。

**出站示例（资金从 Technology 轮动至 Utilities）：**

```json
{
  "from_theme": "theme_tech_001",
  "to_theme": "theme_util_002",
  "outflow_volume_pct_1d": -3.5,
  "inflow_volume_pct_1d": 4.0
}
```

**source：**

```json
{
  "theme": ["theme_tech_001", "theme_util_002"]
}
```

`from_theme` 与 `to_theme` 须与 `source.theme` 一致，**始终为 `theme_id`**（扩散出站与回调均不替换为 name）。opendata `DimensionsEnricher` 写入的 `dimensions.theme`（nameEn）仅作扩散侧兜底；**用户可见展示名以回调后 `props.metrics` / `props.dimensions` 为准**（§4.2 #11 本地化）。

**字段说明（扩散出站）：**


| 键                       | 类型     | 说明                               |
| ----------------------- | ------ | -------------------------------- |
| `from_theme`            | string | 资金**流出**侧 `theme_id`（弱势）         |
| `to_theme`              | string | 资金**流入**侧 `theme_id`（强势）         |
| `outflow_volume_pct_1d` | number | `from_theme` 24h 变化率（%）；UI 左侧红色格 |
| `inflow_volume_pct_1d`  | number | `to_theme` 24h 变化率（%）；UI 右侧绿色格   |


**卡片 `props.metrics` 补充（Tracker 回调，`TrackerRecordContentEnricher` [本期补充]）：**

```json
{
  "from_theme_name": "科技",
  "to_theme_name": "公用事业"
}
```

> 回调后 `props.metrics` = 扩散出站标量（含 `from_theme` / `to_theme` id）+ 上表展示名；**禁止**用 name 覆盖 `from_theme` / `to_theme`。

**本地化规则（`TrackerRecordContentEnricher` → `sector_rotation` 分支）：**

1. **语言：** `request.ownerId` → `KSocialReference` 取用户 `language`（与 Tracker 草稿模板同源）；缺省 `en-US`。
2. **解析：** opendata `ThemeQueryService` + `ThemeDO.nameI18n`；优先匹配 `language`，回退 `nameEn`，再回退保留 id。
3. **写入：** `props.metrics.from_theme_name`、`props.metrics.to_theme_name`；`props.dimensions.theme` = `[from_theme_name, to_theme_name]`（与 id 顺序一致）。

页眉装饰图走 `metrics.media_url`（**不用** `ticker_icon`）。标题 ticker（若有）来自 `source.ticker`，与板块 id 独立。

**取数逻辑：**

- 轮动双格数值 → `props.metrics` 中 `outflow_volume_pct_1d`、`inflow_volume_pct_1d`
- 板块 id（埋点 / 对账）→ `from_theme`、`to_theme`
- 板块展示名（UI 双格标题）→ `from_theme_name`、`to_theme_name`；缺省时回退 `dimensions.theme`
- 装饰图 → `metrics.media_url`
- 无图表序列

---

#### 12. `earnings_flash`

**生产：** `EarningsService` → `EarningsProactivePublisher.publishEarningsFlash`

**出站示例：**

```json
{
  "eps_surprise_pct": 2.7,          // EPS surprise% [本期补充]
  "revenue_surprise_pct": 1.1,      // 营收 surprise% [本期补充]
  "eps_actual": 1.52,               // EPS 实际 [本期补充]
  "eps_estimate": 1.48,             // EPS 预期 [本期补充]
  "revenue_actual": 94900000000,    // 营收实际 [本期补充]
  "revenue_estimate": 94500000000   // 营收预期 [本期补充]
}
```

**取数逻辑：**

- ① beat 表、surprise 柱 → `metrics`
- 无图表序列

---

#### 13. `earnings_call_ready`

**现网问题：** `EarningsService.saveTranscriptRawAndSendEvent` 在 FMP 原文落库后立即 `publishEarningsCallReady`，此时 ai-agent 总结尚未生成，扩散 `metrics` 为空，Perplexica 无纪要正文可用。

**本期调整：**

1. **raw 落库（opendata）：** `EarningsReleaseScheduleJob` → `batchFetchEarningsCallTranscripts` → 仅写 `earnings_call_raw_transcripts` + `sendAiAgentSummaryTask`；**不再**在此步发 `earnings_call_ready`。
2. **总结落库（ai-agent）：** `EarningsCallSummaryCompletionsProcessor` 将多语言 `earnings_call_transcripts` / `earnings_call_title` 写入 mixture。
3. **事件扩散（opendata）：** 总结成功后触发 `EarningsProactivePublisher.publishEarningsCallReady`；从 AI 多语言 JSON 中取 `language=en-US` 的 `content` 写入扩散 `metrics`：
   - `title` ← `earnings_call_title` 数组中 `en-US` 项（5–12 词短标题，如 `"Q2 2026 Earnings Highlights"`）
   - `transcripts` ← `earnings_call_transcripts` 数组中 `en-US` 项（Markdown bullet 总结正文）
4. **回调本地化（edgen-tracker）：** `TrackerRecordContentEnricher` → `earnings_call_ready` 分支：按 `props.business.id` 调 mixture `getOpportunity(language=用户语言, enrichOption.withTranscripts=true)`，用 `earningsCall.title` / `earningsCall.transcripts` **覆盖** `props.metrics.title` / `props.metrics.transcripts`（不改动 `business.id`；扩散默认 `en-US`）。

**出站示例（扩散载荷 `metrics`，[本期补充]）：**

```json
{
  "title": "Q2 2026 Earnings Highlights",
  "transcripts": "- EPS beat estimates by 8%.\n- iPhone revenue drove growth.\n- Raised full-year guidance."
}
```

> `title` / `transcripts` 均为 **单语言字符串**（固定 `en-US`），非多语言 JSON 数组。`business.type=OPPORTUNITY`，`business.id=opportunityId`。

**取数逻辑：**

- 页眉 ticker → `source.ticker[0]`
- 电话会标题 → `props.metrics.title`
- 纪要解读正文 → `props.metrics.transcripts`（扩散默认英文；回调可按用户语言覆盖）
- 无图表序列

**实施触点：**

| 步骤 | 系统 | 类 / 方法 |
| --- | --- | --- |
| 拉原文 + 触发 AI | opendata | `EarningsService.saveTranscriptRaw`（自 `saveTranscriptRawAndSendEvent` 拆分，去掉 publish） |
| 总结落库 | ai-agent | `EarningsCallSummaryCompletionsProcessor` |
| 总结后扩散 | opendata | `EarningsProactivePublisher.publishEarningsCallReady(..., titleEn, transcriptsEn)` |
| 回调本地化 | edgen-tracker | `TrackerRecordContentEnricher` → `earnings_call_ready` 分支 |

---

#### 14. `ai_pick_published`

**生产：** `OpportunityServiceImpl.publishAiPickPublishedProactiveEvent`（mixture）

**出站示例：**

```json
{
  "entry_price": 185.00,              // 入场价 [本期补充]
  "stop_loss_price": 178.50,          // 止损价 [本期补充，可选；无则省略该键]
  "expected_return_pct": 12.5         // 预期收益率% [本期补充]
}
```

`stop_loss_price`：Admin 预配或报告链路写入 `OpportunityDO.stopLossPrice` 时有值；自动发布未配置时**不写该键**，前端按无止损展示。

`current_return_pct` 可选由 Perplexica 写入标量快照；若未写，前端可用 `entry_price` 展示静态 Potential。

**取数逻辑：**

- Entry / Potential → `props.metrics` 中 `entry_price`、`expected_return_pct`
- Stop → `props.metrics.stop_loss_price`（**可选**）
- 无图表序列

---

### 4.3 按 event_type 图表快照键


| §4.2 # | event_type          | `props.metrics` 序列键   |
| ------ | ------------------- | --------------------- |
| 1      | `price_52w_extreme` | `sparkline`           |
| 7      | `ta_macd_cross`     | `ohlcv`、`macd_series` |
| 8      | `ta_ema_cross`      | `ohlcv`、`ema`         |
| 其余     | —                   | 无序列                   |


**OHLCV 元素契约（蜡烛图）：** 对齐 opendata `OHLC`（`StockDTO.ohlcv` / `TokenDTO.ohlc`）。每根 `{ time, open, high, low, close, volume [, volumeUsd] }`：`time` 为毫秒时间戳；`open` / `high` / `low` / `close` / `volume` / `volumeUsd` 为 number。`**volume` 必填**（蜡烛下方量能柱）；`volumeUsd` 可选（Stock 常有，Token 视数据源）。最后一根 `time` ≤ `generatedAtMs`。

#### 4.3.1 带图 event `props.metrics` 缺口

> 以下按 **命中 Tracker 投递**（`trackerId≠"0"`）回调后的 `content.props.metrics` 核对。


| §4.2 # | event               | 序列键                   | 序列缺口                                         | 标量缺口（重点：量能）                                                                            |
| ------ | ------------------- | --------------------- | -------------------------------------------- | -------------------------------------------------------------------------------------- |
| 1      | `price_52w_extreme` | `sparkline`           | edgen-tracker 写 `props.metrics.sparkline`；≤30 点 | `price`、`change_pct_1d`、`high_52w`、`low_52w` 被 mapper 裁掉 **[缺口]**                      |
| 7      | `ta_macd_cross`     | `ohlcv`、`macd_series` | OHLCV 须含 `**volume`**                        | `macd_signal`、`macd_histogram` **[缺口]**                                                |
| 8      | `ta_ema_cross`      | `ohlcv`、`ema`         | 同 #7                                         | `ema_7`、`ema_14`、`ema_cross_type` **[缺口]**                                             |
| 2      | `volume_surge`      | —                     | 无双柱序列                                        | `volume_ratio_vs_avg` **[现有]**；管内已有 `volume`/`avg_volume` 但被 mapper 裁掉 **[缺口]**        |
| 3      | `volume_anomaly`    | —                     | —                                            | `volume_ratio_vs_20d`、`volume_zscore` **[现有]**；`volume`/`avg_volume` 管内未写、出站无 **[缺口]** |
| 4      | `volume_shrink`     | —                     | —                                            | 同 #2，`volume`/`avg_volume` 被裁掉 **[缺口]**                                                |


**说明：**

1. **量能 event（#2–#4）** 图表组件为归一化双柱（`volume_ratio_`* vs `1.0`），不读 `ohlcv`；若 UI 展示「当日量 / 均量」绝对值，必须在出站 metrics 保留 `volume`、`avg_volume`（对齐 `event-divergence.md` §3.4）。
2. **蜡烛 event（#7–#8）** 量能柱来自 `props.metrics.ohlcv[i].volume`；edgen-tracker 调 opendata 须带 `volume`，normalizer 不得剥离。
3. **迷你线（#1）** `props.metrics.sparkline` 仅 `{timestamp, price}`，与量能无关。
4. opendata `OHLCVSpi` 当前 `expectedCount = periodDays + 1` 可能返回 31 根；edgen-tracker **截最后 30 根** 写入 `props.metrics.ohlcv`。

**Sparkline 元素契约：** 对齐 opendata `PricePoint`（`StockDTO.sparkline`）。每点 `{ timestamp, price }`：`timestamp` 为毫秒时间戳（**非** `time`）；`price` 为 number。最后一点 `timestamp` ≤ `generatedAtMs`。时间轴与 `ohlcv` 对齐时，按同序索引取 `ohlcv[i].time`。

---

### 4.4 其余已实现 event → metrics 索引

> **范围：** §4.2 已逐条展开的 14 个带图 event **不在此重复**；本节按 **opendata / mixture 当前代码**汇总其余**已发布出站** `event_type` 的 `metrics` 键。出站前 opendata 侧经 `DiffusionEventDTO.toProactiveEvent()` → `ProductMetricsMapper.toProductMetrics()`（未命中映射的 event **原样透传**管内键）；mixture 侧多为 ingress 直写，不经 `ProductMetricsMapper`。

**图例：** `[映射]` = 经 `ProductMetricsMapper` 改写键名；`[透传]` = 发布方写入键与出站一致；`—` = 当前代码不写该键。

#### 4.4.1 价量 / 主题


| event_type                | event_category       | 生产入口                                                                             | 出站 `metrics` 键（当前代码）                                                                                                     | 说明                                                          |
| ------------------------- | -------------------- | -------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------ | ----------------------------------------------------------- |
| `price_change`            | `price_action`       | `PriceVolumeRuleEngine` → `ProductMetricsMapper`                                 | `change_pct_1h` | `change_pct_4h` | `change_pct_1d` | `change_pct_1w` | `change_pct_1m`（择一，由管内 `price_change_window` 决定） | `[映射]` 仅保留窗口对应涨跌幅；管内 `change_pct`、`price_change_window` 不出站 |
| `price_gap`               | `price_action`       | `PriceVolumeRuleEngine.evaluateGapOpen` → `ProductMetricsMapper`                 | 跳空向上：`gap_up_pct`；跳空向下：`gap_down_pct`                                                                                    | `[映射]` 由管内 `gap_pct` 符号拆分；管内 `open`、`previous_close` 不出站    |
| `price_volume_resonance`  | `price_volume_combo` | `PriceVolumeRuleEngine` → `ProductMetricsMapper`                                 | `change_pct_`*（同上，择一）+ `volume_ratio_vs_avg`                                                                             | `[映射]` 管内 `volume_ratio` → `volume_ratio_vs_avg`            |
| `price_volume_divergence` | `price_volume_combo` | `PriceVolumeRuleEngine` → `ProductMetricsMapper`                                 | **高位缩量：** `price_new_high: true` + `volume_ratio_vs_avg`；**下跌放量：** `change_pct_`* + `volume_ratio_vs_avg`                | `[映射]` 由管内 `divergence_pattern` 分支                          |
| `theme_change`            | `theme`              | `ThemeMarketDataHandler`（`theme_market_data_updated` 扇出）→ `ProductMetricsMapper` | `theme_change_pct_1d`                                                                                                    | `[映射]` 管内 `theme_change_pct` → `theme_change_pct_1d`        |


#### 4.4.2 技术面（§4.2 未覆盖）


| event_type          | 生产入口                          | 出站 `metrics` 键（当前代码）                                                                                | 说明                                            |
| ------------------- | ----------------------------- | --------------------------------------------------------------------------------------------------- | --------------------------------------------- |
| `ta_bb_breakout`    | `TaSignalMapper.mapBollinger` | 上轨突破：`bb_breakout_upper_pct`；下轨突破：`bb_breakout_lower_pct`；收窄：`bb_squeeze: true`                     | `[透传]` `bb_breakout_*_pct` 值为信号原文 `value` 字符串 |
| `ta_adx_signal`     | `TaSignalMapper.mapAdx`       | 趋势确立：`adx_trend_established`（ADX 数值，保留 2 位小数）；趋势衰竭：`adx_trend_established` + `adx_trend_weak: true` | `[透传]`                                        |
| `ta_atr_surge`      | `TaSignalMapper.mapAtr`       | `atr_surge_pct`                                                                                     | `[透传]`                                        |
| `ta_vwap_cross`     | `TaSignalMapper.mapVwap`      | 上穿：`price_above_vwap_pct`；下穿：`price_below_vwap_pct`（同键写入 `value`）                                   | `[透传]`                                        |
| `ta_obv_divergence` | `TaSignalMapper.mapObv`       | 顶背离：`obv_bearish_divergence: true`；底背离：`obv_bullish_divergence: true`                               | `[透传]`                                        |


#### 4.4.3 财报 / 研究 / 分红 / PFP


| event_type            | event_category | 生产入口                                                | 出站 `metrics` 键（当前代码）                                                                                                                                                                                     | 说明                                                       |
| --------------------- | -------------- | --------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------- |
| `earnings_call_ready` | `earnings`     | 现网：`saveTranscriptRawAndSendEvent`（raw 后即发）；本期：`EarningsCallSummaryCompletionsProcessor` 完成后 → `EarningsProactivePublisher` | 现网：`{}`；本期：`title`、`transcripts`（均 `en-US` string） **[本期补充]**                                                                                              | `business.id` = `opportunityId`；raw 与总结分步，事件在总结后 |
| `earnings_preview`    | `earnings`     | `EarningsProactivePublisher.publishEarningsPreview` | `days_until_earnings`                                                                                                                                                                                    | `[透传]`                                                   |
| `dividend_event`    | `price_action` | `DividendSplitSyncJob`                              | 公共：`ex_date`、`event_kind`（`dividend` | `split`）；分红：`dividend_per_share`；拆股：`split_ratio`（如 `4:1`）                                                                                                        | `[透传]` 按 FMP 日历新记录直推                                     |
| `research_new`      | `research`     | `ResearchReportThirdSourceHandler`                  | `pdf_name`                                                                                                                                                                                               | `[透传]` `business.id` 同为 `pdf_name`                       |
| `pfp_facts_changed` | `financial`    | `PfpFactsProactivePublisher`                        | `fact_type`、`aspect`、`variant`、`filing_status`、`from_year`、`to_year`、`old_value`、`new_value`、`change_pct`、`value_type`、`code_section`、`indexing_clause`、`impact_tier`、`impact_scenario`、`payload_source` | `[透传]` 维度类字段另写 `dimensions`；`subject` 在 `source.subject` |


#### 4.4.4 13F 持仓

四类 event 共用同一 metrics 形状（`CikPositionProactivePublisher`）：


| event_type         | event_category  | 出站 `metrics` 键                                                                    |
| ------------------ | --------------- | --------------------------------------------------------------------------------- |
| `13f_new_position` | `institutional` | `cik`、`guru`、`position_change_amount`、`position_value`、`filing_period`（均为可选，有值才写） |
| `13f_increase`     | `institutional` | 同上                                                                                |
| `13f_decrease`     | `institutional` | 同上                                                                                |
| `13f_exit`         | `institutional` | 同上                                                                                |


#### 4.4.5 News（ai-agent 分类回写）

**生产：** `AiTaskResultListener.processNewsProactiveClassifyResult` → `NewsProactiveMetricsMapper.fromClassifyResult`；`media_url` 缺省时由 `putMediaUrlIfAbsent` 从新闻 `ContentDTO.medias[0]` 补全。出站前校验 `confidence` 阈值（`mixtureProperties.proactiveNewsConfidenceMin`）与白名单 `proactiveNewsEventTypesAllowed`。

**键池（分类结果中出现则写入，非每 event 必全）：**


| 键                            | 类型      | 说明                           |
| ---------------------------- | ------- | ---------------------------- |
| `confidence`                 | number  | 分类置信度（出站门槛字段，必校验）            |
| `news_sentiment_score`       | number  | 新闻情绪分；兼容扁平 `sentiment_score` |
| `relevance_score`            | number  | 相关性                          |
| `media_url`                  | string  | 卡片配图 URL                     |
| `topic_heat_surge_pct_24h`   | number  | 话题热度 24h surge               |
| `news_count_24h`             | number  | 24h 相关新闻条数                   |
| `cpi_actual`                 | string  | 宏观：CPI 公布值                   |
| `cpi_vs_estimate_pct`        | string  | 宏观：CPI vs 预期                 |
| `impact_score`               | number  | 影响强度                         |
| `affected_ticker_count`      | number  | 受影响标的数                       |
| `sentiment_shift_neg_to_pos` | boolean | 情绪由负转正                       |
| `sentiment_score_delta`      | number  | 情绪变化量                        |
| `regulatory_impact_score`    | number  | 监管影响分                        |
| `fine_estimate_usd`          | number  | 预估罚款（USD）                    |


**按 event_type 的典型键子集（与 event-decomposition §3.7 对齐，实际以 classify 回写为准）：**


| event_type           | 典型 metrics 键                                                                  |
| -------------------- | ----------------------------------------------------------------------------- |
| `news_ticker`        | `confidence`、`news_sentiment_score`、`relevance_score`、`media_url`             |
| `news_theme`         | 同上                                                                            |
| `news_ticker_theme`  | 同上                                                                            |
| `macro_event`        | `confidence`、`cpi_actual`、`cpi_vs_estimate_pct`、`impact_score`、`media_url`    |
| `geopolitical_event` | `confidence`、`impact_score`、`affected_ticker_count`、`media_url`               |
| `sentiment_shift`    | `confidence`、`sentiment_shift_neg_to_pos`、`sentiment_score_delta`、`media_url` |
| `regulatory_event`   | `confidence`、`regulatory_impact_score`、`fine_estimate_usd`、`media_url`        |
| `topic_emergence`    | `confidence`、`topic_heat_surge_pct_24h`、`news_count_24h`、`media_url`          |


#### 4.4.6 账户变动


| event_type       | event_category | 生产入口                                                           | 出站 `metrics` 键（当前代码）                                                                                                   | 说明                                                                                       |
| ---------------- | -------------- | -------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------- |
| `account_change` | `financial`    | `FinancialAccountChangeEventAssembler.buildAccountChangeEvent` | `owner_id`、`current_balance`、`previous_balance`、`balance_change`、`balance_change_pct`、`balance_source`、`currency_code` | `[透传]` `balance_change_pct` 仅当 `previous_balance ≠ 0` 时计算；账户元数据在 `source` / `dimensions` |


#### 4.4.7 枚举已定义、尚无出站 metrics 实现


| event_type       | 系统       | 说明                                       |
| ---------------- | -------- | ---------------------------------------- |
| `price_breakout` | opendata | `DiffusionEventType` 已注册，无规则 / Publisher |


---

### 4.5 组件（后端，供实施参考）

```mermaid
classDiagram
    class ProductMetricsMapper {
        +toProductMetrics() 标量
    }
    class DeliveryHandler {
        +deliver() 投递 Perplexica
    }
    class RemoteTrackerRecordServiceImpl {
        +createTrackerRecord()
    }
    class TrackerRecordContentEnricher {
        +enrich(eventType, ownerId, trackerId, content) content
    }
    class ChartMetricsSnapshotNormalizer {
        +normalize(trackerId, eventType, content) content
    }
    class TrackerRecordRepository {
        +save()
    }

    ProductMetricsMapper --> DeliveryHandler : 上游标量 metrics
    DeliveryHandler --> RemoteTrackerRecordServiceImpl : PX 回调 createTrackerRecord
    RemoteTrackerRecordServiceImpl --> TrackerRecordContentEnricher : enrich 先于 normalize
    RemoteTrackerRecordServiceImpl --> ChartMetricsSnapshotNormalizer : trackerId≠0 带图 event
    ChartMetricsSnapshotNormalizer --> TrackerRecordRepository : 写 OTS
    TrackerRecordContentEnricher --> TrackerRecordRepository : 写 OTS / Brief 池
```



---

## 5. 非功能需求


| 方面  | 要求                                                        |
| --- | --------------------------------------------------------- |
| 性能  | `createTrackerRecord` 解析 + 校验/截断 P95 ≤ 50ms（单卡）           |
| 序列长度 | `ohlcv` / `sparkline` / `macd_series` / `ema` ≤ 30 点（含当日）；**不设**单卡 `props.metrics` 字节体积上限 |
| 观测  | 校验失败 / 序列截断（`chart_snapshot_*` 日志）                            |


---

## 6. 实施计划

### 阶段 1：P0（opendata + edgen-tracker）

1. `price_52w_extreme` 补全标量 metrics（§4.2 #1）
2. `ProductMetricsMapper`：量能 event 透传 `volume`、`avg_volume`；`volume_anomaly` 管内补写
3. `DimensionsEnricher` 出站写入 `metrics.ticker_icon`
4. `earnings_flash` 修 surprise bug
5. **edgen-tracker：** `createTrackerRecord` 写库/入池前：`TrackerRecordContentEnricher`（图表序列 opendata / theme 名 / 电话会 mixture）→ `ChartMetricsSnapshotNormalizer`（`trackerId≠"0"` 带图 event）
6. **proactive `ta_ema_cross`：** 新建 `ProactiveEmaCrossUtil` 产出 EMA(7,14) 标量；proactive 停用 SMA → `ta_ema_cross` 映射
7. `TaSignalMapper`：`ta_macd_cross` 补 `macd_signal` / `macd_histogram`
8. ~~**Perplexica：** 写图表序列~~ → **已由 edgen-tracker `TrackerRecordContentEnricher` 承担**（OHLCV 含 `volume`）

### 阶段 2：P1（财报四元组 + AI Pick + 板块轮动）

1. `earnings_flash` 扩展写出 `eps_actual`、`eps_estimate`、`revenue_actual`、`revenue_estimate`
2. `ai_pick_published` 写出 `entry_price`、`expected_return_pct`；`stop_loss_price` 有则写
3. `**sector_rotation` 跨 theme 配对（§4.2 #11）：**
  - 删除 `ThemeMarketDataHandler` 旧 `sector_rotation` 扇出
  - 新建 `SectorRotationPairingService` + `ThemeMarketPreheatJob` 末尾调用
  - 配置 spread 阈值与 cooldown
  - 出站 `from_theme` / `to_theme`（id）/ `outflow_volume_pct_1d` / `inflow_volume_pct_1d`；`source.theme` 双 id
4. **edgen-tracker `TrackerRecordContentEnricher`：** 回调入库前统一 enrich（`sector_rotation` → `*_theme_name`；`earnings_call_ready` → 用户语言 `title` / `transcripts`）
5. **`earnings_call_ready` 事件后移（§4.2 #13）：**
  - opendata：`saveTranscriptRawAndSendEvent` 拆为 `saveTranscriptRaw`（仅落 raw + 发 AI 任务，**不发事件**）
  - ai-agent：总结落库成功后回调 opendata 触发 `publishEarningsCallReady`
  - opendata：扩展 `EarningsProactivePublisher`，`metrics.title` + `metrics.transcripts` = `en-US` 正文
  - edgen-tracker：`TrackerRecordContentEnricher` → `earnings_call_ready` 分支按用户语言覆盖 `props.metrics.title` / `props.metrics.transcripts`

---

## 7. 验收标准

### P0：标量 + 图表快照

**AC-1：`ta_macd_cross` Tracker 投递 metrics**

- 触发：Perplexica 回调 `createTrackerRecord`（`ta_macd_cross`，`**trackerId≠"0"`**）
- 预期：`props.metrics` 含标量 + `ohlcv` + `macd_series`；最后一根 `ohlcv.time` ≤ `generatedAtMs`

**AC-2：`earnings_flash` metrics** — 同 v1.0

**AC-2b：`price_52w_extreme`**

- 预期：`props.metrics.sparkline`（≤30 点）

**AC-2c：量能 event 标量**

- 触发：`volume_surge` / `volume_anomaly` / `volume_shrink` Tracker 投递
- 预期：`volume_ratio_`* + `volume` + `avg_volume` 均在 `props.metrics`

**AC-2d：`earnings_call_ready` metrics**

- 前置：ai-agent 已完成 `EARNINGS_CALL_SUMMARY` 并落库 `earnings_call_title` / `earnings_call_transcripts`
- 触发：opendata 扩散 `earnings_call_ready` → Perplexica 回调 `createTrackerRecord`
- 预期（扩散）：`metrics.title` 为非空 string（`en-US` 短标题）；`metrics.transcripts` 为非空 string（`en-US` Markdown bullet 总结）
- 预期（回调后）：`TrackerRecordContentEnricher` 已将 `props.metrics.title` / `props.metrics.transcripts` 转为与用户 `language` 一致（非 `en-US` 用户）

**AC-3：`ta_ema_cross` 图表**

- 预期：`props.metrics` 含 `ema_7`/`ema_14` 标量 + `ohlcv` + `ema`（周期 7/14）

**AC-4：历史卡一致性**

- 触发：7 天前 Tracker 投递的信号卡，今日打开
- 预期：图表最新点仍为投递时快照，不随现价漂移

**AC-5：`ticker_icon` 出站** — 同 v1.0

**AC-6：`sector_rotation` 跨 theme 配对 + 本地化**

- 触发：`ThemeMarketPreheatJob` 完成后，`SectorRotationPairingService` 扫描同 market 主题排行；Perplexica 回调 `createTrackerRecord`（`trackerId≠"0"`）
- 预期（扩散）：`event_type=sector_rotation`；`source.theme` 含 2 个 **id**；`metrics` 含 `from_theme`、`to_theme`、`outflow_volume_pct_1d`、`inflow_volume_pct_1d`；**不含** `constituent_volume_`*
- 预期（回调后卡片）：`TrackerRecordContentEnricher` 已写入 `from_theme_name` / `to_theme_name`（与用户 `language` 一致）；`props.metrics` 保留 `from_theme` / `to_theme`（id）；`dimensions.theme` 为对应展示名列表
- 预期：`outflow_volume_pct_1d` 对应 `from_theme` 24h 涨跌幅（%）；`inflow_volume_pct_1d` 对应 `to_theme`

### 设计约束

- opendata 扩散 MQ **不写**图表序列
- 图表序列仅存在于 **命中 Tracker** 的 `tracker_record.content.props.metrics`

---

## 8. 不在本文范围

以下能力需另开设计，本文不描述：

- Moves **信号流**列表、分页、3 天窗过滤
- **顶部 Tracker**、今日待汇报、Not now
- edgen-tracker **召回 / 打分 / gate** 细节（§3 仅标注落点；链路定义见 Brief 设计与 `proactive-event.el.xml`）
- Perplexica 卡片文案 / `dynamic_ui` 布局生成细节
- Brief 入池（`tracker_id="0"`）图表与 metrics 契约 — 见 [Brief 设计](../20260603-financial-planner/20260607-v280-brief/design.md)
- 前端图表组件选型
- **卡片底部个性化文案**（如「You hold 9.2%…15% cap」）— 走持仓/Goal 服务，不进 event metrics
- **纪要解读段落** — 走 Perplexica 写入的卡片 `content`，非 metrics 出站

