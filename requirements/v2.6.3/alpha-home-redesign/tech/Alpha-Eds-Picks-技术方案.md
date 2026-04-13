# 技术规格：Alpha「Eds Picks for You」偏好与推荐

## 文档变更记录

| 版本 | 日期 | 作者 | 状态 | 说明 |
|------|------|------|------|------|
| 1.0 | 2026-04-07 | luomei | Draft | 初稿 |
| 1.1 | 2026-04-07 | luomei | Revised | 前端负责市场优先级展示；单次查询单一 market；缓存键绑定 style_score 条件 |
| 1.2 | 2026-04-07 | luomei | Revised | 补充 `/agents/preferences` 入出参；`/stocks`、`/tokens` 增加 `investment_goals` 与默认排序；列表项 `overall_score`、`reason` |
| 1.3 | 2026-04-07 | luomei | Revised | 接口契约：移除本次不涉及的 POST preferences；各接口注明修改点 |
| 1.4 | 2026-04-07 | luomei | Revised | 3.2/3.3：缓存归属 opendata 内 Redis；未命中经 ksearch 查 ES 并回写缓存 |
| 1.5 | 2026-04-07 | luomei | Revised | 3.2：GET preferences 经 opensocial 调 mixture 返回 goals/markets |
| 1.6 | 2026-04-07 | luomei | Revised | 4.3：Redis 键 opendata:investment/{investmentList}，值 id 列表，TTL 1h |
| 1.7 | 2026-04-07 | luomei | Revised | investmentList / investment_goals 须按 InvestmentGoal 枚举校验 |
| 1.8 | 2026-04-07 | luomei | Revised | 推荐下沉 mixture：`assets/recommend`；查询时算分并按 goals+market 等维度缓存；明细由前端按 id 调 stock/token 接口 |
| 1.9 | 2026-04-07 | luomei | Revised | `assets/recommend` **仅返回有序 id**；**`overall_score` 在 GET `/stocks`、`/tokens`（或批量明细）响应字段中返回**；mixture Redis 缓存值为 id 列表 |
| 1.10 | 2026-04-07 | luomei | Revised | GET `/stocks`、`/tokens` **仅扩展响应 `overall_score`**；**请求入参/Query 与现网完全一致**；算分用 goals 由 **服务端按登录用户偏好**读取 |
| 1.11 | 2026-04-07 | luomei | Revised | 明确 `GET /agents/preferences` **本需求不修改**，仅依赖现网契约与返回字段 |
| 1.12 | 2026-04-07 | luomei | Revised | `InvestmentGoal` 与 P1–P8 权重合并为枚举表；缓存键 **investment 段 = 枚举名排序拼接**；无画像时 **investment=DEFAULT** + **Quality 权重排序** |
| 1.13 | 2026-04-07 | luomei | Revised | `assets/recommend` **不再接收 `investment_goals` 入参**；由 **登录用户 `owner_id`** 在 mixture 内查 **`investment_goals`**（OTS/画像） |
| 1.14 | 2026-04-07 | luomei | Revised | 推荐改为 **现网 `GET/POST /recommend`（opensocial → opendata）**；**`scopes` 扩展 `RecommendEnum.Scope`**（US/HK/TOKEN 三档）；**opendata Redis** 缓存，未命中 **ksearch → ES** |
| 1.15 | 2026-04-07 | luomei | Revised | 推荐缓存键简化为 **`opendata:recommend:{scope}:{investmentSegment}`**（不含 `top_n`、`esVer`） |
| 1.16 | 2026-04-07 | luomei | Revised | Redis 未命中改为 **直查 OTS 表 `opendata_recommend`**（不再走 **ksearch/ES** 作为 `/recommend` 在线回源） |
| 1.17 | 2026-04-07 | luomei | Revised | **`/recommend`**：当 **`scopes` 含本需求新增三 Scope** 时 **构建响应 `related`**（按 **`owner_id`** 画像 `investment_goals`，**§4.3 枚举表顺序**排序后 **`｜` 拼接** `name`） |

**UI 参考：** [Figma — Edgen 開發文檔，节点 78937-172992](https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=78937-172992&t=EWikBfO8b1UPuJz4-0)（Alpha Picks 调整 — Eds Picks for You）

## 1. 概述与业务目标

1. **顶部文案**：依赖 GET `/agents/preferences` 返回的 **`investment_goals`**、**`follow_markets`**（均为 list）。**默认选中与展示顺序由前端**按 **US market > HK market > crypto（TOKEN）** 优先级处理（例如在多个已选市场中默认选中最高优先级 Tab、列表排序等）。服务端以 **持久化字段完整返回** 为主；若需多端一致，可 **额外** 提供已排序副本（见 4.1），但不替代前端规则。
2. **推荐列表（本版）**：客户端经 **opensocial** 调用 **opendata 现有 `/recommend`**（opensocial 侧归属 **opendata 模块路由**）。请求 **`scopes`** 中携带 **`RecommendEnum.Scope`** 之一：**`US_STOCK_ASSET` / `HK_STOCK_ASSET` / `TOKEN_ASSET`**（见 4.1.2），对应 **美股 / 港股 / Token** 推荐列表。**opendata** 根据鉴权 **`owner_id`** 读取 **`investment_goals`**（与 `OwnerPreference` 同源，实现可调 mixture 或直连 OTS），用 **style_score** \(=\sum P_i \times W_i\) **排序取 TopN**；**先查 opendata Redis**，**未命中则查询 OTS 表 `opendata_recommend`** 拉取候选及算分所需数据（见 4.2、4.3），再 **排序/截断**、**回写 Redis**。响应 **有序 `id` 列表**（**不返回 `overall_score`**）；当 **`scopes` 命中上述三 Scope 之一** 时 **额外构建 `related`**（规则见 4.1.2）。
3. **分数与明细**：前端按 **`/recommend` 返回的 id 顺序** 再调 **GET `/stocks`、`/tokens`**（入参不变）；响应 **仅多字段 `overall_score`**，由 **OpenData 按同一 `owner_id` 画像 `investment_goals`** 用 4.3 公式计算。**推荐理由** 在 **明细 enrich**（或行内扩展）中 **open-config `batchGet`**（见 4.5）。

## 2. 现有系统分析

| 项 | 说明 |
|----|------|
| 技术栈 | opensocial（网关，转发 opendata）、mixture（偏好 OTS）、**opendata（`/recommend` + Redis + OTS `opendata_recommend` + 明细）**、open-config（I18n）；**`/recommend` 在线链路不依赖 ksearch/ES**（表数据可由离线/同步任务从 ES 等灌入，另案） |
| `/agents/preferences` | OpenAPI 已有 `investment_goals`、`follow_markets`（`OwnerPreference.yaml`） |
| 数据模型 | `OwnerPreferenceDO` 已存 `investmentGoals`、`followMarkets` |
| 关键缺陷（背景） | 若现网 `getPreference` 在默认订阅分支未返回库内 `investment_goals` / `follow_markets`，可能影响首页；**不作为本需求接口改动范围**（若需修复另立工单） |

**投资目标枚举：** `HIGH_GROWTH`、`STEADY_CASH_FLOW`、`BUY_UNDERVALUED`、`LONG_TERM`、`MOMENTUM` —— 与 **P1–P8 权重** 的对应关系见 **§4.3 枚举权重表**（实现可直接落成代码常量/枚举附件字段）。

## 3. 方案设计

### 3.1 方案对比与选择

**考量因素：** 前端市场 Tab 与默认选中、单次 query 单一 market、多选 goals 与 **style_score** 算分、**缓存维度与查询条件一致**、推荐与明细职责分离。

**选定方案：**

- **偏好数据**：依赖现网 **`GET /agents/preferences`** 返回的 **`investment_goals`、`follow_markets`**；**本需求不修改该接口**；Tab 顺序前端按 US>HK>CRYPTO。
- **推荐**：**opensocial → opendata `/recommend`**；**`scopes`** 扩展 **`RecommendEnum.Scope`** 三值；**不传 `investment_goals`**；**Redis 命中** 则返回；**未命中 → 查 OTS `opendata_recommend`** → **style_score** 排序 → **写 Redis**；响应 **仅有序 `id` 列表**。
- **分数与明细**：前端按 **现网入参** 调 **GET `/stocks`、`/tokens`**；**仅响应增加 `overall_score`**；**列表顺序**以 **`/recommend` 的 ids** 为准（返回行无序时前端重排）。
- **多选 `investmentGoals`**：画像中多选经映射后对 \(W_i\) **算术平均**（见 4.3）；**不由 `/recommend` 传入**。

### 3.2 架构与数据流

```mermaid
graph LR
  Client[客户端]
  OS[opensocial]
  MX[mixture]
  OD[opendata]
  OC[open-config I18n]
  OTS_REC[OTS opendata_recommend]

  Client -->|GET /agents/preferences| OS
  OS -->|查询用户偏好| MX
  MX -->|investment_goals follow_markets 等| OS
  Client -->|/recommend scopes| OS
  OS -->|转发| OD
  OD -->|Redis 缓存| OD
  OD -->|未命中| OTS_REC
  OTS_REC --> OD
  OD -->|有序 id 列表| OS
  Client -->|按 id 拉明细| OS
  OS --> OD
```

说明：**GET `/agents/preferences`** 仍为 opensocial → mixture。**推荐**为 **opensocial → opendata `/recommend`**：**Redis** 优先；**未命中** 读 **OTS 表 `opendata_recommend`**（**不**在在线路径调 **ksearch/ES**）。**`investment_goals`** 按 **`owner_id`** 在 opendata 内解析。**明细**：**`GET /stocks`、`/tokens`** + **`overall_score`**；**open-config** 在 **明细 enrich**（见 4.5）。

### 3.3 时序（单次 market 推荐）

```mermaid
sequenceDiagram
  participant C as Client
  participant OS as opensocial
  participant OD as opendata
  participant OTS as OTS opendata_recommend

  C->>OS: /recommend(scopes 含 RecommendEnum.Scope, top_n, …)
  OS->>OD: 转发
  activate OD
  Note over OD: Redis：键 opendata:recommend:{scope}:{investmentSegment}
  OD->>OD: 查 Redis
  alt 缓存未命中
    OD->>OD: 按 owner_id 读 investment_goals；算 W_i
    OD->>OTS: 查询 opendata_recommend（按 Scope 等主键/索引）
    OTS->>OD: 候选行（含 id 及 P_i 或等价字段）
    OD->>OD: style_score 排序 → TopN
    OD->>OD: 写 Redis
  end
  OD->>OS: 有序 ids
  deactivate OD
  OS->>C: 推荐响应
  C->>OS: GET /stocks 或 /tokens（现网入参）
  OS->>OD: 批量查询
  OD->>C: 行数据 + overall_score
```

**多 Tab / 多市场：** 切换 Tab 时 **`scopes` 切换为不同 `RecommendEnum.Scope`**（US / HK / TOKEN）；**opendata Redis** 键仅为 **`{scope}` + `{investmentSegment}`**（见 4.3）。

### 3.4 影响分析

| 维度 | 内容 |
|------|------|
| 侵入性 | **opendata**：**`/recommend`** 扩展 **`scopes` / `RecommendEnum.Scope`**；**Redis** + **OTS `opendata_recommend` 读路径** + **style_score**；`Stock`/`Token` **仅增加 `overall_score`**；**opensocial** 随 OpenAPI 升级；**`GET /agents/preferences` 仍无本需求改动** |
| 兼容 | 非推荐场景 **`overall_score` 可空**；推荐链路 **先 `/recommend` 再按 id 拉明细** |
| 风险 | **缓存键**仅 `Scope`+`{investmentSegment}`；**`top_n` 共键**须 **读后截断** 或 **固定 top_n**；**用户改 investment_goals** 须 **失效缓存或 TTL**；**OTS `opendata_recommend` 空表/延迟** → 列表空或陈旧，须 **灌数任务 SLA** 与 **空态**；**style 公式变更**须 **批量失效** `opendata:recommend:*` 或 TTL |

## 4. 详细设计

### 4.1 接口契约（API）

以下路径经 **opensocial** 暴露：**`/agents/preferences`** → mixture；**`/recommend`**、**GET `/stocks`、`/tokens`** → **opendata**（以现网网关前缀为准）。**推荐有序 id 仅来自 `/recommend`**；**`overall_score` 仅在 `/stocks`、`/tokens` 响应新增**，**这两接口入参不变**。算分用 **\(W_i\)** 与 **`/recommend` 排序**同源：均基于 **`owner_id`** 解析的 **`investment_goals`**，见 4.1.3、4.3。字段名 JSON 使用 **snake_case**。

**说明：** `POST /agents/preferences` **不在本次需求范围内**，本文不展开。

#### 本次涉及接口的修改点一览

| 接口 | OpenAPI / 实现 | 修改点 |
|------|----------------|--------|
| `GET /agents/preferences` | `OwnerPreference` | **无修改**：本需求仅**使用**现网返回字段（见 4.1.1） |
| **`/recommend`**（现网，opendata） | opensocial → opendata | **扩展**：**`scopes`** 支持 **`RecommendEnum.Scope`** 三值；**不传 `investment_goals`**；**Redis** + 未命中 **OTS `opendata_recommend`**；出参 **有序 `id` 列表**（无 `overall_score`）；**三 Scope 时** 出参 **`related`**（见 4.1.2） |
| `GET /stocks`、`GET /tokens` | OpenData | **仅扩展响应** **`overall_score`**；**入参不变**（见 4.1.3）；顺序由前端按 **`/recommend` 的 `ids`** 重排 |

---

#### 4.1.1 GET `/agents/preferences`

| 说明 | **本需求不修改**该接口的 **OpenAPI、路径、入参、响应 schema 及 mixture 实现**；下列仅描述**依赖字段**，便于联调与验收对齐。 |
|------|------------------------------------------------------------------------------------------------------------------------|

| 项 | 说明 |
|----|------|
| 方法路径 | `GET /agents/preferences` |
| 入参 | **无 Query / Body**；用户身份来自 **鉴权上下文**（与现网一致） |
| 鉴权 | 需登录；`401` 未授权，`500` 服务端错误 |

**出参：** 包装为现有 `OwnerPreferenceResponse`（继承 `BaseResponse`：`code`、`msg`、`data` 等）。

`data` 类型 **`OwnerPreference`**，字段如下（**均为既有契约**；标「本次依赖」表示首页/推荐链路强依赖其 **有值返回**）：

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `agent_ids` | `string[]` | 否 | 已订阅 agent 列表；默认订阅分支为服务端下发的默认 id |
| `risk_level` | `integer` | 否 | 风险偏好 1–6（见 OpenAPI 描述） |
| `investment_goals` | `string[]` | 否 | **本次依赖**：`HIGH_GROWTH` \| `STEADY_CASH_FLOW` \| `BUY_UNDERVALUED` \| `LONG_TERM` \| `MOMENTUM` |
| `follow_markets` | `string[]` | 否 | **本次依赖**：如 `US` / `HK` / `CRYPTO`（或 `TOKEN`，与产品枚举对齐） |
| `follow_themes` | `string[]` | 否 | 关注主题 id |
| `insight_style` | `string` | 否 | `SIMPLE` \| `BALANCED` \| `PRO` |

**前端约定：** **Tab 默认选中与 `follow_markets` 展示顺序** 由前端按 **US > HK > CRYPTO/TOKEN** 处理。`investment_goals`、`follow_markets` **是否在响应中出现、取值是否完整** 以**现网** `GET /agents/preferences` 行为为准，**不在本文档交付范围内修改**。

#### 4.1.2 **`/recommend`**（opendata，经 opensocial）

| 修改点 | **复用现网 `/recommend`**：扩展 **`RecommendEnum.Scope`**；**`owner_id`** 读 **`investment_goals`** → **Redis** →（未命中）**查 OTS `opendata_recommend`** → **style_score** 排序 → **回写 Redis**（见 4.2、4.3）。**响应不含 `overall_score`**；**本需求三 Scope** 时 **按规则填充 `related`**（见下节 **`related`**）。 |
|--------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|

| 项 | 说明 |
|----|------|
| 路径 | **`/recommend`**（**opendata** 实现；opensocial **opendata 模块**转发，**完整前缀以现网网关/OpenAPI 为准**） |
| 方法 | 与 **现网 `/recommend`** 一致（GET/POST 等） |
| 鉴权 | **需登录**；**`owner_id`** 来自鉴权上下文；**`investment_goals` 不在请求体传入**，由 **opendata** 加载画像（可调 mixture RPC 或读 OTS，与 **`getPreference` 数据一致**） |

**`RecommendEnum.Scope` 新增枚举（本需求）：**

| 枚举常量 | `Source` | `Category` | 说明 |
|----------|----------|------------|------|
| `US_STOCK_ASSET` | `RECOMMEND` | `STOCK` | 推荐的 US STOCK |
| `HK_STOCK_ASSET` | `RECOMMEND` | `STOCK` | 推荐的 HK STOCK |
| `TOKEN_ASSET` | `RECOMMEND` | `TOKEN` | 推荐的 TOKEN |

- **Tab 映射**：**US Market** → `scopes` 含 **`US_STOCK_ASSET`**；**HK Market** → **`HK_STOCK_ASSET`**；**Crypto** → **`TOKEN_ASSET`**（与产品 Tab 文案对齐）。
- **`scopes`**：在现有 **`/recommend` 入参结构**中增加上述枚举可取值；**单次请求**应与 **当前 Tab** 对应 **一种** Scope（若现网允许多 scope，需产品约定组合语义，**默认仅传一个**）。

**其它入参（与现网对齐）：**

| 字段 | 说明 |
|------|------|
| `top_n` / `limit` 等 | 以 **现网 `/recommend` OpenAPI** 为准；默认 **5** 若未约定 |
| **`investment_goals`** | **禁止作为本接口入参**；无有效画像枚举 → **`investmentSegment=DEFAULT`** + **`LONG_TERM` 权重**（4.3） |

**出参：** **有序 `id` 列表**（字段名与现网 DTO 一致，如 `ids` / `data` 内列表）；**不得在本响应携带 `overall_score`**（分数走 `/stocks`、`/tokens`）。

**`related` 字段（当本次 `/recommend` 用于本需求 **Eds Picks** 三档之一时构建并返回）：**  
请求 **`scopes`** 中用于推荐的 **`RecommendEnum.Scope`** 为 **`US_STOCK_ASSET` / `HK_STOCK_ASSET` / `TOKEN_ASSET`** 之一（与 **单次 Tab** 对应，**默认单次请求仅一种** Scope，见上）。

| 步骤 | 约定 |
|------|------|
| 数据源 | 按鉴权 **`owner_id`** 读取画像 **`investment_goals`**（与 **`getPreference` / OwnerPreference 同源**，非请求入参） |
| 校验与去重 | 逐项校验为合法 **`InvestmentGoal`**（§4.3 表内五枚举）；**非法项丢弃**；合法值 **去重** |
| 排序 | 按 **§4.3「`InvestmentGoal` 枚举与 P1–P8 权重」表自上而下顺序**：`HIGH_GROWTH` → `STEADY_CASH_FLOW` → `BUY_UNDERVALUED` → `LONG_TERM` → `MOMENTUM`（**仅对画像中实际出现的枚举排序**，未出现的跳过） |
| **`name` 与拼接** | **`name` 即该投资目标的枚举名字符串**（与 OpenAPI / `investment_goals` 元素取值一致，如 `HIGH_GROWTH`）。将排序后的各 `name` 用 **全角竖线 `｜`（U+FF5C）** 连接为 **单个字符串**，赋给 **`related`** |
| 无有效枚举 | **`related` 为空字符串 `""`**（或 **不返回该字段**，以 OpenAPI optional 与现网兼容为准，**二选一写死**） |

**说明：** **`related` 的枚举排序** 与 **Redis 键 `{investmentSegment}`** 所用 **字典序升序拼接**（§4.3）**不同**；二者独立实现，勿混用规则。

**OpenAPI：** 在 **opendata** 更新 **`RecommendEnum.Scope`**、**`/recommend` request** 的 `scopes` 枚举引用，及 **response** 中 **`related`**（`string`，**可选**，仅三 Scope 场景有值）；opensocial **同步生成/转发**。

#### 4.1.3 **`GET /stocks`、`GET /tokens`**：仅增加 **`overall_score` 出参**

- **请求**：与 **现网 OpenAPI 完全一致**（不新增、不修改 Query/Body 字段）。前端在 **`/recommend` 成功后**，仍按 **原有方式**传参（如 `ids`、`market` 等，以现网为准）。
- **算分数据源**：\(\text{overall\_score}=\sum_i P_i W_i\) 中的 **\(W_i\)** 由服务端根据 **鉴权用户** 解析 **有效 `investment_goals`**（与 `getPreference` 同源，**非本接口入参**）。**无有效枚举** 时 **\(W_i\)** 取 **4.3 表中 `LONG_TERM` 一行**（与 **`DEFAULT` 推荐键** 同源）。
- **响应**：`Stock` / `Token`（或行 DTO）**仅新增 `overall_score`**（`number`；无 Pi 时 `null`）。**可选**：`reason` / `reason_id`（I18n，见 4.5）。
- **顺序**：返回行顺序 **可不保证** 与推荐 `ids` 一致；前端 **按 `/recommend` 的 `ids` 重排**。
- **OpenAPI**：**只改响应 schema**（`Stock` / `Token` 增加 `overall_score`）；**`ListStockRequest` / `ListTokenRequest` 不变**。

**与 `/recommend` 的一致性：** **`/recommend`** 与 **`/stocks`、`/tokens`** 算分 **均只根据同一 `owner_id` 画像 `investment_goals`**；**`/stocks`、`/tokens` 无新增 Query**。

### 4.2 `RecommendEnum.Scope` 与 OTS `opendata_recommend`

| `RecommendEnum.Scope` | **OTS `opendata_recommend` 使用约定**（实现定主键/二级索引） |
|----------------------|------------------------------------------------------------------|
| `US_STOCK_ASSET` | 查询 **美股推荐** 候选行（**STOCK / US** 维度，与灌表任务一致） |
| `HK_STOCK_ASSET` | 查询 **港股推荐** 候选行（**STOCK / HK** 维度） |
| `TOKEN_ASSET` | 查询 **Token 推荐** 候选行（**TOKEN** 维度） |

**表职责（逻辑）：** 存放 **推荐候选池** 及 **style_score 所需输入**（至少含 **资产 id**；**P1–P8** 或已物化分数字段，以表结构定稿为准）。**在线 `/recommend`** **只读该表**，**不**在请求路径调用 **ksearch/ES**；**全量/增量灌表**（从 ES、数仓等）可走 **离线/同步任务**，本文不展开。

- **市场维度**由 **`scopes` 中 Scope** 决定，映射到 **OTS 查询条件**（与 **`Source=RECOMMEND`、`Category=STOCK|TOKEN`** 枚举语义一致）。
- **`investment_goals`** 只影响 **\(W_i\)**、**style_score** 及 **Redis 键 `{investmentSegment}`**，**不替代 Scope 对资产类别的划分**。

### 4.3 style_score、overall_score 与缓存键

**公式：** \(\text{Score} = \sum_{i=1}^{8} P_i \times W_i\)（排序与 **`overall_score` 展示同源**）。**opendata `/recommend`** 用该 Score **只做排序**；**响应不带 `overall_score`**。**`GET /stocks`、`/tokens`** 行内 **`overall_score` 即同一 Score**；**\(W_i\)** 来自 **同一 `owner_id`** 下解析的 **有效 `investment_goals`**（与 4.1.3 一致）。

#### `InvestmentGoal` 枚举与 P1–P8 权重（实现落码时与 OpenAPI / `AgentConstants.InvestmentGoal` 保持一致）

| `InvestmentGoal` | P1 估值 | P2 盈利 | P3 增长 | P4 财务 | P5 动能 | P6 行业 | P7 风险 | P8 技术 |
|------------------|--------|--------|--------|--------|--------|--------|--------|--------|
| `HIGH_GROWTH` | 0.05 | 0.15 | 0.30 | 0.05 | 0.15 | 0.05 | 0.10 | 0.10 |
| `STEADY_CASH_FLOW` | 0.10 | 0.15 | 0.05 | 0.15 | 0.05 | 0.30 | 0.15 | 0.05 |
| `BUY_UNDERVALUED` | 0.30 | 0.15 | 0.05 | 0.15 | 0.10 | 0.05 | 0.15 | 0.05 |
| `LONG_TERM` | 0.10 | 0.25 | 0.15 | 0.20 | 0.05 | 0.10 | 0.10 | 0.05 |
| `MOMENTUM` | 0.05 | 0.05 | 0.10 | 0.05 | 0.30 | 0.05 | 0.15* | 0.25 |

\* **`MOMENTUM` 的 P7**：与产品确认是否与其它行 0.15 相同或另有调整（如 Speculative 逻辑中的反转）；实现前以产品定稿为准。

**多选 `investment_goals` 时的权重 \(W_i\)（算术平均）：**

- **数据来源**：\(G\) 来自 **opendata 处理 `/recommend`（及 `/stocks`、`/tokens` 算分）时按 `owner_id` 读取的画像** `investment_goals`（非客户端入参）。
- **符号**：\(G\) 为 **校验通过** 后的 **`InvestmentGoal` 集合**（去重）。\(W_i^{(e)}\) 为 **上表中枚举 \(e\) 所在行** 第 \(i\) 维权重。
- **含义**：多选时对**每一维**将各枚举行权重 **算术平均** 得到 \(W_i\)。
- **公式**：\[
  W_i = \frac{1}{|G|}\sum_{e\in G} W_i^{(e)},\quad i=1,\ldots,8.
  \]
  每行 \(\sum_i W_i^{(e)}=1\)，平均后仍有 \(\sum_i W_i=1\)，直接代入 \(\text{Score}=\sum_i P_i W_i\)。
- **示例**：同时选中 `HIGH_GROWTH`、`STEADY_CASH_FLOW` 时，\(W_3=\frac{1}{2}(0.30+0.05)=0.175\)。

**无 investment / 默认（`investment` = `DEFAULT`）：**

- **触发**：用户 **无** `investment_goals` 数据（未配置、偏好接口未返回、列表为空、或校验后 **无有效枚举**）。
- **排序**：按 **默认 overall_score** 排序，即仍用 \(\text{Score}=\sum_i P_i W_i\)，且 **\(W_i\) 固定取 `LONG_TERM` 一行**（上表，等同 **Quality / 均衡偏质量** 默认）。
- **语义与键**：文档与实现中记 **`investment` 未设置 → `DEFAULT`**；**缓存键** `investment` 段 **固定字面量 `DEFAULT`**（勿与枚举名拼接结果冲突；合法枚举名均为 `HIGH_GROWTH` 等，不会出现裸 `DEFAULT`）。
- **OpenData**：无画像时 **`overall_score`** 与 **`/recommend` 排序** 均用 **`LONG_TERM` 行权重**，**同源**。

**opendata Redis 缓存（约定）：** **`/recommend`** **命中 Redis** 则 **直接返回**，**不访问 OTS**；**未命中** 再 **读 OTS**、算分排序后 **写 Redis**。

| 项 | 约定 |
|----|------|
| **Key（逻辑组成）** | **`opendata:recommend:{scope}:{investmentSegment}`**（**仅两段变量**，不含 `top_n`、`esVer`） |
| **`{scope}`** | 本次请求 **`RecommendEnum.Scope` 枚举名**（如 `US_STOCK_ASSET`、`HK_STOCK_ASSET`、`TOKEN_ASSET`），与 **`scopes` 入参**一致。 |
| **`{investmentSegment}`** | **由画像 `investment_goals` 推导**：合法枚举名 **字典序升序** 后 **`_` 拼接**（如 `BUY_UNDERVALUED_HIGH_GROWTH_LONG_TERM`）；**无有效 goals** → **`DEFAULT`**（**investment 未配置**）。**注意**：与 **`/recommend` 响应 `related`** 的 **权重表顺序 + `｜` 拼接**（§4.1.2）**不是同一排序规则**。 |
| **Value** | **有序 id 列表**（建议存 **完整排序结果**或**不少于产品最大 top_n 的前缀**）；**不存 `overall_score`** |
| **TTL** | **1 小时**（3600 秒），与产品可调 |
| **未命中** | **查询 OTS 表 `opendata_recommend`**（按 **Scope** 及表设计主键/范围），得到候选与 **\(P_i\)**（或等价列）→ **style_score** 排序 → **写 Redis** 再返回 |
| **`top_n`** | **不参与拼键**；响应前对 **缓存 ids** 按请求 **`top_n` 截断**（或 **固定 top_n** 与缓存生成条数一致，二选一写死实现） |

**InvestmentGoal 枚举校验（必须）：** 从画像读出的 **`investment_goals`** 每一项 **须校验**为合法 **InvestmentGoal**（与 `AgentConstants.InvestmentGoal` / OpenAPI 及 **上表** 一致）：`HIGH_GROWTH`、`STEADY_CASH_FLOW`、`BUY_UNDERVALUED`、`LONG_TERM`、`MOMENTUM`。**`DEFAULT` 非枚举值**，仅作 **Redis 键片段**。**非法项不得参与拼接**；建议 **丢弃非法项**；**丢弃后若集合为空** → **`DEFAULT` + `LONG_TERM` 权重**。

**实现注意：** **`scope` 或 `{investmentSegment}`** 变化而错用旧键会 **错序**。**style 公式或 OTS 表结构/灌数逻辑变更**时须 **批量删 `opendata:recommend:*`** 或依赖 **TTL**。

**候选池是否个性化：** 若 **`opendata_recommend` 为公共池**（同 Scope 下所有用户同一批候选），**同 `{scope}+{investmentSegment}`** 可 **Redis 共键**；若表内 **按用户维度** 存推荐，**Redis key 须含 `owner_id`**（或等价），且 **OTS 查询条件须带用户**。

### 4.4 明细 enrich（前端编排）

- **`/recommend`** 只给 **有序 `ids`**；**`overall_score`、名称、行情** 等由 **`GET /stocks` / `GET /tokens`** 补齐（见 4.1.3）。
- **一致性**：**`overall_score` 与 `/recommend` 排序**均依赖 **同一 `owner_id` 画像 `investment_goals`**（**opendata 内同源规则**）。

### 4.5 推荐理由与 I18n

| 项 | 说明 |
|----|------|
| 存储 | 理由 **id** + 多语言内容；方案二：母稿 → 后端翻译入库 |
| 查询 | 推荐接口 **不承载理由**；在 **stock/token 列表 enrich** 或独立 batch 阶段 **open-config `batchGet`**，写入行内 **`reason`** / **`reason_id`**（与 4.1.3 可选字段对齐） |

### 4.6 技术要点

| 技术点 | 决策 | 理由 |
|--------|------|------|
| 算分与缓存归属 | **opendata `/recommend`**：**Redis** → 未命中 **OTS `opendata_recommend`** → \(P_i\) → **排序** → **写 Redis** | **`overall_score` 在 `/stocks`、`/tokens`** |
| 推荐入口 | **`/recommend` 只出 id**；**`scopes` 用 `RecommendEnum.Scope`** | 与现网接口统一；公式见 4.3 |
| 输入校验 | **`/recommend` 无 goals 入参**；画像逐项 **InvestmentGoal** 校验；非法项不进 `{investmentSegment}` | 安全与命中正确 |
| 失效 | 修改 **investment_goals** / 相关画像后 **删 `opendata:recommend:*` 或 TTL** | 与画像一致 |
| 并发 | 多 Tab **不同 Scope** 并行请求 | key 含 **`scope`**，天然隔离 |

## 5. 非功能需求（节选）

- **性能**：**`/recommend`** 以 **Redis 命中**为主；未命中为 **OTS 读 + 算分** 路径（依赖表规模与索引，须压测）。
- **安全**：现有鉴权；**`scopes` / Scope 与 `owner_id`** 绑定校验；**`investment_goals` 仅服务端读取**，客户端不可通过 **`/recommend` 篡改**。

## 6. 实施计划（无工期）

**阶段 A：** 确认现网 **`GET /agents/preferences`** 返回满足产品所需字段；前端 **`follow_markets` 展示/默认 Tab** 与 **明细拉取** 编排。

**阶段 B：** opendata **`RecommendEnum.Scope`** + **`/recommend` OpenAPI**；**OTS `opendata_recommend` 表与灌数**；**Redis**；**style_score** 与 **缓存键**。

**阶段 C：** **`overall_score`** 与 **`/recommend` 排序** 联调；前端 **Scope ↔ Tab**、**按 `ids` 重排**；open-config **理由**。

**验收：** **`/recommend`** 三 **Scope**；**Redis 键** `opendata:recommend:{scope}:{investmentSegment}`；**命中 Redis / 未命中 OTS `opendata_recommend`** 路径正确；**`top_n` 策略**一致；**返回有序 ids**（**无 `overall_score`**）；**三 Scope 时 `related`** 为画像合法 **`investment_goals` 按 §4.3 表序** 的 **`name`（枚举名）`｜` 拼接**，无有效枚举时 **空串或省略字段** 与 OpenAPI 一致；`/stocks`、`/tokens` **含 `overall_score`**；**`{investmentSegment}`** 为 goals **字典序 `_` 拼接** 或 **`DEFAULT`**；**灌数与缓存失效**符合预期。

## 7. 后续增强（可选）

- 服务端下发 `follow_markets_display_order` 与前端双写一致。
- 运营配置每 market TopN 与插槽。
