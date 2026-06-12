# 技术规格：Financial Planner × Plaid 接入

## 文档变更记录

| 版本 | 日期 | 作者 | 状态 | 说明 |
|------|------|------|------|------|
| 1.0 | 2026-06-07 | luweiming | 草稿 | 初版：Plaid Webhook + mixture 同步 + opensocial 查询/手填 |
| 2.0 | 2026-06-07 | luweiming | 草稿 | 三文档拆分；`/financial/details`；写权限；档案复用 preferences |
| 2.1 | 2026-06-07 | luweiming | 草稿 | 结构重组：阅读指南、§4 索引、组件表归位 |
| 2.2 | 2026-06-07 | luweiming | 草稿 | mixture 仅账户域 Plaid API；授权/Webhook/主动 sync 复用 `publishStartListener` → open-listener `poll` |
| 2.3 | 2026-06-08 | luweiming | 草稿 | 同步策略；移除快照/独立余额表；余额并入 `owner_position_account` |
| 2.5 | 2026-06-08 | luweiming | 草稿 | 文档瘦身：Dubbo 字段/路由/AC 明细外链 api.md、plaid-integration.md、plan/ |
| 2.6 | 2026-06-08 | luweiming | 草稿 | §1.6 确认方案 A；poll 凭证/游标改 open-listener 查库，废弃 Dubbo `getPollContext` |
| 2.7 | 2026-06-08 | luweiming | 草稿 | Webhook 验签后**不走 Redis pub**；open-listener 内直接调 Plaid API → ONS |
| 2.8 | 2026-06-09 | luweiming | 草稿 | 新增 §8 测试范围（L1/L2/L4 + AC 映射） |
| 2.9 | 2026-06-09 | luweiming | 草稿 | §8.5 AC 映射细化：逐步骤、判定标准、用例 ID |
| 2.10 | 2026-06-09 | luweiming | 草稿 | 移除 §8.3 L3 韧性测试；章节重编号 |

## 文档体系

| 文档 | 职责 |
|------|------|
| **design.md（本文）** | 需求、架构、同步管道、写层原则、实施、验收与测试范围 |
| **[api.md](./api.md)** | HTTP 路径、Dubbo 方法/字段映射、写权限、`/financial/records` 路由 |
| **[data-model.md](./data-model.md)** | 表结构、字段、ER 图 |
| **[plaid-integration.md](./plaid-integration.md)** | Plaid API、Webhook 路由、Plaid→DO 映射 |
| **[financial-event-model.md](./financial-event-model.md)** | ONS Event 字段定义（open-listener 解析 → mixture 直写） |
| **[schemas/](./schemas/)** | `/financial/records` JSON Schema（#7–11）+ 示例 |

## 目录

| 部分 | 章节 | 内容 |
|------|------|------|
| 需求 | [§1](#1-需求分析) | 目标、功能、用户故事、方案决策 |
| 现状 | [§2](#2-现有系统分析) | Reference Map、技术栈 |
| 架构 | [§3](#3-方案架构) | 架构图、时序、影响分析 |
| 设计 | [§4](#4-详细设计) | Dubbo · 组件 · 同步逻辑 |
| 交付 | [§5–9](#5-非功能需求) | NFR · [§6 实施](#6-实施计划) · [§7 验收](#7-验收标准) · [§8 测试](#8-测试范围) · 未来 |

---

## 阅读指南

| 角色 | 阅读路径 |
|------|---------|
| 产品 / 评审 | §1.2 目标 → §1.3 功能 → [§7 验收](#7-验收标准) → [§8 测试](#8-测试范围) |
| App / opensocial | [api.md](./api.md) 全文 |
| mixture 后端 | [§4.1 写层与 poll](#41-dubbo-契约) → [api.md](./api.md) §4–7 → [plaid-integration.md](./plaid-integration.md) |
| open-listener | [financial-event-model.md](./financial-event-model.md) + [plaid-integration.md](./plaid-integration.md) §3–4 |
| 测试 / QA | [§7 验收](#7-验收标准) → [§8 测试](#8-测试范围) → `test-strategy.md`（开发阶段） |

**三条架构决策：**

1. **mixture 仅账户域 Plaid**；财务拉取在 open-listener → ONS → mixture Listener 直写 DO（Webhook **直接**拉 API；授权/刷新走 Redis poll）
2. **HTTP** → 账户 `/financial/accounts`（legacy `PositionApi`）；明细 `/financial/records`（`type`+`payload`）；档案 `/agents/preferences`
3. **写权限** → opensocial 仅 `MANUAL`；Plaid 数据只读，统一经 `FinancialDataWriteService` 落库

**本期不做：** 净资产快照、`getSnapshot` / `getNetWorthHistory`、定时全量 sync、Income/KYC 全流程（见 §9）。

---

## 1. 需求分析

### 1.1 概述

- **任务类型：** feature
- **输入来源：** `osp-wiki/features/20260603-financial-planner/analysis.md`、用户架构约束（webhook → open-listener，核心处理 → mixture）
- **关联项目：** mixture（Dubbo 核心业务）、open-listener（Webhook 适配）、opensocial（HTTP 适配）

本期目标：将 Plaid 作为 Financial Planner 主数据平台接入，实现**事件驱动**的数据同步。系统存在三条独立入口链路：

1. **用户请求链路：** Edgen App → opensocial（HTTP 网关，仅转发）→ mixture（Link 授权、账户落库；**仅**调用 Plaid 账户域 API）
2. **Redis 触发同步（授权全量 / 用户刷新）：** mixture `publishStartListener(accountId)` → Redis pub/sub → open-listener `ListenerService.poll` → 查库取凭证 → 拉 Plaid 财务 API → ONS → mixture 写库
3. **Webhook 增量（稳态日常）：** Plaid → open-listener 验签 → **open-listener 内直接**查库 → 调 Plaid 财务 API → ONS → mixture 写库（**不经 Redis pub、不调 mixture Dubbo 触发**）

### 1.2 业务目标

| 编号 | 目标 | 可度量指标 | 目标值 |
|------|------|-----------|--------|
| BG-1 | 用户可连接美加银行账户/信用卡/投资/负债 | Plaid Link 完成率 | ≥ 70%（授权流程无阻断） |
| BG-2 | 连接后快速获得财务数据 | 首次数据可用时间 | 银行近 30 天 ≤ 15s；完整历史 ≤ 90s |
| BG-3 | 数据持续保持新鲜 | Webhook 触发后同步成功率 | ≥ 99%（24h 滚动，排除 ITEM:ERROR） |
| BG-4 | 支撑 CFP 仪表盘只读查询 | 明细查询（`/financial/records`） | **本期**：无聚合快照；**延后** `owner_net_worth_snapshot` |
| BG-5 | 补齐 Plaid 无法获取的数据 | 用户补充数据完整率 | 税务申报状态填写率 ≥ 60% |

**关联目标：** Edgen Diagnosis Engine L3 Verified 体检（连账户后环状态升级）、净资产趋势图、支出分析模块。

### 1.3 核心功能与优先级

| 编号 | 名称 | 描述 | 优先级 | 关联目标 |
|------|------|------|--------|---------|
| F-1 | Plaid Link 授权 | mixture 创建 Link Token、交换 public_token、存储 Item | P0 | BG-1 |
| F-2 | Webhook 接入 | Plaid 直连 open-listener 域名，验签后**进程内直接**拉 Plaid API → ONS | P0 | BG-2, BG-3 |
| F-3 | 增量数据同步 | open-listener `poll` 按 webhook 提示拉 Plaid API，ONS 明细 Event 落库 | P0 | BG-2, BG-3 |
| F-4 | 财务快照 | 数据变更后聚合 `OwnerNetWorthSnapshotDO` | **延后** | BG-4 |
| F-5 | 财务明细查询 | 明细钻取走 `/financial/records`、账户走 `/financial/accounts` | P0 | BG-4 |
| F-6 | 用户补充数据 | 账户走 `/financial/accounts`；其余 7 类明细走 `/financial/records` | P0 | BG-5 |
| F-8 | 定期支出识别 | Plaid Recurring add-on 同步至 `owner_recurring_stream`；支持手填 | P1 | BG-4 |
| F-9 | 按需账户同步 | 复用 `POST /v2/positions/accounts/{accountId}/sync` 触发 Plaid 余额/持仓刷新 | P1 | BG-3 |
| F-10 | Identity / Income | 身份预填与收入数据同步 | P2 | BG-5 |
| F-11 | Identity Verification | KYC 独立流程 | P2 | — |

### 1.4 用户故事

| ID | 角色 | 价值 | 正向路径 | 异常 / 边界 |
|----|------|------|---------|------------|
| US-1 | 美加用户 | Plaid 一键连账户 | connect → Link → authorization → **INITIAL_SYNC 全量一次** | ITEM:ERROR 断连重授权；账户 UK upsert 不重复建户 |
| US-2 | 系统 | **稳态** Webhook 驱动增量 | 授权后日常**仅** Webhook → open-listener 直接拉 API → ONS → 落库；**无**定时全量轮询 | 限频退避；eventId 幂等；token 不出 ONS |
| US-1b | App 用户 | 主动刷新账户 | `POST .../accounts/{id}/sync` → `MANUAL_REFRESH` poll | 5min 限流；仅刷新该账户 |
| US-3 | 无 Plaid 用户 | 手填补充财务 | 建 MANUAL 账户 → `/financial/records` 写明细 | `platform≠MANUAL` 写 → FORBIDDEN |
| US-4 | App | 财务明细查看 | `GET /financial/records`、`GET /financial/accounts` | 无 Plaid 时读 MANUAL 明细；聚合快照本期不做 |

### 1.5 技术约束

#### 显式约束

| 约束项 | 描述 | 来源 |
|--------|------|------|
| Webhook 在 open-listener | Plaid Dashboard 配置的 webhook URL 指向 **open-listener 独立域名**，请求直连 open-listener，不经 opensocial | 用户明确要求 |
| Webhook 处理流程 | open-listener 验签 → **直接**查库 + 调 Plaid 财务 API → `PlaidFinancialEventMapper` → ONS；**不经 Redis pub** | 用户明确要求 |
| mixture 仅管账户域 Plaid API | mixture `PlaidApiClient` 仅 Link/账户（`link/token/create`、`public_token/exchange`、`accounts/get`、`item/get`、`item/remove`）；财务拉取在 open-listener | 用户明确要求 |
| Redis sub 触发范围 | **仅**授权 `INITIAL_SYNC`、用户 `MANUAL_REFRESH` 经 `publishStartListener` → `ListenerService.poll`；**Webhook 不走此路径** | 与 SnapTrade 授权/sync 一致 |
| opensocial 薄适配 | 通过 Dubbo 转发 mixture 查询与用户补充数据，不在网关层实现业务 | 用户明确要求 |
| opensocial 不集成 Plaid SDK | opensocial 仅为 HTTP 网关，pom 中不引入任何 Plaid 依赖 | 用户明确要求 |
| mixture / open-listener 各自集成 SDK | 有需要时由各自服务引入 Plaid 官方 SDK，opensocial 不参与 | 用户明确要求 |
| 事件驱动，禁止全量轮询 | 万级用户下不做定时遍历全量拉取 | analysis.md §6.4 |
| access_token 加密存储 | 不出现在日志、前端、MQ 明文 | analysis.md §8.1 |
| 读写分离 | 本期明细直读 Write Layer 各表；聚合快照 `owner_net_worth_snapshot` **延后** | — |

#### 隐式约束（推导结论）

| 约束项 | 描述 | 推导依据 |
|--------|------|---------|
| Dubbo 跨服务调用 | open-listener → mixture 使用 Dubbo RPC（与现有 SnapTrade connect 模式一致） | mixture-api 已有 IRemoteBrokersService |
| TableStore 持久化 | 沿用 mixture OTS 存储，与 OwnerPositionAccountDO 一致 | mixture-dal 现有模型 |
| 与 SnapTrade 并存 | Plaid 为主、SnapTrade 互补，不破坏现有 position 模块 | analysis.md §1.4 |
| Plaid 产品最小集 | MVP 声明 transactions + investments + liabilities + balance | analysis.md §2.1 |

### 1.6 方案决策

**方案对比：**

| 维度 | 方案 A: open-listener 拉取 + ONS + mixture 写库（SnapTrade 同模式） | 方案 B: mixture 二次拉取（旧） | 方案 C: mixture 直接暴露 Webhook 端点 |
|------|----------------------------------------------------------------|----------------------------|--------------------------------------|
| 技术路线 | Redis sub → poll → **查库取 token/游标** → 拉 Plaid → 解析明细 Event → ONS → Listener 写库 | open-listener 仅信号 → mixture 拉 Plaid | Plaid → mixture HTTP webhook |
| 优势 | **与 SnapTrade 一致**；mixture 无财务 API、无 Plaid 解析；Event 字段对齐 DO；**无 token Dubbo 传输** | — | 链路短 |
| 劣势 | open-listener 需 Plaid SDK + Mapper + **DAL 只读 + KMS 解密** | mixture 臃肿、两套模式 | 违背 webhook 边界 |
| 风险 | open-listener KMS 解密权限需审计 | — | — |
| **推荐度** | ⭐⭐⭐ | ⭐ | ⭐ |

**选定方案：** **方案 A**
**选型理由：** 与 SnapTrade `publishStartListener` → `ListenerService.poll` 完全一致；mixture `PlaidApiClient` 仅账户域；财务拉取、Event 解析在 open-listener；mixture 经 ONS **只写库**。`access_token` / `sync_state` 存 `owner_financial_connection`，open-listener poll 时**直接查 OTS + KMS 解密**（进程内使用），**禁止**经 Dubbo / ONS / 日志传出明文。
**事件契约：** [financial-event-model.md](./financial-event-model.md)
**淘汰方案：** 方案 B（mixture 二次拉取）；方案 C（mixture 直连 Webhook）；Dubbo `getPollContext` 传 token（早期草案，已由查库替代）。

**YAGNI 检查（本期不做）：** Identity Verification 全流程、Income 税务闭环、欧洲 Investments、链上钱包聚合。Recurring Transactions 为 **P1（F-8）**，需 Plaid add-on 开通后接入。

### 1.7 风险与缺口（摘要）

| 类型 | 项 | 缓解 / 结论 |
|------|-----|-----------|
| 风险 | Plaid 产品开通延迟 | SnapTrade 互补；Recurring 为 P1 |
| 风险 | Webhook 丢失 | `reconcileSync` 补偿（>24h 未同步） |
| 风险 | SnapTrade 数据重复 | `include_in_net_worth` + UI 隐藏 |
| 缺口 | open-listener 独立部署 | 按独立服务设计 Dubbo，不假设同仓库 |
| 缺口 | 账户表复用 | 已决：复用 `owner_position_account`，见 [data-model.md](./data-model.md) |

---

## 2. 现有系统分析

### Reference Map（参考实现映射）

| 组件 | 参考实现 | 关键模式 | 是否遵循 |
|------|---------|---------|---------|
| Webhook 接入层 | `osp-wiki/features/20251103-open-listener/02-architecture-design.md` §2.3 | `POST /webhook/{platform}`、验签、异步处理、eventId 幂等 | ✅ 遵循 |
| 平台适配器 | SnapTradeAdapter 设计（同上文档 §2.1.1） | `PlatformAdapter` 接口、`handleWebhook()` 返回标准事件 | ✅ 遵循，新增 PlaidAdapter |
| MQ 事件消费 | `mixture-server/.../mq/OpenListenerEventListener.java` | ONS 消费、Redis 幂等、重试；扩展财务 `eventType` 分支 | ✅ 本期主路径（与 SnapTrade 一致） |
| 同步触发 | `BrokersServiceImpl.publishStartListener` | Redis channel `REDIS_CHANNEL_START_WS` → open-listener poll | ✅ 授权全量 / 用户主动 sync；**Webhook 不经过** |
| 财务 ONS 事件 | [financial-event-model.md](./financial-event-model.md) | `BankTransactionEvent` 等 DO 对齐明细 | ✅ open-listener 解析发布 |
| 账户连接 | `IRemoteBrokersService` + `BrokersServiceImpl` | Dubbo 暴露 connect、ConnectResponse | ✅ 遵循，扩展 Plaid Link |
| 持仓账户 DO | `OwnerPositionAccountDO` | OTS 注解、platform + platformAccountId 唯一索引 | ✅ 新表沿用相同 Builder 模式 |
| 分布式锁 | `PositionAccountServiceImpl` | RedisDistributedLock + 双重检查 | ✅ Item 创建沿用 |
| 聚合快照 | `owner_net_worth_snapshot` | append-only 仪表盘 | ❌ **本期不做** |

* **技术栈：** Java 17 + Spring Boot + Dubbo RPC + 阿里云 OTS (TableStore) + Redis + ONS (RocketMQ) + ElasticJob
* **相关架构与模式：** open-listener 多平台适配器 + mixture Dubbo 服务 + ONS 异步解耦
* **关键集成点：**
  - Edgen App → opensocial：HTTPS（`PositionApi` + `FinancialPlannerApi`）
  - opensocial → mixture：Dubbo 转发（`IRemoteBrokersService`、`IRemoteOwnerPosition*`、`IRemoteFinancialPlannerService`、`IRemotePlaidLinkService`）
  - mixture → open-listener：**Redis pub/sub** `publishStartListener` → `ListenerService.poll`（**仅** INITIAL_SYNC / MANUAL_REFRESH）
  - Plaid Webhook → open-listener：**验签后进程内直接**查 OTS + 调 Plaid API → ONS（**不经 Redis pub**）
  - open-listener → mixture：**ONS 明细 Event** → `OpenListenerEventListener` → `FinancialDataWriteService`
  - mixture → Plaid：Plaid Java SDK（`PlaidApiClient`，**仅账户域** API）
  - open-listener → Plaid：Plaid Java SDK（`PlaidApiClient`，**财务拉取** API）
  - mixture → opendata：资产 symbol 映射（复用 OpenDataReference）

---

## 3. 方案架构

### 3.1. 高层设计与架构图

```mermaid
graph TB
    subgraph External["外部"]
        Plaid[Plaid API + Webhook]
        App[Edgen App]
    end

    subgraph OpenSocial["opensocial 服务（API 网关）"]
        Gateway[opensocial HTTP<br/>PositionApi + FinancialPlannerApi]
    end

    subgraph OpenListener["open-listener 服务（独立域名）"]
        Domain["https://listener.example.com"]
        WH["POST /api/v1/webhook/plaid"]
        Validator[PlaidWebhookValidator<br/>JWT 验签]
        WHHandler[PlaidWebhookHandler<br/>验签后直接同步]
        ListenerSvc[ListenerService.poll<br/>仅 Redis 触发]
        PlaidAdp[PlaidAdapter.poll<br/>拉 API + EventMapper]
        PollCtx[PlaidPollContextLoader<br/>查 Connection + KMS 解密]
        Dedup[Redis 幂等去重]
        OLPlaid[open-listener PlaidApiClient<br/>transactions/holdings/liabilities]
        ONSPub[ONS Producer<br/>明细 Financial*Event]
        RedisSub[Redis sub<br/>START_WS channel]
    end

    subgraph Mixture["mixture 服务"]
        Listener[OpenListenerEventListener<br/>消费 ONS 直接写库]
        LinkAPI[PlaidAdapter<br/>connect / authorization / removeItem]
        PlaidClient[PlaidApiClient<br/>仅 Link/账户 API]
        PubStart[publishStartListener<br/>Redis pub]
        WriteLayer[Write Layer DO<br/>Item/Account/Transaction...]
        DubboFP[IRemoteFinancialPlannerService<br/>财务专有读/写]
        DubboPos[IRemoteOwnerPosition*<br/>账户/持仓/成交]
        WriteSvc[FinancialDataWriteService<br/>统一落库]
    end

    subgraph Storage["存储"]
        OTS[(TableStore)]
        Redis[(Redis)]
    end

    App -->|HTTPS| Gateway
    Gateway -->|Dubbo| LinkAPI
    Gateway -->|Dubbo| DubboFP
    Gateway -->|Dubbo| DubboPos
    Domain --> WH
    Plaid -->|Webhook 直连 open-listener 域名| Domain
    WH --> Validator --> Dedup
    Dedup -->|异步| WHHandler
    WHHandler --> PollCtx
    WHHandler --> OLPlaid
    PubStart -->|Redis pub| RedisSub
    RedisSub --> ListenerSvc --> PlaidAdp
    PlaidAdp --> PollCtx
    PollCtx -->|只读| OTS
    PlaidAdp --> OLPlaid
    OLPlaid --> Plaid
    WHHandler --> ONSPub
    PlaidAdp --> ONSPub
    ONSPub -->|T_OPEN_LISTENER_EVENT| Listener
    Listener --> WriteSvc
    App -->|Plaid Link SDK| Plaid
    LinkAPI --> PlaidClient
    PlaidClient --> Plaid
    LinkAPI -->|授权后每账户| PubStart
    WriteSvc --> WriteLayer --> OTS
    DubboFP --> WriteLayer
    DubboFP --> WriteSvc
    DubboPos --> WriteSvc
    WriteSvc --> WriteLayer
    Dedup --> Redis
    PubStart --> Redis

    style External fill:#6C8EBF,stroke:#4A6D9E,color:#fff
    style OpenSocial fill:#9B7ED9,stroke:#6B4FA8,color:#fff
    style OpenListener fill:#4A90D9,stroke:#2C5F8A,color:#fff
    style Mixture fill:#67B168,stroke:#3D7A3E,color:#fff
    style Storage fill:#E8943A,stroke:#B06D1F,color:#fff
```

**职责边界：**

| 服务 | 职责 | 不负责 |
|------|------|--------|
| **Edgen App** | 调用 opensocial HTTP 接口；集成 Plaid Link SDK 完成用户授权 UI | 不直连 mixture Dubbo；不直连 Plaid 服务端 API（除 Link SDK） |
| **opensocial** | API 网关：HTTP 接入、鉴权、**Dubbo 转发**至 mixture | **不集成 Plaid SDK**；**不接收 Plaid Webhook**；不调 Plaid API；不落库 |
| **mixture** | Link 授权、账户/Connection 落库、`publishStartListener`、ONS 消费写库 | 不调 Plaid 财务 API；不对外暴露 Webhook；**本期不做**净资产快照聚合 |
| **open-listener** | Webhook 验签后**直接**查库 + 调 Plaid 财务 API → ONS；Redis sub 仅处理授权全量 / 用户刷新 `poll` | 不写业务表；token 仅进程内解密；不经 opensocial、Webhook **不发 Redis pub** |

**服务组件归属：** 完整类/接口映射见 [§4.3](#43-组件结构)。

| 服务 | 核心组件（摘要） |
|------|----------------|
| **opensocial** | `PositionApi`、`FinancialPlannerApi`、`FinancialDetailRouter` |
| **mixture** | `PlaidAdapter`（账户域）、`publishStartListener`、`FinancialDataWriteService`、`IRemote*` Dubbo |
| **open-listener** | `WebhookController`、`PlaidWebhookValidator`、`PlaidWebhookHandler`（验签后直接同步）、`PlaidPollContextLoader`、`PlaidAdapter.poll`（Redis 触发）、`PlaidApiClient`（财务域）；依赖 **mixture-dal 只读** Builder |
| **mixture-dal** | Connection / Balance / Transaction 等新 DO；扩展 `owner_position_*` |

**Plaid SDK 集成边界：**

| 服务 | 是否集成 Plaid SDK | 集成的 SDK / 用途 | 说明 |
|------|-------------------|------------------|------|
| **opensocial** | ❌ 不集成 | — | 纯网关转发，pom 零 Plaid 依赖 |
| **mixture** | ✅ 集成 | `com.plaid:plaid-java`（**账户域**） | `link/token/create`、`public_token/exchange`、`accounts/get`、`item/get`、`item/remove` |
| **open-listener** | ✅ 集成 | `com.plaid:plaid-java`（**财务域** + 验签） | `transactions/sync`、`holdings/get`、`liabilities/get`、`recurring/get` 等；JWT 验签 |
| **Edgen App** | ✅ 集成（客户端） | Plaid Link SDK（iOS / Android / Web） | 仅用于用户授权 UI，与 opensocial / mixture 无关 |

### 3.2. 时序与数据流

| 链路 | 路径 | 频率 |
|------|------|------|
| 用户请求 | App → opensocial → mixture Dubbo（不经 Webhook） | 按需 |
| **授权首次全量** | authorization 落库 → 每账户 `publishStartListener`（`INITIAL_SYNC`）→ poll → ONS → 写库 | **每账户授权成功仅一次** |
| **Webhook 增量** | Plaid → open-listener 验签 → **直接**查库 + 调 Plaid API → ONS → 写库（**无 Redis pub**） | **稳态唯一自动路径** |
| **用户主动刷新** | `syncPositionData` → `publishStartListener`（`MANUAL_REFRESH`）→ Redis poll → ONS → 写库 | 用户按需 |

> **禁止**定时任务遍历全量 Item 拉 Plaid（见 §1.5 事件驱动约束）。

#### 3.2.1 授权与首次同步

```mermaid
sequenceDiagram
    participant App as Edgen App
    participant OS as opensocial Gateway
    participant Brk as mixture BrokersServiceImpl
    participant Adp as mixture PlaidAdapter
    participant PC as mixture PlaidApiClient
    participant DB as mixture TableStore
    participant Redis as Redis pub/sub
    participant LS as open-listener ListenerService
    participant OL as open-listener PlaidAdapter
    participant OLPC as open-listener PlaidApiClient
    participant Plaid as Plaid API
    participant ONS as ONS
    participant L as OpenListenerEventListener

    App->>OS: GET /v2/positions/breaker/plaid/connect
    OS->>Brk: Dubbo connect
    Brk->>Adp: connect
    Adp->>PC: createLinkToken
    PC->>Plaid: POST link/token/create
    Plaid-->>App: link_token（经 OS 返回）

    App->>Plaid: Plaid Link SDK 授权
    App->>OS: POST authorization
    OS->>Brk: processAuthorization
    Brk->>Adp: processAuthorization
    Adp->>PC: exchangePublicToken + getAccounts
    PC->>Plaid: exchange + accounts/get
    Adp->>DB: upsert Connection + Account
    loop 每个 accountId
        Brk->>Redis: publishStartListener(accountId)
    end
    Redis->>LS: ListenerDTO START
    LS->>OL: poll(accountId)
    OL->>DB: 只读 Account → Connection；KMS 解密 auth_info
    OL->>OLPC: transactions/sync + holdings + liabilities
    OLPC->>Plaid: 财务 API
    OL->>ONS: Financial*Event
    ONS->>L: consume → FinancialDataWriteService → DB
```

#### 3.2.2 日常 Webhook 增量同步（open-listener 内直接拉取）

```mermaid
sequenceDiagram
    participant Plaid as Plaid API
    participant WH as open-listener WebhookController
    participant V as Validator
    participant H as PlaidWebhookHandler
    participant DB as TableStore 只读
    participant API as PlaidApiClient
    participant Map as PlaidFinancialEventMapper
    participant MQ as ONS
    participant L as OpenListenerEventListener

    Plaid->>WH: POST webhook（item_id + type/code）
    WH->>V: JWT 验签 + Redis 幂等
    WH-->>Plaid: 200 OK（立即返回）
    Note over WH,H: 异步线程池，不经 Redis pub / mixture Dubbo
    WH->>H: handleWebhook(payload)
    H->>DB: item_id → Connection；KMS 解密 auth_info；读 sync_state
    H->>H: Item 级 Redis 锁
    H->>API: 按 webhook_type/code 路由调财务 API
    API->>Plaid: transactions/sync 等
    Plaid-->>API: 业务数据
    H->>Map: 解析为 Financial*Event
    Map->>MQ: 发布 ONS
    MQ->>L: consume → FinancialDataWriteService → 写库
```

> **不经 Redis pub：** Webhook 与授权/用户刷新的 `publishStartListener` 路径分离；同 Item 并发 webhook 由 **Item 级 Redis 锁** 串行（见 §4.4.2）。

#### 3.2.3 用户主动刷新（`MANUAL_REFRESH`）

```mermaid
sequenceDiagram
    participant App as Edgen App
    participant OS as opensocial
    participant Brk as mixture syncPositionData
    participant Redis as Redis pub/sub
    participant LS as ListenerService
    participant OL as PlaidAdapter.poll
    participant MQ as ONS
    participant L as OpenListenerEventListener

    App->>OS: POST .../accounts/{accountId}/sync
    OS->>Brk: Dubbo syncPositionData
    Brk->>Brk: BrokerSyncWindow 限流（可选命中缓存）
    Brk->>Redis: publishStartListener(accountId, MANUAL_REFRESH)
    Redis->>LS: START
    LS->>OL: poll → balance/get + holdings + ...
    OL->>MQ: Financial*Event
    MQ->>L: consume → 写库（balance_source=MANUAL_REFRESH）
```

> 稳态下用户觉得数据偏旧时手动触发；**不替代** Webhook 日常增量。

#### 3.2.4 用户手填与 Webhook 写路径收敛（同一落库实现）

```mermaid
sequenceDiagram
    participant App as Edgen App
    participant OS as opensocial Gateway
    participant FW as FinancialDataWriteService
    participant L as OpenListenerEventListener
    participant DB as TableStore

    Note over App,DB: 路径 A — 用户手填
    App->>OS: POST /financial/records (type=POSITION_ASSET)
    OS->>OS: FinancialDetailRouter → PositionAssetService
    OS->>FW: saveHolding(MANUAL)
    FW->>DB: upsert owner_position_account + balance

    Note over App,DB: 路径 B — poll + ONS（open-listener 拉取，同一写层）
    L->>FW: saveAccount/saveHolding/saveBankTransaction(PLAID)
    FW->>DB: upsert 同一批 Write Layer 表
```

### 3.3. 影响分析（必须）

* **侵入性：**
  - **mixture-api**：新增 `IRemotePlaidLinkService`（`removeConnection`）、`IRemoteFinancialPlannerService`（`listConnections`）；扩展 `AuthorizationCallbackRequest`；**不新增** `getPollContext`
  - **mixture-server**：引入 `plaid-java` SDK；新增 `plaid` 包（`PlaidAdapter`、`PlaidApiClient` 账户域）；**不新增** `PlaidSyncService`、`NetWorthCalculator`
  - **mixture-dal**：新增 Connection / BankTransaction 等 DO/Builder（见 §4.2）；**扩展** `OwnerPositionAccountDO`、`OwnerPositionAssetDO`、`OwnerPositionOrderDO` 列，账户/持仓/成交均复用现有表
  - **open-listener**（独立仓库）：引入 `plaid-java` SDK；依赖 **mixture-dal 只读**；新增 `PlaidPollContextLoader`、`PlaidAdapter.poll`、`PlaidApiClient`（财务域）、`PlaidWebhookValidator`、`WebhookController`；配置 KMS 解密（与 mixture 同密钥）
  - **opensocial**：**复用** `PositionApi`（`/v2/positions/**`）；**新增** `FinancialPlannerApi`（仅 `/financial/**` 财务专有）；**不引入 Plaid SDK**
  - **Edgen App**：集成 Plaid Link 客户端 SDK（授权 UI），调用 opensocial HTTP 接口

* **兼容性：**
  - 现有 SnapTrade position 接口保持不变
  - `PlatformName` 枚举扩展 `PLAID`，不影响已有平台
  - **账户复用** `owner_position_account`；Connection 等新表使用 `owner_financial_*` / 其他 Write Layer 前缀，与现有持仓表并存

* **风险与缓解：**
  - Webhook 须在 3s 内响应 → HTTP 立即 200；验签后在 open-listener **异步线程池**内直接调 Plaid API → ONS（**不发 Redis pub**）
  - 投资账户与 SnapTrade 重复 → 账户级 `includeInNetWorth` 默认 true，UI 提供隐藏开关（P1）

---

## 4. 详细设计

| 小节 | 内容 | 权威来源 |
|------|------|---------|
| [§4.1](#41-dubbo-契约) | poll 管道 + 写层原则 | **本节** + [api.md](./api.md) |
| [§4.2](#42-数据模型) | 表结构、ER、字段 | [data-model.md](./data-model.md) |
| [§4.3](#43-组件结构) | 组件归属、类图、设计决策 | **本节** |
| [§4.4](#44-关键逻辑与伪代码) | 同步流程摘要、重试 | **本节** + [plaid-integration.md](./plaid-integration.md) §3 |
| [§4.5](#45-技术挑战与设计考量) | 技术挑战速查 | **本节** |

> **HTTP / Dubbo 字段** → [api.md](./api.md) §4–7。**表字段** → [data-model.md](./data-model.md)。  
> **本节仅保留：** poll 管道、写层架构、写权限原则（不重复 Request/DTO 明细）。

### 4.1. Dubbo 与写层

**接口索引（方法/字段明细 → [api.md](./api.md)）：**

| 接口 | 职责 | 调用方 |
|------|------|--------|
| `IRemoteBrokersService`（扩展） | `publishStartListener` | mixture 授权 / 用户 sync 触发；**Webhook 不调用** |
| `IRemoteBrokersService` | Plaid 授权、`syncPositionData` | opensocial |
| `IRemoteOwnerPosition*` | 账户 / 持仓 / 成交 | opensocial |
| `IRemoteFinancialPlannerService` | 余额、流水、负债、定期流（**本期不做**快照查询） | opensocial |
| `FinancialDataWriteService` | 唯一落库 + 写权限校验 | 内部 + ONS Listener |
| `IRemotePlaidLinkService` | `removeConnection` | opensocial |
| `IRemoteAgentService` | 规划档案（preferences） | opensocial |

#### 4.1.1 poll 管道专用（mixture ↔ open-listener）

> **已废弃：** `IRemotePlaidSyncService`、`getPollContext`（Dubbo 传 token）。财务拉取不在 mixture 执行；凭证由 open-listener **查库**获取。

| 组件 / 方法 | 调用方 | 说明 |
|------------|--------|------|
| `PlaidPollContextLoader.load(accountId)` | open-listener `PlaidAdapter.poll` | 只读 `owner_position_account` → `connection_id` → `owner_financial_connection`；KMS 解密 `auth_info` 得 `accessToken`；读 `sync_state`；组装 `accountIdMap`（同 Connection 下 `(platform, platform_account_id)` → 内部 `id`） |
| `ConnectionBuilder.getByPlatformConnectionId` | open-listener Webhook / poll | `item_id` → Connection → `connection_id` 索引查账户 |
| `publishStartListener(accountId)` | 授权 `INITIAL_SYNC` / `syncPositionData` `MANUAL_REFRESH` | Redis `REDIS_CHANNEL_START_WS` |

**两条财务拉取路径（落库收敛一致）：**

| 触发 | 路径 |
|------|------|
| Webhook（稳态增量） | `PlaidWebhookHandler` → 查库 → `PlaidApiClient` → ONS → mixture 写库 |
| Redis pub（授权全量 / 用户刷新） | `publishStartListener` → `ListenerService.poll` → 查库 → `PlaidApiClient` → ONS → mixture 写库 |

共享后半段：`PlaidPollContextLoader` → `PlaidFinancialEventMapper` → ONS → `FinancialDataWriteService`。Event 契约 → [financial-event-model.md](./financial-event-model.md)。

**`PlaidPollContextLoader` 查库步骤：**

```
1. account = AccountBuilder.getById(accountId)
2. connection = ConnectionBuilder.getById(account.connectionId)
3. if connection.status != 0 → skip poll
4. accessToken = KmsDecrypt(connection.authInfo).accessToken
5. syncState = parse(connection.syncState)
6. accountIdMap = AccountBuilder.listByConnectionId(connection.id)
   → map(platformAccountId → id)
```

**mixture `PlaidAdapter`（账户域）摘要：**

| 场景 | 关键步骤 |
|------|---------|
| connect | `PlatformName.PLAID`；`products` 含 transactions；webhook 填 open-listener 域名 |
| authorization | KMS 加密 `auth_info`；UK upsert Connection；`getAccounts` 建 Account；**每账户** `publishStartListener` |
| sync（P1） | `BrokerSyncWindow` 限流 → `publishStartListener`（`MANUAL_REFRESH`） |

#### 4.1.2 统一写层（`FinancialDataWriteService`）

> mixture **唯一落库实现**。用户写经 Dubbo → 本服务；Plaid 同步经 ONS → `OpenListenerEventListener` → 本服务。

| 方法族 | 调用方 | `platform` |
|--------|--------|------------|
| `saveAccount` / `saveHolding` / `saveInvestmentTransaction` 及 delete | `IRemoteOwnerPosition*` + ONS | MANUAL / PLAID |
| `saveAccountBalance` / `saveOtherAsset` / `saveLiability` / `saveBankTransaction` / `saveRecurringStream` 及 delete | `IRemoteFinancialPlannerService` + ONS | MANUAL / PLAID |
| `markBankTransactionDeleted` / `markRecurringStreamMature` | 仅 ONS（Plaid 增量语义） | PLAID |

**写权限（摘要）：** opensocial 路径仅 `MANUAL`；查库取 `platform` 非 MANUAL 即 `FORBIDDEN`；新建强制 `platform=MANUAL`。完整规则 → [api.md](./api.md) §3。

**mixture 特有校验：**

- MANUAL 账户唯一：二级索引 `index_position_account_by_platform_type_account_type_v1`（`platform`+`type`+`account_type`，过滤 `owner_id`+`status=0`）；`type=other` 时 `account_type` 固定 `other`，每用户 1 个容器
- MANUAL 挂靠虚拟 Connection：`platform_connection_id=MANUAL-{ownerId}`
- 落库路由（手填与 Plaid 同表）→ [data-model.md](./data-model.md) §2、[api.md](./api.md) §6

### 4.2. 数据模型

> 表清单、ER 图、10 张表字段、约束 → **[data-model.md](./data-model.md)**  
> 表 → HTTP 速查 → **[api.md](./api.md) §6**

### 4.3. 组件结构

**服务组件归属（类 / 接口所在服务）：**

| 组件 | 所属服务 | 包路径（mixture-server 侧） | 说明 |
|------|---------|---------------------------|------|
| `PositionApi` + `PositionApiDelegateImpl` | **opensocial** | `opensocial-mixture/.../delegate/` | 账户/授权 HTTP；[api.md](./api.md) §5.1 |
| `FinancialPlannerApi` + `FinancialDetailRouter` | **opensocial** | `org.opensocial.*.openapi.controller` | `/financial/records` 路由 |
| `IRemotePlaidLinkService` | **mixture** | `mixture-api` / `mixture-server/.../remote` | 仅 `removeConnection`（HTTP `#13`） |
| `PlaidAdapter`（`PlatformAdapter`） | **mixture** | `mixture-server/.../plaid` | connect、processAuthorization（账户域） |
| `PlaidAdapter.poll`（`PlatformAdapter`） | **open-listener** | `open-listener/.../plaid` | 财务拉取 + Event 映射 |
| `PlaidApiClient`（账户域） | **mixture** | `mixture-server/.../plaid/client` | Link / accounts / item |
| `PlaidApiClient`（财务域） | **open-listener** | `open-listener/.../plaid/client` | transactions / holdings / liabilities |
| `IRemoteOwnerPositionAccountService` 等 | **mixture** | `mixture-api` / `mixture-server/.../remote` | 复用账户/持仓/成交 Dubbo |
| `IRemoteFinancialPlannerService` | **mixture** | `mixture-api` / `mixture-server/.../remote` | 余额、流水、负债、定期流等 |
| `FinancialDataWriteService` | **mixture** | `mixture-server/.../financial/write` | 唯一落库；Dubbo 写与 Plaid 同步共用 |
| `PlaidPollContextLoader` | **open-listener** | `open-listener/.../plaid/context` | 只读 DAL + KMS；替代 Dubbo `getPollContext` |
| `IRemoteBrokersService`（扩展） | **mixture** | `mixture-server/.../position/impl/` | `publishStartListener` |
| `PlaidWebhookController` / `PlaidWebhookHandler` | **open-listener** | `open-listener/.../plaid` | Webhook 验签 → **直接**拉 Plaid → ONS |
| `PlaidFinancialEventMapper` | **open-listener** | `open-listener/.../plaid` | Plaid 响应 → ONS Event |
| `OwnerFinancialConnectionDO` 等 | **mixture** | `mixture-dal` | 新 DO + 扩展 `owner_position_*` |

**Level 3 — Plaid poll 管道（类图）**

```mermaid
classDiagram
    class BrokersServiceImpl {
        +publishStartListener(accountId)
    }
    class PlaidPollContextLoader {
        <<open-listener>>
        +load(accountId) PlaidPollContext
    }
    class PlaidAdapter_mixture {
        <<mixture>>
        +connect()
        +processAuthorization()
    }
    class PlaidAdapter_poll {
        <<open-listener>>
        +poll(accountId) SyncResult
        +handleWebhook(payload) void
    }
    class PlaidApiClient_OL {
        <<open-listener>>
        +syncTransactions()
        +getHoldings()
        +getLiabilities()
    }
    class PlaidFinancialEventMapper {
        +mapToEvents(response, ctx) List~Event~
    }
    class OpenListenerEventListener {
        +onMessage(event)
    }
    class FinancialDataWriteService {
        +saveBankTransaction()
        +saveHolding()
    }

    PlaidAdapter_mixture --> BrokersServiceImpl
    PlaidAdapter_poll --> PlaidPollContextLoader
    PlaidAdapter_poll --> PlaidApiClient_OL
    PlaidAdapter_poll --> PlaidFinancialEventMapper
    OpenListenerEventListener --> FinancialDataWriteService
```

**设计决策：**
- **mixture 仅账户域 Plaid API**：`auth_info` KMS 加密落库；open-listener poll 时**同密钥查库解密**，不经 Dubbo
- **Webhook 与 Redis pub 分离**：Webhook 在 open-listener 内直接同步；授权/用户刷新仍走 `publishStartListener` → Redis poll
- **财务拉取在 open-listener**：Webhook handler 与 `poll` 共用 `PlaidApiClient` + EventMapper，按 webhook 类型路由 API
- **Item 级 Redis 锁**：open-listener poll 对 `platform_connection_id` 加锁，同 Item 多账户并发 poll 去重
- **游标存储在 `sync_state`**：poll 结束后经 `FINANCIAL_SYNC_STATE_UPDATED` Event 回写 mixture

**open-listener `PlaidAdapter` 关键接口契约：**

```pseudocode
interface PlaidAdapter implements PlatformAdapter:
    method poll(accountId):
        // 1. ctx = pollContextLoader.load(accountId)  // 查库 + KMS
        // 2. item 级 Redis 锁；失败则跳过（另一 poll 进行中）
        // 3. 按 ctx.webhookType/Code 或 INITIAL_SYNC 路由 Plaid API 列表
        // 4. eventMapper.map* → ONS 发布
        // 5. 发布 FINANCIAL_SYNC_STATE_UPDATED + FINANCIAL_SYNC_COMPLETE

    method handleWebhook(payload, headers):
        // WebhookController：JWT 验签 + L1 幂等 → HTTP 200
        // 本方法在异步线程池执行，不经 Redis pub / mixture Dubbo
        // 1. ctx = pollContextLoader.loadByItemId(item_id, webhookType, webhookCode)
        // 2. Item 级 Redis 锁
        // 3. 按 webhook 路由调 PlaidApiClient
        // 4. eventMapper → ONS（FINANCIAL_* + SYNC_STATE_UPDATED + SYNC_COMPLETE）

    method getSupportedSyncModes():
        return [POLL, WEBHOOK]
```

### 4.4. 关键逻辑与伪代码

#### 4.4.1 Webhook → Plaid API 二次拉取

> **完整路由表、INITIAL_SYNC / MANUAL_REFRESH 范围、增量处理要点** → [plaid-integration.md](./plaid-integration.md) §2.4、§3。

```
原则：Webhook 仅是信号；业务数据一律经 open-listener **二次调 Plaid API**（Webhook 路径**不经 Redis pub**）。

1. Webhook 验签 + 幂等 → HTTP 200 → 异步 `PlaidWebhookHandler.handleWebhook`
2. handler：查库 `item_id` → Connection → KMS 解密 → Item 锁 → 按 `webhook_type`/`code` 调 Plaid API（§4.4.2 重试）
3. `PlaidFinancialEventMapper` → ONS 明细 Event → `FinancialDataWriteService` 落库
4. 发布 `FINANCIAL_SYNC_STATE_UPDATED` + `FINANCIAL_SYNC_COMPLETE`

**对比 Redis 路径：** 授权 `INITIAL_SYNC` / 用户 `MANUAL_REFRESH` 仍经 `publishStartListener` → `ListenerService.poll`，后半段与 handler 共用 `PlaidApiClient` + EventMapper。
```

#### 4.4.2 Plaid API 退避重试与 Item 锁（open-listener 侧）

> 财务 API 重试在 **open-listener `PlaidApiClient`** 执行；Webhook HTTP 已对 Plaid 返回 200。  
> **Item 级锁：** Key `plaid:poll:lock:{platform_connection_id}`，持锁期间同 Item 其他 poll 跳过或排队。

```
算法：PlaidApiRetryExecutor

可重试条件（任一命中即重试）：
  - Plaid 返回 error_code = RATE_LIMIT_EXCEEDED
  - HTTP 429 / 500 / 502 / 503 / 504
  - 网络超时（connect/read timeout）
  - Dubbo 不触发重试（同步任务内部重试）

不可重试（立即失败并更新 Item 状态）：
  - INVALID_ACCESS_TOKEN / ITEM_LOGIN_REQUIRED → Item DISCONNECTED，引导用户重授权
  - ITEM_NOT_FOUND / INVALID_INPUT → 记录错误，告警

退避参数：
  - 策略：指数退避 + 抖动（full jitter）
  - 基础间隔：1s
  - 最大重试次数：5（即最多 6 次调用）
  - 间隔序列：1s → 2s → 4s → 8s → 16s（上限 30s）
  - 若响应含 Retry-After 或 Plaid X-RateLimit-Reset → 取 max(计算退避, 头部等待时间)

单 Item 串行：
  - Connection 级 Redis 分布式锁，同一 `platform_connection_id` 同步任务串行，避免游标竞争

重试耗尽后：
  - 将任务写入延迟队列（ONS），5 分钟后补偿重试 1 次
  - 记录指标 plaid_sync_retry_exhausted_total
  - 不抛异常到 open-listener（Dubbo 已返回 accepted）

伪代码：
  for attempt in 0..MAX_RETRY:
      try:
          return plaidClient.call(api, accessToken)
      catch RetryableException e:
          if attempt == MAX_RETRY: enqueueDelayedRetry(); throw
          sleep(backoffWithJitter(attempt, e.retryAfterHeader))
```

#### 4.4.3 净资产计算（延后）

> **本期不实现** `NetWorthCalculator` / `owner_net_worth_snapshot`。公式保留在 §9 未来增强，待快照功能启动时再落库。

### 4.5. 技术挑战与设计考量

| 技术方面 | 设计决策 | 理由 |
|---------|---------|------|
| Webhook 验签 | Plaid JWT（ES256）+ JWK 缓存 | Plaid 官方推荐，优于简单 HMAC |
| 快速响应 | Webhook HTTP 立即 200；Plaid API 在 open-listener 异步线程执行 | Plaid 要求 < 3s |
| 幂等 | open-listener: requestId Redis 24h；mixture: UK(platform, platform_transaction_id) | 双层去重 |
| Plaid API 重试 | open-listener `PlaidApiRetryExecutor` 指数退避，最多 5 次；耗尽后 ONS 延迟补偿 | 超时/限频不丢数据 |
| 聚合读 | **本期不做** `owner_net_worth_snapshot`；明细直读 Write Layer | 降低本期范围；仪表盘延后 |
| Token 安全 | KMS 加密 `auth_info`；open-listener/mixture 同密钥进程内解密；禁止 Dubbo/ONS/日志明文 | 合规要求 |
| 与 SnapTrade 并存 | 账户复用 `owner_position_account`，`platform` + `account_type` 分流 | UK(`owner_id`,`platform`,`platform_account_id`)，互不覆盖 |

---

## 5. 非功能需求

### 5.1. 核心 NFR

**安全性：**
* `auth_info` KMS 加密存储；禁止出现在 MQ、日志；open-listener poll 时**查库解密**，`accessToken` 仅进程内调 Plaid API，禁止缓存或写入 ONS
* open-listener 不持久化 token；Webhook 验签后进程内查库拉 API，**不发 Redis pub**
* 用户撤销授权后 24h 内调用 `/item/remove` 并清理本地数据

**性能与可扩展性：**
* `/financial/records` 分页查询 P99 ≤ 500ms（本期无聚合快照）
* Webhook handler 与 Redis `poll` 均在 open-listener 线程池异步执行；`publishStartListener` 非阻塞
* 1 万用户 × 日均 3 webhook ≈ 3 万次/天 Plaid API，分散 24h 不触发限流

**可观测性：**
* 指标：`plaid_webhook_received_total`、`plaid_sync_success_total`、`plaid_sync_duration_ms`、`plaid_item_error_total`
* 链路：open-listener webhook → mixture sync 全链路 traceId 透传（requestId）

### 5.2. 运维与可观测性

* Plaid Dashboard 全局 webhook URL 配置为 open-listener 独立域名（如 `https://listener-{env}.example.com/api/v1/webhook/plaid`）
* mixture 创建 Link Token 时 `webhook` 参数同步写入同一 open-listener URL
* sandbox / production 使用不同 open-listener 域名或路径前缀，webhook `environment` 字段校验防止串环境
* opensocial **不参与** Webhook 路由，无需配置 Plaid 回调
* ITEM:ERROR 超 24h 未恢复触发告警

---

## 6. 实施计划

| 阶段 | 范围 | 关键产出 | 依赖 | 详细任务 |
|------|------|---------|------|---------|
| 1 | mixture 数据层 + Plaid 客户端 | DO/Builder、`PlaidApiClient`（账户域）、`PlaidAdapter` | Plaid sandbox | [phase-1](./plan/phase-1-data-plaid-client.md) |
| 2 | mixture Dubbo（Link + Query） | poll 上下文、查询 Dubbo、`FinancialDataWriteService`、ONS Listener | 阶段 1 | [phase-2](./plan/phase-2-dubbo-sync-query.md) |
| 3 | open-listener poll + Webhook | 验签、`PlaidAdapter.poll`、ONS Event | 阶段 2 | [phase-3](./plan/phase-3-open-listener-webhook.md) |
| 4 | 用户手填 + Write Layer | MANUAL 写权限、opensocial 路由 | 阶段 2 | [phase-4](./plan/phase-4-manual-http-gateway.md) |
| 5 | 定期支出 F-8（P1） | recurring poll + Dubbo | 阶段 2–3、add-on | [phase-5](./plan/phase-5-recurring-p1.md) |

**跨阶段验收卡点：**

- 阶段 1–3：sandbox 完成 connect → authorization → INITIAL_SYNC poll → Webhook 增量落库
- 阶段 4：无 Plaid 用户可手填账户/负债/持仓并完成明细查询（无聚合快照）
- 阶段 5：Recurring add-on 开通后定期流同步与手填并存

---

## 7. 验收标准

### 7.0 AC 速查

| AC | 功能 | 优先级 | 一句话 |
|----|------|--------|--------|
| AC-1.1 / 1.2 | F-1 授权 | P0 | 成功授权 + 幂等 upsert |
| AC-2.1–2.3 | F-2 Webhook | P0 | 验签通过/拒绝 + 幂等 |
| AC-3.1–3.3 | F-3 同步 | P0 | 交易增量 + 持仓 + Item 断开 |
| AC-4.1 | F-4 快照 | **延后** | — |
| AC-5.1 | F-5 快照查询 | **延后** | — |
| AC-5.2 | F-5 明细钻取 | P0 | accounts + `/financial/records` |
| AC-6.1–6.5 | F-6 手填 | P0 | preferences + 手填计入 + MANUAL 账户唯一 + 拒绝改 Plaid |
| AC-8.1–8.3 | F-8 定期流 | P1 | Plaid 同步 + 即将扣款 + 手填 |
| AC-9.1–9.2 | F-9 主动 sync | P1 | 刷新余额 + 5min 限流 |

### 7.1 业务验收标准

> HTTP 路径以 [api.md](./api.md) 为准（推荐 `/financial/*`，legacy `/v2/positions/*` 等价）。手填示例 → [api.md](./api.md) §4.5。

| AC | 功能 | 优先级 | 触发 / 预期（摘要） | 验证 |
|----|------|--------|-------------------|------|
| AC-1.1 | F-1 授权成功 | P0 | Link → authorization → Connection/Account 落库 → INITIAL_SYNC poll | 集成测试 + DB |
| AC-1.2 | F-1 幂等 | P0 | 重复 authorization → UK upsert Connection | Item 数量断言 |
| AC-2.1 | F-2 验签通过 | P0 | 有效 JWT webhook → 200 + 异步 poll | mock 计数 |
| AC-2.2 | F-2 验签失败 | P0 | 无效 JWT → 401，不调 mixture | 集成测试 |
| AC-2.3 | F-2 幂等 | P0 | 同 requestId 重复 → poll/落库一次 | 条数断言 |
| AC-3.1 | F-3 交易增量 | P0 | SYNC_UPDATES_AVAILABLE → added/modified/removed | 对比 sandbox |
| AC-3.2 | F-3 持仓 | P0 | HOLDINGS_DEFAULT_UPDATE → asset 更新 | 集成测试 |
| AC-3.3 | F-3 Item 断开 | P0 | ITEM:ERROR → DISCONNECTED | DB 状态 |
| AC-5.2 | F-5 明细钻取 | P0 | 账户列表 + `/financial/records` 持仓 | HTTP 测试 |
| AC-6.1 | F-6 税务档案 | P0 | `/agents/preferences` CFP 字段读写 | 集成测试 |
| AC-6.2 | F-6 手填 other 资产 | P0 | 建 MANUAL `type=other` 容器 + `OTHER_ASSET` 写入 | DB + HTTP |
| AC-6.3 | F-6 手填负债 | P0 | LIABILITY 写入可读 | DB + HTTP |
| AC-6.4 | F-6 拒绝改 Plaid | P0 | 改 PLAID 数据 → FORBIDDEN | HTTP + DB 不变 |
| AC-6.5 | F-6 MANUAL 唯一 | P0 | 同 type+account_type → 同一 accountId | count 断言 |
| AC-8.1–8.3 | F-8 定期流 | P1 | Plaid 同步 + 查询 + 手填 | sandbox + DB |
| AC-9.1–9.2 | F-9 主动 sync | P1 | sync 刷新 + 5min 限流 | 集成 + Redis |

**延后（本期不做）：** F-4 净资产快照、`getSnapshot` / `getNetWorthHistory`（见 §9）。

### 7.2 非功能验收标准

| 指标 | 标准值 | 验证方式 |
|------|--------|---------|
| `/financial/records` P99 | ≤ 500ms | 压测 100 并发 |
| webhook HTTP 响应 | ≤ 1s | open-listener 指标 |
| publishStartListener RT | ≤ 50ms | Redis + 日志 |
| 同步成功率（24h） | ≥ 99% | 排除 ITEM:ERROR |

### 7.3 设计约束

> 架构 / API / 数据模型 / 性能约束原文见 **§1.5**、**§5**、[api.md](./api.md)、[data-model.md](./data-model.md)。以下为**验收时需额外核对**的条目：

| 类别 | 验收约束 |
|------|---------|
| API 边界 | 禁止平行新建按表路径；明细统一 [api.md](./api.md) `/financial/records` #7–11 |
| 写权限 | opensocial 增删改仅 `platform=MANUAL`；Plaid 等三方数据只读，非 MANUAL 写返回 `FORBIDDEN`（[api.md](./api.md) §3） |
| 职责边界 | opensocial **不写落库**；open-listener **只读** Connection/Account、**不写**业务表；`auth_info` 在 mixture（写）与 open-listener（poll 读）进程内 KMS 解密 |
| 数据完整性 | `UK(platform, platform_*_id)` 幂等 |
| 性能 | `/financial/records` P99 ≤ 500ms；Webhook 响应 < 1s；分页 limit ≤ 100 |

### 7.4 验收标准汇总

| 功能 | 优先级 | AC 数 | 状态 |
|------|--------|------|------|
| F-1 Plaid Link | P0 | 2 | 本期 |
| F-2 Webhook | P0 | 3 | 本期 |
| F-3 增量同步 | P0 | 3 | 本期 |
| F-4 财务快照 | — | — | **延后** |
| F-5 财务查询 | P0 | 1 | 本期（仅明细钻取） |
| F-6 用户补充 | P0 | 5 | 本期 |
| F-8 定期支出 | P1 | 3 | 本期 |
| F-9 按需同步 | P1 | 2 | 本期 |
| **合计** | — | **17** | — |

---

## 8. 测试范围

> 详细场景映射与执行报告见同目录 `test-strategy.md`（开发阶段产出）。本节定义**测什么、不测什么、如何分层验证**，并与 [§7 验收标准](#7-验收标准) 一一对应。

### 8.0 被测边界

| 类别 | 范围 |
|------|------|
| **本期纳入** | F-1 授权、F-2 Webhook、F-3 增量同步、F-5 明细查询、F-6 手填、F-8 定期流（P1）、F-9 主动 sync（P1）；三服务职责边界（opensocial / mixture / open-listener） |
| **本期排除** | F-4 净资产快照、`getSnapshot` / `getNetWorthHistory`、F-10 Identity/Income、F-11 KYC、定时全量 sync、`reconcileSync` 补偿（见 §1.7，单独排期） |
| **测试模块** | `mixture-test`（主）；open-listener 独立仓库自建测试模块；opensocial 网关层 HTTP 契约测试 |

### 8.1 L1 逻辑单元测试

> Mock 允许：Plaid API、ONS、Redis。目标：验证单类/单方法逻辑，不依赖真实基础设施。

| 服务 | 被测组件 | 场景 |
|------|---------|------|
| **mixture** | `PlaidAdapter`（账户域） | connect 参数组装（webhook URL、products）；authorization UK upsert；KMS 加密 `auth_info`；`publishStartListener` 按账户触发 |
| **mixture** | `FinancialDataWriteService` | `platform=MANUAL` 写通过；`platform=PLAID` 用户写 → `FORBIDDEN`；UK(`platform`,`platform_*_id`) 幂等 upsert；`markBankTransactionDeleted` 仅 PLAID ONS 路径 |
| **mixture** | `OpenListenerEventListener` | 各 `Financial*Event` 类型路由至正确 `save*` 方法；未知 eventType 忽略/告警 |
| **mixture** | `BrokersServiceImpl` | `syncPositionData` → `BrokerSyncWindow` 限流命中/未命中；`MANUAL_REFRESH` 模式参数 |
| **open-listener** | `PlaidWebhookValidator` | 有效 JWT 通过；过期/篡改/错误 kid → 拒绝 |
| **open-listener** | `PlaidFinancialEventMapper` | Plaid 响应 → Event 字段与 [financial-event-model.md](./financial-event-model.md) 对齐；`added`/`modified`/`removed` 分流 |
| **open-listener** | `PlaidPollContextLoader` | Connection `status≠0` 跳过；`accountIdMap` 组装；KMS 解密失败抛错 |
| **open-listener** | `PlaidApiRetryExecutor` | `RATE_LIMIT_EXCEEDED` 指数退避；`INVALID_ACCESS_TOKEN` 不重试；耗尽后延迟队列 |
| **opensocial** | `FinancialDetailRouter` | `type` → 正确 Dubbo 服务路由；非法 `type` / Schema 校验失败 |

### 8.2 L2 集成真实测试

> **禁止 Mock 数据库**；使用 Plaid Sandbox + 真实 OTS / Redis / ONS 测试环境。

#### 8.2.1 mixture 集成

| # | 场景 | 触发 | 验证 | 对应 AC |
|---|------|------|------|---------|
| IT-1 | 授权全链路 | Sandbox Link → authorization | Connection + Account 落库；每账户触发 `INITIAL_SYNC`；`auth_info` 无明文 | AC-1.1 |
| IT-2 | 授权幂等 | 重复 authorization 同 `public_token` | Connection 数量不变；Account UK upsert | AC-1.2 |
| IT-3 | ONS 消费写库 | 注入 `BankTransactionEvent` / `HoldingEvent` 等 | Write Layer 表条数与字段正确；重复 Event → UK 不重复 | AC-3.1, AC-3.2 |
| IT-4 | Item 断开 | 注入 `ITEM:ERROR` 或 Sandbox 模拟 | Connection `status=DISCONNECTED` | AC-3.3 |
| IT-5 | 手填 other 资产 | Dubbo `saveAccount` + `saveOtherAsset`（MANUAL） | `owner_other_asset` 可读 | AC-6.2 |
| IT-6 | 手填负债 | `saveLiability`（MANUAL） | `owner_liability` 可读 | AC-6.3 |
| IT-7 | 拒绝改 Plaid | 对 PLAID 记录发起 Dubbo 写/删 | 返回 `FORBIDDEN`；DB 无变更 | AC-6.4 |
| IT-8 | MANUAL 账户唯一 | 同 `type`+`account_type` 建两次 | 返回同一 `accountId` | AC-6.5 |
| IT-9 | 主动 sync | `syncPositionData` | Redis pub 触发；`balance_source=MANUAL_REFRESH` | AC-9.1 |
| IT-10 | sync 限流 | 5min 内重复 sync | 第二次命中 `BrokerSyncWindow` 缓存/拒绝 | AC-9.2 |

#### 8.2.2 open-listener 集成

| # | 场景 | 触发 | 验证 | 对应 AC |
|---|------|------|------|---------|
| IT-11 | Webhook 验签通过 | Sandbox 推送有效 JWT | HTTP 200；异步拉 Plaid API；ONS 发布计数 +1 | AC-2.1 |
| IT-12 | Webhook 验签失败 | 无效 JWT | HTTP 401；无 ONS、无 Plaid API 调用 | AC-2.2 |
| IT-13 | Webhook 幂等 | 同 `requestId` 重复 POST | poll/落库仅一次 | AC-2.3 |
| IT-14 | 交易增量 | `SYNC_UPDATES_AVAILABLE` webhook | `added`/`modified`/`removed` 与 Sandbox 一致 | AC-3.1 |
| IT-15 | 持仓更新 | `HOLDINGS_DEFAULT_UPDATE` | `owner_position_asset` 更新 | AC-3.2 |
| IT-16 | INITIAL_SYNC poll | Redis `publishStartListener` | transactions + holdings + liabilities 全量落库 | AC-1.1 |
| IT-17 | Webhook 不经 Redis | 仅 Webhook 触发 | Redis channel 无 `START` 消息 | 架构约束 |
| IT-18 | 定期流（P1） | Recurring add-on 开通后 poll | `owner_recurring_stream` 同步 | AC-8.1 |

#### 8.2.3 opensocial HTTP 集成

| # | 场景 | 接口 | 验证 | 对应 AC |
|---|------|------|------|---------|
| IT-19 | 账户列表 | `GET /financial/accounts` | PLAID + MANUAL 账户均返回 | AC-5.2 |
| IT-20 | 明细钻取 | `GET /financial/records?type=*` | 各 `type` 分页、过滤正确 | AC-5.2 |
| IT-21 | 手填写入 | `POST /financial/records` | Schema 校验 + Dubbo 转发落库 | AC-6.2, AC-6.3 |
| IT-22 | 规划档案 | `GET/PUT /agents/preferences` | CFP 字段读写 | AC-6.1 |
| IT-23 | 拒绝改 Plaid | `PUT/DELETE` Plaid 记录 | HTTP 403 `FORBIDDEN` | AC-6.4 |
| IT-24 | 定期流查询（P1） | `GET /financial/records?type=RECURRING_STREAM` | 即将扣款筛选 | AC-8.2, AC-8.3 |

### 8.3 L4 性能测试

> 使用 **k6**；脚本存放 `mixture-test/src/test/resources/perf/`。阈值对齐 [§7.2](#72-非功能验收标准) 与项目硬性指标。

| 场景 | VUs | 持续时间 | 被测接口 | 阈值 |
|------|-----|---------|---------|------|
| smoke | 5 | 30s | `GET /financial/records` | 错误率 < 1% |
| load | 50 | 2m | `GET /financial/records` + `GET /financial/accounts` | P95 < 300ms；P99 ≤ 500ms |
| stress | 10→200→0 | 2m | 同上 | 错误率 < 1% |
| spike | 0→100 (10s) | 50s | 同上 | 无雪崩 |
| webhook | 20 | 1m | `POST /api/v1/webhook/plaid`（mock payload） | HTTP 响应 ≤ 1s |

**open-listener 专项：**

| 指标 | 标准值 | 说明 |
|------|--------|------|
| Webhook HTTP P99 | ≤ 1s | 验签 + 入队，不含 Plaid API 耗时 |
| `publishStartListener` RT | ≤ 50ms | Redis pub 非阻塞 |
| 同步成功率（24h 滚动） | ≥ 99% | 排除 ITEM:ERROR；对接 `plaid_sync_success_total` |

### 8.4 AC 与测试用例映射

> 每条 AC 给出：**验收要点**、**前置条件**、**测试步骤**、**通过判定**、**用例 ID**。L2 编号见 [§8.2](#82-l2-集成真实测试)。

#### 8.4.0 速查总表

| AC | 功能 | P | L1 | L2 | L4 | 必测阶段 |
|----|------|---|----|----|-----|---------|
| AC-1.1 | F-1 授权成功 | P0 | `PlaidAdapterTest` | IT-1, IT-16 | — | 1–3 |
| AC-1.2 | F-1 幂等 | P0 | `PlaidAdapterTest` | IT-2 | — | 1–3 |
| AC-2.1 | F-2 验签通过 | P0 | `PlaidWebhookValidatorTest` | IT-11 | PT-webhook | 3 |
| AC-2.2 | F-2 验签失败 | P0 | `PlaidWebhookValidatorTest` | IT-12 | — | 3 |
| AC-2.3 | F-2 幂等 | P0 | — | IT-13 | — | 3 |
| AC-3.1 | F-3 交易增量 | P0 | `PlaidFinancialEventMapperTest` | IT-3, IT-14 | — | 2–3 |
| AC-3.2 | F-3 持仓 | P0 | `PlaidFinancialEventMapperTest` | IT-3, IT-15 | — | 2–3 |
| AC-3.3 | F-3 Item 断开 | P0 | — | IT-4 | — | 2–3 |
| AC-5.2 | F-5 明细钻取 | P0 | `FinancialDetailRouterTest` | IT-19, IT-20 | PT-load/spike | 4 |
| AC-6.1 | F-6 税务档案 | P0 | — | IT-22 | — | 4 |
| AC-6.2 | F-6 手填余额 | P0 | `FinancialDataWriteServiceTest` | IT-5, IT-21 | — | 4 |
| AC-6.3 | F-6 手填负债 | P0 | `FinancialDataWriteServiceTest` | IT-6, IT-21 | — | 4 |
| AC-6.4 | F-6 拒绝改 Plaid | P0 | `FinancialDataWriteServiceTest` | IT-7, IT-23 | — | 4 |
| AC-6.5 | F-6 MANUAL 唯一 | P0 | `FinancialDataWriteServiceTest` | IT-8 | — | 4 |
| AC-8.1 | F-8 Plaid 同步 | P1 | `PlaidFinancialEventMapperTest` | IT-18 | — | 5 |
| AC-8.2 | F-8 即将扣款查询 | P1 | — | IT-24 | — | 5 |
| AC-8.3 | F-8 手填定期流 | P1 | `FinancialDataWriteServiceTest` | IT-24 | — | 5 |
| AC-9.1 | F-9 刷新余额 | P1 | `BrokersServiceImplTest` | IT-9 | — | 3–4 |
| AC-9.2 | F-9 5min 限流 | P1 | `BrokersServiceImplTest` | IT-10 | — | 3–4 |

---

#### 8.4.1 F-1 Plaid Link 授权（AC-1.1 / AC-1.2）

**AC-1.1 授权成功**

| 项 | 内容 |
|----|------|
| 验收要点 | Link → authorization 后 Connection/Account 落库，每账户触发 `INITIAL_SYNC` 全量 poll |
| 前置条件 | Plaid Sandbox 可用；测试用户无同 Institution 活跃 Connection |
| 测试步骤 | ① `GET /financial/connections/plaid/connect` 取 `link_token` → ② Sandbox Link 完成授权 → ③ `POST .../authorization` 提交 `public_token` → ④ 等待 Redis poll + ONS 消费完成 |
| 通过判定 | `owner_financial_connection` 新增 1 条（`platform=PLAID`，`status=0`）；`owner_position_account` 条数 = Sandbox `accounts/get` 返回数；`auth_info` 无明文 token；Redis channel 收到 N 次 `START`（N=账户数）；`owner_bank_transaction` / `owner_position_asset` 有数据；日志/metrics 无 `INITIAL_SYNC` 失败 |
| L1 | `PlaidAdapterTest#connect_includesWebhookUrlAndProducts`；`#authorization_encryptsAuthInfo`；`#authorization_publishesStartPerAccount` |
| L2 | IT-1（HTTP 全链路）、IT-16（poll 范围：transactions + holdings + liabilities） |

**AC-1.2 授权幂等**

| 项 | 内容 |
|----|------|
| 验收要点 | 重复 authorization（同 `public_token` 或同 Institution 重连）→ UK upsert，不重复建 Item |
| 前置条件 | AC-1.1 已通过，记录 `connectionId`、Connection 条数 |
| 测试步骤 | ① 用同一 `public_token` 再次 `POST .../authorization` → ② 查询 Connection 列表与 Account 列表 |
| 通过判定 | `owner_financial_connection` 条数不变；`platform_connection_id`（item_id）不变；Account UK(`owner_id`,`platform`,`platform_account_id`) 不重复；`publishStartListener` 不重复触发全量（或幂等跳过） |
| L1 | `PlaidAdapterTest#authorization_upsertsExistingConnection` |
| L2 | IT-2 |

---

#### 8.4.2 F-2 Webhook 接入（AC-2.1 / AC-2.2 / AC-2.3）

**AC-2.1 验签通过**

| 项 | 内容 |
|----|------|
| 验收要点 | 有效 JWT webhook → HTTP 200，异步拉 Plaid API 并发布 ONS |
| 前置条件 | AC-1.1 已完成；open-listener 配置 Plaid webhook 验签公钥；Sandbox 可推送或本地构造有效 JWT |
| 测试步骤 | ① Sandbox 触发 `SYNC_UPDATES_AVAILABLE`（或 POST 带有效 JWT 的 mock payload）→ ② 记录 HTTP 响应时间 → ③ 等待异步线程完成 → ④ 检查 ONS 与 DB |
| 通过判定 | HTTP 200 且响应 ≤ 1s；`plaid_webhook_received_total` +1；异步线程调用 Plaid API（mock/spy 计数 ≥ 1）；ONS 发布 `Financial*Event`；**Redis `START` channel 无新消息**（架构约束，IT-17 同测） |
| L1 | `PlaidWebhookValidatorTest#validJwt_passes` |
| L2 | IT-11 |
| L4 | PT-webhook：20 VU × 1min，P99 ≤ 1s |

**AC-2.2 验签失败**

| 项 | 内容 |
|----|------|
| 验收要点 | 无效/过期/篡改 JWT → 401，不调用 Plaid API、不发布 ONS、不写库 |
| 测试步骤 | ① POST webhook，JWT 签名错误 / `exp` 过期 / `kid` 不存在 → ② 监控 Plaid API 与 ONS |
| 通过判定 | HTTP 401；Plaid API 调用次数 = 0；ONS 消息数 = 0；DB 条数不变 |
| L1 | `PlaidWebhookValidatorTest#invalidJwt_rejects`；`#expiredJwt_rejects` |
| L2 | IT-12 |

**AC-2.3 Webhook 幂等**

| 项 | 内容 |
|----|------|
| 验收要点 | 同 `requestId`（Plaid `webhook_id`）重复投递 → 异步处理与落库仅一次 |
| 前置条件 | 有效 JWT；记录处理前 `owner_bank_transaction` 条数 |
| 测试步骤 | ① 发送 webhook（记录 `webhook_id`）→ ② 立即用相同 body + 相同 `webhook_id` 再 POST 一次 → ③ 等待异步完成 |
| 通过判定 | 第二次 HTTP 仍 200（幂等放行）；Plaid API 二次拉取仅 1 次（或第二次被 Redis dedup 拦截）；落库条数增量与单次 webhook 一致；Redis key `plaid:webhook:dedup:{requestId}` TTL 24h 存在 |
| L2 | IT-13 |

---

#### 8.4.3 F-3 增量数据同步（AC-3.1 / AC-3.2 / AC-3.3）

**AC-3.1 交易增量**

| 项 | 内容 |
|----|------|
| 验收要点 | `TRANSACTIONS` + `SYNC_UPDATES_AVAILABLE` → `added` / `modified` / `removed` 正确落库 |
| 前置条件 | 已授权 depository 账户；`sync_state.transactions_cursor` 已初始化 |
| 测试步骤 | ① Sandbox 新增/修改/删除测试交易（或 replay 已知 webhook）→ ② Webhook 触发 → ③ 对比 Plaid `/transactions/sync` 与 DB |
| 通过判定 | `added` → `owner_bank_transaction` 新增，UK(`platform`,`platform_transaction_id`) 不重复；`modified` → 同 UK 行 `amount`/`name`/`date` 更新；`removed` → `status=DELETED` 或物理删除（与 Event 契约一致）；`sync_state` 游标前进 |
| L1 | `PlaidFinancialEventMapperTest#mapAddedModifiedRemoved`；`OpenListenerEventListenerTest#routesBankTransactionEvent` |
| L2 | IT-3（ONS 注入）、IT-14（Webhook 全链路） |

**AC-3.2 持仓更新**

| 项 | 内容 |
|----|------|
| 验收要点 | `HOLDINGS` + `HOLDINGS_DEFAULT_UPDATE` → `owner_position_asset` 更新 |
| 前置条件 | 已授权 investment 账户 |
| 测试步骤 | ① 触发 `HOLDINGS_DEFAULT_UPDATE` webhook → ② `GET /financial/records?type=POSITION_ASSET` |
| 通过判定 | `owner_position_asset` 行数/数量与 Plaid `/investments/holdings/get` 一致；`platform=PLAID`；`quantity`、`cost_basis` 等字段映射正确（见 [plaid-integration.md](./plaid-integration.md)） |
| L1 | `PlaidFinancialEventMapperTest#mapHoldings` |
| L2 | IT-3、IT-15 |

**AC-3.3 Item 断开**

| 项 | 内容 |
|----|------|
| 验收要点 | `ITEM` + `ERROR`（或 `ITEM_LOGIN_REQUIRED`）→ Connection `DISCONNECTED` |
| 测试步骤 | ① Sandbox 模拟 Item 错误 / 注入 `ITEM:ERROR` webhook → ② 查 Connection 状态 |
| 通过判定 | `owner_financial_connection.status` = DISCONNECTED（或等价枚举）；后续 poll 跳过（`PlaidPollContextLoader` 见 L1）；用户侧重连引导字段可用 |
| L2 | IT-4 |

---

#### 8.4.4 F-5 财务明细查询（AC-5.2）

**AC-5.2 明细钻取**

| 项 | 内容 |
|----|------|
| 验收要点 | 账户列表 + `/financial/records` 六类明细可读；PLAID 与 MANUAL 数据均返回 |
| 前置条件 | 测试用户同时有 PLAID 授权账户（AC-1.1）与 MANUAL 手填账户（AC-6.2） |
| 测试步骤 | ① `GET /financial/accounts` → ② 对每种 `type` 调用 `GET /financial/records?type={TYPE}&payload={...}`：`ACCOUNT_BALANCE`、`OTHER_ASSET`、`BANK_TRANSACTION`、`POSITION_ASSET`、`POSITION_ORDER`、`LIABILITY`、`RECURRING_STREAM`（P1）→ ③ 测分页 `limit=50`、过滤 `accountId` |
| 通过判定 | 账户列表含 `platform` 字段区分 PLAID/MANUAL；各 `type` 返回 `code=0`，`payload` 为合法 JSON 数组；条数与 DB 一致；`limit` > 100 返回 400；只读接口不修改 DB |
| L1 | `FinancialDetailRouterTest#routeEachType`；`#invalidType_returns400` |
| L2 | IT-19（账户）、IT-20（六类明细 + 分页） |
| L4 | PT-load/spike：`GET /financial/records` P95 < 300ms，P99 ≤ 500ms |

---

#### 8.4.5 F-6 用户补充数据（AC-6.1 – AC-6.5）

**AC-6.1 税务档案（preferences）**

| 项 | 内容 |
|----|------|
| 验收要点 | `/agents/preferences` CFP 相关字段可读写（如 `filingStatus`、`stateOfResidence`、`estimatedAnnualIncome` 等，以 [api.md](./api.md) §5.2 为准） |
| 测试步骤 | ① `GET /agents/preferences` 读初始值 → ② `POST /agents/preferences` 写入 CFP 字段 → ③ 再次 GET 校验 |
| 通过判定 | 写入字段持久化；GET 返回值与 POST 一致；不影响 Plaid Connection 状态 |
| L2 | IT-22 |

**AC-6.2 手填账户余额**

| 项 | 内容 |
|----|------|
| 验收要点 | 建 MANUAL `type=other` 容器 + `OTHER_ASSET` 写入 → `owner_other_asset` 新增明细 |
| 测试步骤 | ① `POST /financial/accounts`（`type=other`）→ ② `POST /financial/records`，`type=OTHER_ASSET`，`payload` 含 `accountId`、`assetCategory=REAL_ESTATE`、`name`、`estimatedValue` → ③ GET 列表与单条 |
| 通过判定 | 容器 `platform=MANUAL`，`type=other`，`account_type=other`；子表 `asset_category=REAL_ESTATE`，`estimated_value` = 写入值 |
| L1 | `FinancialDataWriteServiceTest#saveOtherAsset_manual_ok` |
| L2 | IT-5（Dubbo 直调）、IT-21（HTTP 全链路） |

**AC-6.3 手填负债**

| 项 | 内容 |
|----|------|
| 验收要点 | `LIABILITY` 写入后可读；每账户最多 1 条负债 |
| 测试步骤 | ① 建 MANUAL `type=credit` 账户 → ② `POST /financial/records`，`type=LIABILITY` → ③ `GET ...?type=LIABILITY` |
| 通过判定 | `owner_liability` 新增 1 条，PK=`account_id`；重复 POST 同账户 → upsert 不新增行；字段 `minimum_payment`、`apr` 等映射正确 |
| L1 | `FinancialDataWriteServiceTest#saveLiability_manual_ok` |
| L2 | IT-6、IT-21 |

**AC-6.4 拒绝修改 Plaid 数据**

| 项 | 内容 |
|----|------|
| 验收要点 | 对 `platform=PLAID` 的记录执行 PUT/DELETE → `FORBIDDEN`（HTTP 403），DB 不变 |
| 前置条件 | 存在 PLAID 同步写入的流水/持仓/账户 |
| 测试步骤 | ① 取一条 PLAID `BANK_TRANSACTION` id → ② `PUT /financial/records/{id}` 修改 amount → ③ `DELETE /financial/records/{id}` → ④ Dubbo 层同样测 `save*` / `delete*` |
| 通过判定 | HTTP 403 + `code=FORBIDDEN`；Dubbo 抛业务异常；DB 对应行字段不变；仅 ONS `Financial*Event` 路径可写 PLAID 数据 |
| L1 | `FinancialDataWriteServiceTest#writePlaid_forbidden` |
| L2 | IT-7（Dubbo）、IT-23（HTTP） |

**AC-6.5 MANUAL 账户唯一**

| 项 | 内容 |
|----|------|
| 验收要点 | 同 `(type, account_type)` 重复创建 → 返回同一 `accountId` |
| 测试步骤 | ① `POST /financial/accounts`，`type=other` → 记录 `accountId` → ② 相同参数再 POST 一次 |
| 通过判定 | 两次响应 `accountId` 相同；`owner_position_account` 该组合仅 1 行（`status=0`）；二级索引 `index_position_account_by_platform_type_account_type_v1` 不重复 |
| L1 | `FinancialDataWriteServiceTest#manualAccount_uniquePerTypeSubtype` |
| L2 | IT-8 |

---

#### 8.4.6 F-8 定期支出（AC-8.1 / AC-8.2 / AC-8.3，P1）

**AC-8.1 Plaid 定期流同步**

| 项 | 内容 |
|----|------|
| 验收要点 | Recurring add-on 开通后，`RECURRING_TRANSACTIONS_UPDATE` → `owner_recurring_stream` 落库 |
| 前置条件 | Plaid Dashboard 已开通 Recurring Transactions add-on |
| 测试步骤 | ① 触发 recurring webhook 或 INITIAL_SYNC poll 含 `/transactions/recurring/get` → ② 查 DB |
| 通过判定 | `owner_recurring_stream` 有 `platform=PLAID` 记录；UK(`platform`,`platform_stream_id`) 幂等；`frequency`、`average_amount`、`last_date` 映射正确 |
| L1 | `PlaidFinancialEventMapperTest#mapRecurringStream` |
| L2 | IT-18 |

**AC-8.2 即将扣款查询**

| 项 | 内容 |
|----|------|
| 验收要点 | 列表支持按即将扣款日筛选（如 `nextDate` 在未来 N 天内） |
| 测试步骤 | ① `GET /financial/records?type=RECURRING_STREAM&payload={"daysUntilNext":7}`（参数以 api.md 为准）→ ② 对比 DB `next_date` |
| 通过判定 | 返回流均满足 `next_date ≤ today+7`；按 `next_date` 升序；空结果时 `payload="[]"` |
| L2 | IT-24 |

**AC-8.3 手填定期流**

| 项 | 内容 |
|----|------|
| 验收要点 | MANUAL 用户可 `POST /financial/records`，`type=RECURRING_STREAM`；与 Plaid 流并存 |
| 测试步骤 | ① MANUAL depository 账户 → ② POST 手填定期流（如房租 `$2000/month`）→ ③ GET 列表 |
| 通过判定 | `platform=MANUAL`；可与同账户 PLAID 流共存；PUT/DELETE 遵循写权限（仅 MANUAL 可改） |
| L1 | `FinancialDataWriteServiceTest#saveRecurringStream_manual_ok` |
| L2 | IT-24（与 AC-8.2 同用例，分步断言） |

---

#### 8.4.7 F-9 按需账户同步（AC-9.1 / AC-9.2，P1）

**AC-9.1 主动刷新余额**

| 项 | 内容 |
|----|------|
| 验收要点 | `POST /financial/accounts/{accountId}/sync` → 触发 `MANUAL_REFRESH` poll，余额/持仓更新 |
| 前置条件 | PLAID 账户已授权；记录 sync 前 `current_balance`、`balance_source` |
| 测试步骤 | ① `POST .../accounts/{accountId}/sync` → ② 等待 poll + ONS 完成 → ③ GET 账户 |
| 通过判定 | Redis 收到 `START`（`MANUAL_REFRESH`）；`balance_source=MANUAL_REFRESH`；余额/持仓字段有更新或 `last_synced_at` 前进；**不经 Webhook 路径** |
| L1 | `BrokersServiceImplTest#syncPositionData_publishesManualRefresh` |
| L2 | IT-9 |

**AC-9.2 5min 限流**

| 项 | 内容 |
|----|------|
| 验收要点 | 5 分钟内重复 sync → 命中 `BrokerSyncWindow` 缓存或拒绝，不重复全量拉取 |
| 测试步骤 | ① 第一次 sync 成功 → ② 立即第二次 sync → ③ 检查 Redis 与 Plaid API 调用次数 |
| 通过判定 | 第二次返回「已刷新/限流」类响应（或 429/业务码，以实现为准）；5min 内 Plaid API 调用不重复全量；5min 后第三次 sync 正常触发 |
| L1 | `BrokersServiceImplTest#syncPositionData_rateLimitedWithin5Min` |
| L2 | IT-10 |

---

#### 8.4.8 非功能 AC 映射（§7.2）

| NFR | 标准值 | 测试用例 | 通过判定 |
|-----|--------|---------|---------|
| `/financial/records` P99 | ≤ 500ms | PT-load（100 并发） | k6 `http_req_duration{p(99)}` ≤ 500ms |
| Webhook HTTP 响应 | ≤ 1s | PT-webhook | open-listener P99 ≤ 1s |
| `publishStartListener` RT | ≤ 50ms | IT-9 埋点 / 日志 | Redis pub 到返回 ≤ 50ms |
| 同步成功率（24h） | ≥ 99% | 预发环境指标 | `plaid_sync_success_total / plaid_webhook_received_total` ≥ 0.99（排除 ITEM:ERROR） |
| 架构：Webhook 不经 Redis | — | IT-17 | Webhook 触发后 Redis `START` 计数 = 0 |
| 架构：token 不出 ONS | — | IT-1、IT-11 | ONS Event body 无 `accessToken` 明文；日志审计通过 |

### 8.5 测试环境与依赖

| 依赖 | 要求 | 用途 |
|------|------|------|
| Plaid Sandbox | `client_id` / `secret`；测试 Institution | 授权、Webhook、财务 API |
| TableStore | 测试实例（或 Testcontainers 等价） | L2 落库验证 |
| Redis | 测试集群 | 幂等、锁、pub/sub |
| ONS | 测试 Topic `T_OPEN_LISTENER_EVENT` | Event 消费链路 |
| KMS | 与 mixture 同密钥（测试环境） | `auth_info` 加解密 |
| open-listener | 独立部署或本地启动 | Webhook + poll 全链路 |

**阶段卡点与测试对齐（见 [§6](#6-实施计划)）：**

- 阶段 1–3 完成：IT-1–IT-17 全部通过（Sandbox）
- 阶段 4 完成：IT-5–IT-8、IT-19–IT-23 + AC-6.x 全覆盖
- 阶段 5 完成：IT-18、IT-24 + AC-8.x（需 Recurring add-on）

### 8.6 测试产出与目录

| 产出物 | 路径 | 说明 |
|--------|------|------|
| 测试策略 | `data-model-plaid/test-strategy.md` | L1/L2/L4 场景映射表（开发阶段生成） |
| 测试报告 | `data-model-plaid/test-report.md` | 执行结果与通过率 |
| L1 单测 | `mixture-test/.../financial/*Test.java` | 按 §8.1 组件分包 |
| L2 集成 | `mixture-test/.../financial/*IntegrationTest.java` | Cucumber feature 或 JUnit |
| L4 k6 | `mixture-test/src/test/resources/perf/financial-records-load-test.js` | thresholds 内置 |
| open-listener 测试 | open-listener 仓库 `*-test` 模块 | Webhook / poll / Mapper |

**回归要求：** 每次 PR 至少跑 L1 + 受影响 AC 对应 L2；发版前全量 L1 + L2 + L4 smoke/load。

---

## 9. 未来增强（可选）

- **净资产聚合快照（F-4 延后）：** `owner_net_worth_snapshot` + `NetWorthCalculator` + `GET /financial/snapshot` + `getNetWorthHistory`；公式：`净资产 = Σ(存款+持仓+other估值) - Σ(负债)`，`include_in_net_worth=true` 账户参与，USD 结算
- **Income + 税务估算（F-10 / P2）：** 内嵌 IRS 税率表 + filingStatus 自动估算
- **Identity Verification（F-11 / P2）：** 独立 KYC 流程获取 DOB
- **SnapTrade Connection 统一：** 将 SnapTrade 授权逐步迁入 `owner_financial_connection`（账户表已复用）
- **欧洲银行账户：** 仅 Transactions + Balance，Investments 仍靠 SnapTrade 或手填
- **Financial Memories（自然语言手填）：** 仿 OpenAI 对话式采集，存入 OwnerFinancialMemoryDO
- **Goals 接口：** 财务目标 CRUD 由 `goals-track` 等独立特性文档定义，不在本文档范围
