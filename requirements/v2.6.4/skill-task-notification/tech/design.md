# 技术规格：Proactive Steward 消息查询、持仓信号与推送 API（knotify）

## 文档变更记录

| 版本 | 日期 | 作者 | 状态 | 说明 |
|------|------|------|------|------|
| 1.0 | 2026-04-13 | luweiming | 草稿 | 初始版本 |
| 1.7 | 2026-04-13 | luweiming | 草稿 | 增加 **§3.4** 端到端业务流程（Onboarding / edgen-tick / credit 分支 / Notification–Chat） |
| 1.8 | 2026-04-13 | luweiming | 草稿 | **§3.4** 流程图改为分阶段 **sequenceDiagram**，突出系统交互与调用顺序 |
| 1.9 | 2026-04-13 | luweiming | 草稿 | 增加 **§4.1.4** knotify→前端 **Redis PUB** 载荷：`title`、`body`、`extParams`、**`ownerId`（新增）** |
| 1.10 | 2026-04-13 | luweiming | 草稿 | **§3.4 阶段 5**：进 Chat 后改为 **Perplexica → knotify** 查未读卡片，再写入 **AI Chat** 历史消息 |
| 1.11 | 2026-04-13 | luweiming | 草稿 | **§3.4 阶段 4**：备注 **knotify / 自有存储** 取数并写入 **AI Chat** 历史；文字第 4 点对齐 |
| 1.12 | 2026-04-13 | luweiming | 草稿 | **§3.4**：Perplexica **每次生成卡片**须同步生成**绑定预设问题**并落库；用户点 **Ask** 时**直接携带该问题** |
| 1.13 | 2026-04-14 | hamburger / Codex | 草稿 | 增加 **§3.5** 前端进入 Chat / Notifications Ask Ed 的 message 传参约定，并说明首个 Chat 由创建 Chat 接口传递 |

## 1. 概述与业务目标

**Proactive Steward（主动管家）：** 通知历史走 **`GET /v2/notify/message`**（支持 `business_types`、`created`、`id`、**可选 `owner_id`** 等，见 **§4.1.1**）；主动推送走 **`POST /v2/notify/msg/push`**（见 **§4.1.3**）。**列表与推送均在 knotify（opensocial-notify）HTTP 暴露**，**不在** `opensocial-s2s` 增加等价路径；服务端与 C 端共用同一套契约与网关鉴权策略。

**持仓信号：** **`GET /v2/notify/signals/holdings`** 为 **credit（额度）已用尽**用户在 **Notification 页底部**提供与**当前持仓**相关的轻量展示数据（与上方消息列表分接口拉取，见 **§4.1.2**）。

**范围：** 本文定义 HTTP 契约与实现注意点；OpenAPI 分片与代码生成在实现阶段落地。

## 2. 现有系统与集成

* **技术栈：** Spring Boot、OpenAPI 3 分片（`opensocial-common/src/main/resources/paths/**`）；notify 经 Dubbo 调 knotify `NotifyService`。
* **`GET /v2/notify/message`：** `message.yaml`；`MessagesApiDelegateImpl` 解析 **EOA**：默认来自鉴权上下文；若带可选 Query **`owner_id`**，则对该 Owner 做 **Owner + WALLET → EOA**（与推送一致），**仅允许具备代查权限的调用方**（实现期与网关/角色策略对齐）。
* **本需求：** 在 **`paths/notify/`** 扩展 `/message`、新增 `/signals/holdings` 与 **`POST /v2/notify/msg/push`**；**`NotifyServiceReference` 需补 `msgPush`**。推送体 **`owner_id`** 在 notify 内用 **`OwnerServiceReference` + `BindServiceReference`** 解析为 EOA（与现有 S2S 任务类用法同模式）。

## 3. 方案架构

### 3.1. 选型

列表与推送统一为 **knotify HTTP**，避免在 `opensocial-s2s` 重复暴露；**`owner_id` → EOA** 在 **opensocial-notify** 完成。推送区分 **TEMPLATE / CUSTOM**（见 **§4.1.3**）。

| 方案 | 要点 |
|------|------|
| **A（采用）** | `POST /v2/notify/msg/push` 在 notify 实现，Delegate 内转 EOA 后 `NotifyServiceReference.msgPush` |
| B | `opensocial-s2s` Dubbo 推送 → 与「全走 knotify HTTP」不一致，不采用 |

### 3.2. 架构图

```mermaid
graph TB
  subgraph clients["调用方"]
    App["客户端 App"]
    S2SCaller["服务端 / S2S 调用方"]
  end

  subgraph notify_svc["opensocial-notify"]
    NotifyMsgAPI["GET /v2/notify/message"]
    NotifyPushAPI["POST /v2/notify/msg/push"]
    NotifySigAPI["GET /v2/notify/signals/holdings"]
    MsgDel["MessagesApiDelegateImpl 等"]
  end

  subgraph common["opensocial-common"]
    Ref["NotifyServiceReference"]
    OwnerRef["OwnerServiceReference"]
    BindRef["BindServiceReference"]
  end

  subgraph knotify["knotify Dubbo"]
    NS["NotifyService"]
  end

  App --> NotifyMsgAPI --> MsgDel --> Ref
  App --> NotifySigAPI --> MsgDel
  App -.->|"视产品是否对 C 端开放"| NotifyPushAPI
  S2SCaller --> NotifyMsgAPI
  S2SCaller --> NotifyPushAPI --> MsgDel
  MsgDel --> OwnerRef
  MsgDel --> BindRef
  MsgDel --> Ref
  Ref --> NS
```

### 3.3. 影响与风险

* **common：** `paths/notify/` 增加 `msg/push` 分片及 `MsgPushRequest` 等组件；**不**在 `paths/s2s/` 增本需求路径；`NotifyServiceReference.msgPush`。
* **opensocial-notify：** §4.1 所列接口的 Delegate；`bundle.sh notify`、组件注册与代码生成。
* **opensocial-s2s：** 无本需求变更。
* **兼容：** `business_type` → `business_types`（数组）；`created`、`id`、**`owner_id`（Query）** 可选；**`POST /v2/notify/msg/push`** 为新增。
* **风险：** **`owner_id`（Query 或推送体）** 无法解析 WALLET EOA → 明确错误码；**无代查权限却传 `owner_id` Query** → **403**（或与项目惯例一致的权限错误）；`PushMessageDTO` 与 HTTP 字段映射以实现为准，**对外 HTTP 契约不变**。

### 3.4. 端到端业务流程

下列步骤与 **§4.1** knotify 契约衔接：**credit 充足**走站内推送链路；**credit 不足**走 knotify 侧按用户落库 + **查询事件类型与 id**（与 **`GET /v2/notify/signals/holdings`** 等设计一致，实现期对齐字段与存储）。

**卡片与预设问题（Ask，全局规则）**

**Perplexica** 在**每一次**生成卡片时，须**同步生成一条与该卡片绑定的预设问题**（面向用户点击 **Ask** 的引导话术，由模型/模板产出），与卡片**一并持久化**（写入 **message** 扩展字段或 **卡片 schema** 内 `question` / `suggested_question` 等，**字段名与表结构实现期与 OpenAPI 对齐**）。后续用户在卡片上点击 **Ask ED / Ask** 时，前端除 **id**、**类型** 外，须**直接携带该预设问题**传给 **Perplexica**（作为首轮用户输入或等价上下文注入），**不要求用户再手打问题**。

**1. Onboarding 完成 → 首条卡片进会话**

用户 onboarding 完成后，前端调用 **Perplexica** 按 **chatId** 创建对话。Perplexica 判断为**首次**创建该 chatId 时，根据用户 onboarding 所选内容，结合**卡片 schema** 生成卡片，并**同步生成绑定预设问题**，**一并写入 message**；用户进入 chat 页面后，**查询历史消息**即可看到该卡片（含可展示的预设问题或用于 Ask 的字段）。

**2. 业务事件 → 圈选与 L1/L2 决策**

当发生业务事件（**评级变化、财报、TA** 等）时，事件上报 **edgen-tick**；edgen-tick 调用 **edgen-event** 圈选用户，对该事件与**每个用户**打分，执行 **L1、L2** 决策，输出**是否需要生成主动推送卡片**。

**3. 决定需要主动推送卡片时的分支**

* **credit 充足：** 调用 **Perplexica stream** **生成卡片 + 绑定预设问题**（规则同上）；生成完成后 **Perplexica 调用 opensocial** 做消息推送（载荷须含问题字段，供前端展示与 Ask 携带），opensocial 调用 **knotify**；knotify **发布 Redis pub**，前端**订阅该 Redis**并与用户 **WebSocket** 建连，完成**站内推送**。
* **credit 不足：** 调用 **knotify** 将该**事件及 id** 按**用户维度**持久化；并提供**按用户查询事件类型与 id** 的接口（供 Notification 等消费）。

**4. Notification 点击 Ask ED → Chat**

用户在 **Notification** 页点击 **Ask ED** 时，将当前页的 **id**、**类型** 以及卡片**已持久化的预设问题**带到 **Chat** 页，**一并**传给 **Perplexica** 发起对话（**预设问题**与生成卡片时写入的字段一致，**不得留空**）；**卡片详情 / 会话展示数据**可由 **Perplexica** **查询 knotify**（与 **`GET /v2/notify/message`** 等能力对齐）**或** **查询 Perplexica 自有存储**，取数后**写入当前 AI Chat 历史消息**，再载入上下文并由 **AI** 回答（图中 **opensocial** 路径为可选编排之一，以实现为准）。

**5. 非 Chat 页时的未读与进入 Chat 后合并**

用户**不在 AI Chat 页**时，AI 推送的消息出现在 **Notification**；用户**进入 AI Chat** 后，由 **Perplexica** 向 **knotify** 查询**历史未读卡片**（与 **`GET /v2/notify/message`** 等能力对齐，读未读/分页过滤由实现约定），再将结果**写入当前 AI Chat 会话的历史消息**供展示。

下列 **时序图** 按时间自上而下表示 **谁调用谁**；`->>` 为请求/触发，`-->>` 为响应/回调；与上文 **1～5** 文字一一对应。

**阶段 1 — Onboarding 后首条卡片进 Chat**

```mermaid
sequenceDiagram
  autonumber
  actor FE as 前端 App
  participant PP as Perplexica
  participant OS as "opensocial message"

  FE->>PP: 创建对话（chatId）
  PP->>PP: 判断是否首次该 chatId
  alt 首次创建该 chatId
    PP->>PP: onboarding + 卡片 schema 生成卡片与绑定预设问题
    PP->>OS: 持久化写入 message（卡片 + 问题字段）
    FE->>OS: 进入 Chat 拉取历史消息
    OS-->>FE: 历史中含首条卡片
  else 非首次
    PP-->>FE: 不执行首卡置位逻辑
  end
```

**阶段 2～3 — 业务事件 → 决策 → credit 分支（主动推送）**

```mermaid
sequenceDiagram
  autonumber
  participant SRC as 业务事件源
  participant TK as edgen-tick
  participant EV as edgen-event
  participant PP as Perplexica
  participant OS as opensocial
  participant KN as knotify
  participant RD as Redis
  actor FE as 前端 App

  Note over SRC: 评级变化、财报、TA 等
  SRC->>TK: 上报事件
  TK->>EV: 圈选用户（事件维度）
  EV-->>TK: 候选用户集
  TK->>TK: 每用户打分 + L1 / L2 决策

  alt 不需要主动推送卡片
    TK-->>TK: 流程结束
  else 需要主动推送卡片且 credit 充足
    TK->>PP: stream 生成卡片 + 绑定预设问题
    PP-->>TK: 生成完成
    PP->>OS: 触发消息推送
    OS->>KN: 站内推送链路（如 msgPush）
    KN->>RD: PUBLISH（pub，payload JSON 见 §4.1.4）
    FE->>RD: 订阅同一通道
    KN-->>FE: WebSocket 与用户建连，站内触达
  else 需要主动推送卡片且 credit 不足
    TK->>KN: 按用户维度保存事件 + id
    FE->>KN: 查询事件类型与 id（供 Notification 等）
    KN-->>FE: 返回列表/详情形态由实现约定
  end
```

**阶段 4 — Notification「Ask ED」→ Chat 对话**

```mermaid
sequenceDiagram
  autonumber
  actor FE as 前端 App
  participant PP as Perplexica
  participant OS as opensocial

  FE->>FE: Notification 点击 Ask ED，携带 id + 类型 + 预设问题进入 Chat
  FE->>PP: 发起对话（带 id、类型、预设问题）
  PP->>OS: 按 id + 类型查询卡片详情
  OS-->>PP: 卡片详情
  PP->>PP: 载入对话上下文
  PP-->>FE: AI 回答（可与 stream 形态一致）
```

**备注（阶段 4）：** 将 **id / 类型 / 预设问题** 解析为可展示的 **AI Chat 历史消息**时，**Perplexica** 的取数实现可为 **查询 knotify** **或** **查询自有存储**（二选一或可组合，与一致性和延迟策略对齐）；**预设问题**须与生成卡片时落库字段一致。**写入当前 AI Chat 历史消息** 后再走图中「载入对话上下文 → AI 回答」。上图中 **Perplexica → opensocial** 表示常见编排，**非唯一**路径。

**阶段 5 — 非 Chat 时在 Notification；进 Chat 由 Perplexica 拉 knotify 未读并写入会话历史**

```mermaid
sequenceDiagram
  autonumber
  actor FE as 前端 App
  participant PP as Perplexica
  participant KN as knotify

  Note over FE: 用户当前不在 AI Chat 页
  KN-->>FE: 推送类消息进入 Notification 列表
  FE->>FE: 用户进入 AI Chat
  FE->>PP: 进入会话 / 请求同步展示
  PP->>KN: 查询历史未读卡片（knotify 列表能力，如 §4.1.1）
  KN-->>PP: 未读卡片数据
  PP->>PP: 写入当前 AI Chat 历史消息
  PP-->>FE: 会话历史消息区展示（含合并后的卡片）
```

### 3.5. 前端 → Chat / Stream 传参约定（阶段一）

阶段一只约定前端调用 Chat / Stream 时如何传递本需求相关信息；卡片生成、卡片存储、最近卡片数量、上下文恢复等由后端内部处理。新流程**不再通过旧 `type` 字段承载 Notifications 业务上下文**，而是在 message 上新增少量字段。

推荐 message 扩展字段：

```ts
type Message = {
  content: string;
  role: 'user';

  // 不传时按普通 Chat 处理。
  trigger?: 'proactive_notification_sync' | 'notification_ask_ed';

  // 单条 notification / 单张卡片的 ID；顶部聚合 Ask Ed 场景不传。
  notificationId?: string;
};
```

#### 场景 1：打开 Chat，同步 proactive notifications

用户没有在 Notifications 页面查看通知，直接进入 Chat 时，前端发送一条空 content 的触发 message：

```json
{
  "role": "user",
  "content": "",
  "trigger": "proactive_notification_sync"
}
```

后端按当前用户查询需要同步到 Chat 的 proactive notification，并以 AI message 形式返回。前端不需要传同步数量。

#### 场景 2：Notifications 顶部聚合 Ask Ed

对应设计稿顶部「Ed is hard at work / 5 signals updated」这类聚合通知。该场景不绑定单条 notification / 单张卡片，前端只传用户要问 Ed 的问题：

```json
{
  "role": "user",
  "content": "Tell me more about my updated signals.",
  "trigger": "notification_ask_ed"
}
```

后端根据当前用户自行查询相关 signals / holdings 上下文。

#### 场景 3：Notifications 单条卡片 Ask Ed

对应 Notifications 列表中某条具体通知或具体卡片上的 **Ask Ed**。前端传入该条通知的 `notificationId`，问题文本放在 `content`：

```json
{
  "role": "user",
  "content": "What should I know about this update?",
  "trigger": "notification_ask_ed",
  "notificationId": "notification_xxx"
}
```

后端根据 `notificationId` 匹配对应卡片上下文。

#### 场景 4：Onboarding 完成后的首个 Chat

该场景不通过 Chat message 传递。前端在**创建 Chat ID 的接口**中传递「当前是否为用户首个 Chat」的标记；前端创建完成后正常查询 chat history 即可。后端根据该标记与幂等规则插入首个 Chat 内容，避免重复插入。

创建 Chat ID 请求示例：

```json
{
  "searchMode": 2,
  "firstChat": true
}
```

说明：

* `firstChat` 只在 Onboarding 完成后创建用户首个 Chat 时传 `true`；其他创建 Chat 场景不传或传 `false`。
* `firstChat` 不放在 `/stream` 的 message 里。
* 创建 Chat ID 接口响应保持现有结构，前端拿到 `chatId` 后正常查询 chat history。

## 4. 详细设计

### 4.1. API 规格

**约定：** HTTP 字段 **snake_case**；Java 模型驼峰（如 `owner_id` → `ownerId`）。

#### 4.1.1. `GET /v2/notify/message`（knotify）

| 项目 | 说明 |
|------|------|
| **安全** | `authentication` + `os-api-version`（同现网） |
| **变更** | `business_type` → **`business_types`**（query 数组）；**新增可选** **`created`**、**`id`**、**`owner_id`** |

**Query**

| 参数名 | 类型 | 必填 | 约束 | 说明 |
|--------|------|------|------|------|
| `business_types` | array[string] | 是 | ≥1；`style=form, explode=true`（推荐） | 含 **`PROACTIVE_STEWARD`** 等 |
| `limit` | integer | 是 | 1–20，默认 5 | 分页大小 |
| `next_token` | string | 否 | — | 游标 |
| `created` | int64 或 string | 否 | 与 `Message` 创建时间类型一致（推荐 epoch 毫秒） | **仅返回创建时间大于该值的记录**（严格大于） |
| `id` | string | 否 | 非空时生效 | 按消息 ID 过滤；与 `next_token` 并存时建议以精确匹配为主 |
| `owner_id` | string | 否 | 非空时生效 | **指定查询目标 Owner**。不传时 **EOA 仅来自鉴权上下文**（与现网一致）。传入时按该 **`owner_id`** 解析 EOA 后拉取历史；**仅允许具备「代查通知」权限的调用方**（如服务账号 / 内部网关策略）；普通终端用户 token 携带该参数应返回 **403**（或与项目统一的权限错误码） |

实现：Query 映射 `ListNotifyHistoryRequest`（或 knotify 等价）；**`owner_id` 与 `OwnerServiceReference` / `BindServiceReference` 解析链路**同 **`POST /v2/notify/msg/push`**；SDK 不支持则两侧一起扩展。

**响应：** `200` → `MessagePaginationResponse`（`components/notify/msg/MessagePaginationResponse.yaml`）。**非 200** 与现网一致。

**错误（补充）**

| 场景 | 行为 |
|------|------|
| 非法 `limit` / `created` 形态 | 400 或框架校验 |
| 无代查权限却传 `owner_id` | **403**（或项目统一权限错误） |
| 传了 `owner_id` 但无法解析 WALLET EOA | **400** 或明确业务错误（与推送侧对齐） |
| 无法解析用户 EOA（未传 `owner_id` 时走上下文） | 与现网一致；可收敛 `OspMessageEnum` |

---

#### 4.1.2. `GET /v2/notify/signals/holdings`（knotify）

| 项目 | 说明 |
|------|------|
| **路径** | `GET /v2/notify/signals/holdings` |
| **摘要** | Signals for your holdings |
| **业务** | **credit 已用尽**用户 — **Notification 页底部**持仓相关轻量展示；展示内容由 `rows[]` 的 `type` / `logo` / `detail` 表达；**是否拉取/展示**由客户端结合 credit 与 `rows` 是否为空决定 |
| **安全** | `authentication` + `os-api-version` |
| **用户** | 鉴权上下文（如 `AccessToken` / `osp_owner_id`） |
| **变更** | **新增** |

**Query：** 仅 **`limit`**（必填，1–20，默认 5）、**`next_token`**（可选）；**无** `business_types`（语义同 §4.1.1 分页字段）。

**`data`：** 与 `MessagePagination` 同形 — `limit`、`total`、`next_token`、`rows`（items = **`HoldingsSignalItem`**）。

**`HoldingsSignalItem`**

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `id` | string | 是 | 唯一标识；去重、埋点等 |
| `type` | string | 否 | 信号类型（枚举或字符串，实现期可补 description） |
| `logo` | string | 否 | 多为图片 URL |
| `detail` | 视约定 | 否 | 扩展载荷；OpenAPI 可与产品对齐为 string/object 等 |

**响应包装：** `200` → `HoldingsSignalsPaginationResponse`（`BaseResponse` + `data`；建议 `components/notify/signal/`）。**非 200** 与现网一致。非法 `limit` → 同 §4.1.1。

**实现提示：** `operationId`：`listHoldingsSignals`；tag：`notifyMessage`；数据来自 credit/持仓/运营等聚合（可无单独 Dubbo，**HTTP 契约不变**）。

---

#### 4.1.3. `POST /v2/notify/msg/push`（knotify，operationId `msgPush`）

| 项目 | 说明 |
|------|------|
| **路径** | `POST /v2/notify/msg/push` |
| **安全** | 同 notify（**是否对 App 开放**由产品与网关定；服务调用方契约相同） |
| **语义** | 对 **`owner_id`** 用户推送；**`owner_id` → EOA** 在 notify Delegate 完成 |

**Body（`application/json`）**

| 字段名 | 类型 | 必填 | 约束 | 说明 |
|--------|------|------|------|------|
| `owner_id` | string | 是 | 非空 | 推送目标 Owner |
| `msg_id` | string | 是 | 建议全局唯一 | 幂等键 |
| `scene` | string | 条件 | `push_type=TEMPLATE` 时必填 | `PROACTIVE_STEWARD`→站内；`PROACTIVE_STEWARD_IMPORT`→App Push |
| `custom_title` | string | 条件 | `CUSTOM` 时建议必填 | 自定义标题 |
| `custom_body` | string | 条件 | `CUSTOM` 时建议必填 | 自定义正文 |
| `push_type` | string (enum) | 是 | `TEMPLATE` \| `CUSTOM` | 见下表 |
| `ext_params` | object | 否 | 须为 JSON object；`additionalProperties` 可扩展 | 映射 `PushMessageDTO` / 模板；不传或 `null` 视为无扩展；非 object → **400** |

**`push_type`**

| 值 | 含义 |
|----|------|
| `TEMPLATE` | `scene` 定模板 |
| `CUSTOM` | `custom_title` / `custom_body` 为主 |

**校验**

| push_type | 必填 | 说明 |
|-----------|------|------|
| `TEMPLATE` | `owner_id`, `msg_id`, `scene` | `ext_params` 可选；`custom_title`/`custom_body` 是否覆盖模板由 knotify 决定（不支持则实现阶段忽略或 **400**）；`scene` 路由见上表 Body 说明 |
| `CUSTOM` | `owner_id`, `msg_id`, `custom_title`, `custom_body` | `scene` 可忽略；`ext_params` 可选；若传 `scene` 与扩展字段策略在实现阶段定义 |
| （通用） | — | `ext_params` 若存在须为 object，否则 **400** |
| （幂等） | `msg_id` | 同 `owner_id + msg_id` 去重；重复建议 200 幂等成功 |

**响应：** `200` / `400` / `401` / `403` / `500` → `BaseResponse`（与项目约定一致）。

**实现：** DTO 若用 `receiver`，在 Delegate 内由 `owner_id` 解析，不暴露给 HTTP；`ext_params`/`msg_id` 与 OpenAPI snake_case → 代码驼峰一致。站内推送经 **Redis PUBLISH** 下发前端时，**消息体 JSON** 须符合 **§4.1.4**（与 HTTP 入参字段名可不同，由 knotify **发布前映射**）。

---

#### 4.1.4. Redis PUB — 前端订阅载荷约定

knotify 在完成站内推送链路时向 **Redis** 执行 **PUBLISH**；**订阅方（前端）**收到 payload 后按 JSON 解析。**频道 / channel 名**由实现与运维约定，本文只约定 **反序列化后的对象字段**。

**约定：** 与终端/TypeScript 一致，字段使用 **camelCase**（与 **§4.1.3** HTTP Body 的 **`ext_params` / `owner_id`（snake_case）** 区分，由服务端在发布前转换）。

**载荷对象（JSON）**

| 字段名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| `title` | string | 是 | 展示标题（可由模板渲染或 `custom_title` 映射） |
| `body` | string | 是 | 展示正文（可由模板渲染或 `custom_body` 映射） |
| `extParams` | object | 否 | 扩展参数，须为 JSON object；无扩展时可为 **`{}`** 或按实现约定省略 |
| `ownerId` | string | 是 | **新增**。推送目标 Owner ID，供前端与当前用户、会话绑定、去重或埋点 |

**传输：** `PUBLISH` 的 message 参数为 **UTF-8 编码的 JSON 字符串**；非法 JSON 或缺必填字段视为实现缺陷，前端可丢弃并打点。

**与 §3.4 对齐：** 若推送触达侧需携带**预设问题**供 Notification 直接 Ask，可将键值放入 **`extParams`**（如 `suggestedQuestion`，camelCase 与前端一致），与 **message** 落库字段同源策略由实现约定。

## 5. 非功能需求

* **安全：** notify 网关鉴权；**`msg/push` 含 `owner_id`** — 须防越权（仅允许有代推权限的调用方；默认禁止用户 token 随意推他人）。
* **性能：** `/signals/holdings` 控制下游次数（可缓存/合并）；`msgPush` 记日志与 trace。
* **可观测：** `owner_id`、`push_type`、`business_types` 等脱敏打点。

## 6. 未来增强（可选）

* knotify 支持 owner 维度 receiver 后，可弱化 EOA 解析。
* `msgPush` 批量接口另案。

## 验收标准

1. **契约：** **§4.1.1–§4.1.3** 与 OpenAPI/实现一致（含 Query/Body 字段、枚举、校验、幂等、`HoldingsSignalItem`）；其中 **`GET /v2/notify/message`** 含可选 **`owner_id`**（代查语义与权限见 §4.1.1）。
2. **`business_types`：** description 或文档可核对含 **`PROACTIVE_STEWARD`**。
3. **`/signals/holdings`：** 场景为 **credit 用尽**、**Notification 底部**；分页与 `rows` 形态符合 §4.1.2。
4. **路径：** **无** `GET /v2/s2s/message`、**无** `POST /v2/s2s/msg/push`。
5. **交付物：** 含 **§3.2** 图；变更在 **common notify 分片** + **`NotifyServiceReference.msgPush`** + **opensocial-notify**；**opensocial-s2s 无本需求改动**。
6. **Redis PUB：** 站内推送经 Redis 下发前端时，payload JSON 含 **`title`、`body`、`extParams`、`ownerId`**，语义见 **§4.1.4**（**`ownerId` 为新增字段**）。
7. **卡片预设问题：** 与 **§3.4**「卡片与预设问题」规则一致：**每次**生成卡片须带绑定问题并落库；用户点 **Ask** 时前端**直接携带**该问题（与 **id、类型** 一并）进入对话。
