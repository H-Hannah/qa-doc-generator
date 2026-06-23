# 技术规格：V2.8.0 Goal / Plan / Onboarding 理财闭环

## 文档变更记录

| 版本 | 日期 | 作者 | 状态 | 说明 |
|------|------|------|------|------|
| 1.0 | 2026-06-07 | Composer | 草稿 | 基于三份 PRD + 研发初步分析，对齐 opensocial / mixture / edgen-tracker 现有实现 |
| 1.1 | 2026-06-07 | Composer | 草稿 | 对齐用户初步分析：补全 Onboarding/Plan/My Goals 时序图与 @职责表；修正 API 路径；纳入 ksocial nick_name |
| 1.2 | 2026-06-07 | Composer | 草稿 | 修正：preference 复用既有字段；Memory 系统 + AI Ed 直同步昵称；5 钩子=dimension Top5；问诊=基础偏好 |
| 1.3 | 2026-06-07 | Composer | 草稿 | 修正：会员/非会员诊断展示均来自 AI Ed；非会员仅屏蔽 plan.content |
| 1.4 | 2026-06-07 | Composer | 草稿 | Plan Diagnosis：一次 GET /goals?has_diagnosis=true；环进度按 category + completeness 本地计算 |
| 1.5 | 2026-06-07 | Composer | 草稿 | getGoalStats 精简为 3 字段 + cache miss 直查 tracker_goal/tracker 后写入 Redis 1d |
| 1.6 | 2026-06-07 | Composer | 草稿 | review 改为纯字符串字段，去掉 actionable_summary 嵌套 |
| 1.7 | 2026-06-07 | Composer | 草稿 | 详情页拆分：情绪化总结（goal 前端规则）vs 进度评价+引导追问（review） |
| 1.8 | 2026-06-07 | Composer | 草稿 | GoalStatus 移除 FAILED；V2.8.0 仅 INACTIVE / ACTIVE / COMPLETED / DELETED |
| 1.9 | 2026-06-07 | Composer | 草稿 | GoalCategory 定义 4 个枚举常量（对齐 Engine §1.1 领域环） |
| 2.0 | 2026-06-07 | Composer | 草稿 | GoalDimension 16 项全量枚举（Cash-1…Tax-3 + code/category/sort） |
| 2.1 | 2026-06-07 | Composer | 草稿 | 保留 ProgressType；移除 image_category 字段与 ImageCategory 枚举 |
| 2.2 | 2026-06-07 | Composer | 草稿 | V2.8.0 暂不纳入 essential_information、progress_calc_type |
| 2.3 | 2026-06-07 | Composer | 草稿 | completeness 恢复 has_data（0=未采集，1=必要信息已补齐） |
| 2.4 | 2026-06-07 | Composer | 草稿 | createGoal 默认 status 改为 INACTIVE |
| 2.5 | 2026-06-07 | Composer | 草稿 | API 拆平 completeness → has_data + has_diagnosis；DB 仍存 completeness JSON |
| 2.6 | 2026-06-07 | Composer | 草稿 | §4.3 API 规格补全全字段表（新增/修改/不变 + 必填/必有） |
| 2.7 | 2026-06-07 | Composer | 草稿 | API 统一截止时间字段：`target_date`/`expireTime` → `expire_time` |
| 2.8 | 2026-06-07 | Composer | 草稿 | 响应返回 `completeness` 对象（不拆平 has_data / has_diagnosis） |
| 2.9 | 2026-06-07 | Composer | 草稿 | POST/PUT 请求拆平 `has_data`；服务端组装 `completeness` 落库；GET 仍返回 `completeness` |
| 3.0 | 2026-06-07 | Composer | 草稿 | ACTIVE Goal 限额按会员/非会员区分 `maxActiveCountPerOwner` 配置 |
| 3.1 | 2026-06-07 | Composer | 草稿 | INACTIVE 创建不传 tracker_specs；激活时必传 tracker_specs 批量创建 Tracker |
| 3.2 | 2026-06-07 | Composer | 草稿 | 移除 essential_information / progress_calc_type；必要信息采集统一用 `has_data` |
| 3.3 | 2026-06-07 | Composer | 草稿 | 会员态接口更正：`GET /member/subscription` → `GET /members/me`（`/v2/member/members/me`） |
| 3.4 | 2026-06-07 | Composer | 草稿 | Owner 查询接口响应增 `nick_name`（`Owner` 模型 + GET /owners*） |
| 3.4.1 | 2026-06-08 | daisy | 草稿 | getGoalStats 路径改为 `GET /goals-stats`；owner 从 JWT 解析；响应字段 `first_created` / `active_count` |
| 3.5 | 2026-06-08 | daisy | 草稿 | 全局重命名：INACTIVE、goals-stats、completeness has_data/has_diagnosis、review 上 tracker_goal、删 tracker_action |
| 3.6 | 2026-06-08 | daisy | 草稿 | progress_type（原 value_type）；dimension API 仅 int code；§1.9 待产品确认项 |
| 3.8 | 2026-06-08 | daisy | 草稿 | `ProgressTypeEnum` 收敛为 `PROGRESS_BAR` / `PROGRESS_RATE` |
| 3.9 | 2026-06-08 | daisy | 草稿 | §4.3 补充 opensocial-tracker Swagger 变更链接 |
| 4.0 | 2026-06-08 | Composer | 草稿 | listGoals `sort` 改为枚举 `CREATED` / `PRIORITY`（原 `created_desc` 字符串） |
| 4.1 | 2026-06-08 | Composer | 草稿 | 对齐 opensocial 未提交变更：`Goal.id` 替代 `goal_id`；移除 `overall_progress`；path 定义迁至 `goals_id.yaml` |
| 4.2 | 2026-06-08 | Composer | 草稿 | API 截止时间字段 `expire_time` → `deadline`（DB 列仍为 `tracker_goal.expire_time`） |
| 4.3 | 2026-06-08 | Composer | 草稿 | 全栈统一：`tracker_goal.deadline`（列重命名）；`GoalDTO.id` 替代 `goalId`；API/Dubbo/DB 同名字段 |
| 4.4 | 2026-06-08 | Composer | 草稿 | `active_trackers_count` 仅计 `goal_id` 非空的 ACTIVE tracker |
| 4.5 | 2026-06-08 | Composer | 草稿 | `first_created` 口径：历史上首条**曾激活** Goal 的 `created`；软删后不变；从未激活 INACTIVE 不参与 |
| 4.6 | 2026-06-08 | Composer | 草稿 | ACTIVE 限额会员态改由 **edgen-tracker** 内 `KMemberReference` 查 kmember；Dubbo 不再传 `is_paid_member` |

## 目录

- [1. 需求分析](#1-需求分析)
- [2. 现有系统分析](#2-现有系统分析)
- [3. 方案架构](#3-方案架构)
- [4. 详细设计](#4-详细设计)
- [5. 非功能需求](#5-非功能需求)
- [6. 实施计划](#6-实施计划)
- [7. 验收标准](#7-验收标准)
- [8. 未来增强（可选）](#8-未来增强可选)
- [9. 待产品/研发确认项](#9-待产品研发确认项)

---

## 1. 需求分析

### 1.1 概述

- **任务类型：** feature
- **输入来源：**
  - `V2.8.0-Goal页面-V2简化版.md`（My Goals 列表 / 详情 / review / 删除）
  - `V2.8.0-Onboarding增加理财相关.md`（体检-base Onboarding → 未激活 Goal）
  - `V2.8.0-Plan页面.md`（Gate / Next step / Diagnosis / 体检报告）
  - 研发初步分析（Onboarding / Plan / Goal 三模块后端分工）
- **关联项目：** `opensocial`（API 网关）、`mixture`（偏好 / 账户 / Plaid）、`edgen-tracker`（Goal / Tracker 持久化）、`ksocial`（`social_owner_v4` 用户昵称）、`Memory 系统`（AI Ed 直写用户画像）

V2.8.0 将理财体检、未激活 Goal（todo）、激活 Goal、My Goals 管理串成一条链路。后端核心工作是：**扩展 `tracker_goal` / `tracker` 数据模型**，在 OpenSocial 暴露 **列表 / 统计 / 激活 / 软删** 接口，并承接 Onboarding 问诊数据落库（Mixture）与 AI Ed 读写契约。

### 1.2 业务目标

| 编号 | 目标 | 可度量指标 | 目标值 |
|------|------|-----------|--------|
| BG-1 | Onboarding 体检后可生成未激活 Goal | 体检完成 → INACTIVE Goal 创建成功率 | ≥ 99.5% |
| BG-2 | Plan 页可展示待激活 Goal 与体检环进度 | 有 diagnosis_content 的 Goal 列表接口 P99 延迟 | ≤ 300ms |
| BG-3 | My Goals 成为激活 Goal 唯一主场 | ACTIVE Goal 列表 / 详情 / 统计接口可用率 | ≥ 99.9% |
| BG-4 | Goal review 可更新进度与 review | review 完成后 `current_value` / `goal.review` + `review_time` 写入成功率 | ≥ 99.5% |
| BG-5 | 删除 Goal 不破坏历史 signal | 软删后 tracker_record.goal_id 保留率 | 100% |

**关联目标：** Onboarding 付费转化、Plan D7 留存、My Goals review 使用率（见各 PRD §1.2，由前端埋点验证，后端提供数据契约）。

### 1.3 核心功能与优先级

| 编号 | 名称 | 描述 | 优先级 | 关联目标 | 主责系统 |
|------|------|------|--------|---------|---------|
| F-1 | Goal 模型扩展 | `tracker_goal` 增 category / dimension / diagnosis_content / completeness / value_unit / progress_type / review / review_time / INACTIVE·DELETE 状态 | P0 | BG-1, BG-2 | edgen-tracker |
| F-2 | Goal review 字段 | `tracker_goal` 增 `review`（纯字符串）+ `review_time`（epoch ms） | P0 | BG-4 | edgen-tracker |
| F-3 | Goal 列表接口 | `GET /goals` 支持 status / has_diagnosis / dimension / category 筛选 + 分页 | P0 | BG-2, BG-3 | opensocial → edgen-tracker |
| F-4 | Goal 统计接口 | `GET /goals-stats`（owner 从 JWT 解析）返回 `first_created`、`active_count`、`active_trackers_count`；Redis 1d，miss 直查表 | P0 | BG-3 | opensocial → edgen-tracker |
| F-5 | Goal 激活 | INACTIVE → ACTIVE；`has_data=1` + **必传 `tracker_specs` 创建 Tracker** | P0 | BG-1 | AI Ed → opensocial |
| F-6 | Goal 软删除 | `status=DELETED` 级联软删下属 Tracker；`tracker_record` 保留；统计缓存失效 | P0 | BG-5 | opensocial → edgen-tracker |
| F-7 | 用户基础偏好采集 | 问诊结果映射写入 Mixture `owner_preference` 既有字段（risk_level / investment_goals / insight_style 等）；Chat 内部副本 | P0 | BG-1 | mixture + AI Ed |
| F-8 | 昵称读写 | `nick_name` 写 ksocial；Owner 查询接口返回；AI Ed 直同步 Memory 系统 | P0 | BG-1 | opensocial → ksocial；AI Ed → Memory |
| F-9 | 会员态查询 | Plan / Goal 页门禁复用现有会员接口 | P0 | BG-2 | opensocial → kmember |
| F-10 | 领域环进度 | 后端返回 Goal 的 dimension + `completeness`；环状态由前端按 16 维规则计算 | P1 | BG-2 | 前端（后端只供数） |
| F-11 | 推荐 Goal | Goal 页展示 **4 个**推荐项（dimension 优先级 + 排除已有）；预设首问进 Chat | P2 | BG-3 | @航博 @产品徐平 @前端 |
| F-12 | 理财 Metric / Tracker 模板 | 体检项 → Goal / Tracker 映射与核心指标 | P0 | BG-1, BG-4 | Engine spec + 鲁伟明/航博 |

### 1.4 用户故事

#### US-1：Onboarding 体检后生成未激活 Goal
- **角色：** 新注册用户
- **故事：** 完成小体检与诊断后，系统为我生成一条带诊断报告与初步计划的未激活 Goal，付费后可在 Plan 看到。
- **正向路径：** 选 dimension Top5 → 基础偏好采集 → 连账户 → AI 生成 diagnosis_content → `POST /goals` status=INACTIVE → Plan Next step 展示。
- **异常路径：** 非会员与会员均从 AI Ed 拿 `diagnosis_content` 展示；非会员仅屏蔽 `plan.content`；L2 lite 报告 confidence 降级。
- **边界条件：** 同 owner + request_id 幂等；同一 dimension 不重复创建 INACTIVE Goal（可选去重，见 §1.6）。

#### US-2：Plan 页查看待激活与已体检 Goal
- **角色：** 已付费 / 未付费用户
- **故事：** 我在 Plan 看到 suggested todo、checkup 环进度、已完成体检卡片。
- **正向路径：** `GET /goals?has_diagnosis=true` 一次拉全量体检项 → 前端本地筛 Next step（INACTIVE）与 Diagnosis 环进度 + 会员接口。
- **异常路径：** 列表为空 → Gate 初始态；加载失败 → toast 重试。
- **边界条件：** 已设 ACTIVE 的 todo 从 Next step 消失；已完成体检卡不管是否 ACTIVE 都展示。

#### US-3：My Goals 管理与 review
- **角色：** 有 ACTIVE Goal 的用户
- **故事：** 我在 My Goals 看统计、列表、详情，发起 chat review，删除 Goal。
- **正向路径：** stats → list ACTIVE → detail enrich_trackers → chat review → 更新 review + goal 进度。
- **异常路径：** 无 `review` → 详情页不展示引导追问；删除后 chat 历史保留。
- **边界条件：** 删除 Goal 时下属 Tracker 一并软删；`tracker_record` 历史保留。

### 1.5 技术约束

#### 显式约束

| 约束项 | 描述 | 来源 |
|--------|------|------|
| C-1 | 指标实例继续放 `tracker_goal.metrics` JSON，不建 metric_instance 表 | 既有 design_v2 |
| C-2 | Tracker 关联仅通过 `tracker.goal_id` 反查 | 既有 design_v2 |
| C-3 | `tracker_record.goal_id` 历史不改写 | Goal PRD §4.6 + 用户分析 |
| C-4 | 后端不校验 `metrics` / `diagnosis_content` JSON 结构，原样存取 | 既有约定 |
| C-5 | OpenSocial 为唯一对外 REST；edgen-tracker 仅 Dubbo | AGENTS.md |
| C-6 | Onboarding 入口为 dimension 优先级 Top5（非独立钩子枚举） | Engine §3.E + 用户确认 |
| C-9 | `owner_preference` 不新增列，V2.8 偏好复用 risk_level / investment_goals / insight_style 等既有字段 | 用户确认 |
| C-10 | 昵称同步 Memory 由 AI Ed 直写，不经 opensocial 中转 | 用户确认 |
| C-7 | 领域环六态由 Engine spec 定义，本期后端不算环，只返 Goal 维度数据 | Plan PRD §4.5 + 用户分析 |
| C-8 | 进度情绪化总结、刻度标签、推荐卡片为前端规则 | Goal PRD §4.3 |
| C-12 | Goal 主键与截止时间字段全栈统一：API / Dubbo / `tracker_goal` 均使用 `id`、`deadline`（`tracker` / `tracker_record` 外键列名仍为 `goal_id`） | 用户确认 |

#### 隐式约束（推导）

| 约束项 | 描述 | 推导依据 |
|--------|------|---------|
| IC-1 | INACTIVE Goal 不计入「进行中 goal」统计 | Plan/My Goals 文案口径 |
| IC-2 | `first_created` = 历史上**第一条曾激活过**的 Goal 的 `created`（ms）；曾激活后软删仍计入；纯 INACTIVE（从未 `batchCreateTrackers`）及未激活即删的 Goal 不参与 | 陪伴天数口径 |
| IC-3 | `countActiveByOwnerId` 需排除 INACTIVE / DELETE | 现有限额逻辑仅 ACTIVE |
| IC-4 | 激活 INACTIVE 不占用「新建 ACTIVE」配额（状态变更，走 updateGoal 校验） | 避免付费后激活失败 |
| IC-5 | ACTIVE Goal 上限按会员态区分：`maxActiveCountPerOwnerMember` / `maxActiveCountPerOwnerNonMember` | 会员权益 + 转化漏斗 |
| IC-6 | INACTIVE 创建时 `tracker_specs` 必须为 null/省略，不创建 Tracker | Onboarding 仅落 Goal；Tracker 延迟至激活 |
| IC-7 | `active_trackers_count` 仅计挂靠 Goal 的 tracker（`goal_id` 非空） | My Goals 统计口径 |

### 1.6 方案决策

#### 决策 1：Goal 状态模型

| 维度 | 方案 A：扩展 GoalStatus 枚举（推荐） | 方案 B：用 completeness 推导「未激活」 |
|------|--------------------------------------|----------------------------------------|
| 技术路线 | 新增 `INACTIVE`、`DELETED`；业务语义清晰 | 全部存 ACTIVE，靠 completeness 分支 |
| 优势 | 与 Plan PRD「todo = INACTIVE Goal」一致；筛选简单 | 不改枚举 |
| 劣势 | 需改枚举、索引统计、限额逻辑 | 列表筛选复杂；与「进行中 goal」口径冲突 |
| 风险 | 历史客户端不识新枚举 | 产品语义混乱 |
| **推荐度** | ⭐⭐⭐ | ⭐ |

**选定：** 方案 A  
**选型理由：** 用户分析、Plan PRD 均明确 INACTIVE；`GET /goals?status=INACTIVE` 为 Plan suggested 区直接依赖。  
**命名：** API 层统一 `INACTIVE`（非 `UNACTIVE`）；持久层 `tracker_goal.status` 同值。

#### 决策 2：category / dimension 存储

| 维度 | 方案 A：独立整型列 + SearchIndex（推荐） | 方案 B：塞进 metrics JSON |
|------|------------------------------------------|---------------------------|
| 技术路线 | `category`、`dimension` 为 OTS 列并入多元索引 | 仅 JSON 内字段 |
| 优势 | 支持列表筛选、环进度去重、推荐排除 | 零表变更 |
| 劣势 | 需 OTS 列变更 | 无法高效按维度查询 |
| **推荐度** | ⭐⭐⭐ | ⭐ |

**选定：** 方案 A

#### 决策 3：用户基础偏好存储

| 维度 | 方案 A：复用 `owner_preference` 既有列（推荐） | 方案 B：新增 `onboarding_profile` JSON 列 |
|------|---------------------------------------------|------------------------------------------|
| 技术路线 | 问诊偏好映射到 `risk_level` / `investment_goals` / `follow_markets` / `follow_themes` / `insight_style` 等；`POST /agents/preferences` 不变 | 新 JSON 列承载全部问诊答案 |
| 优势 | 零表结构变更；与 V2.7 onboarding 偏好链路一致 | 可原样存 Engine 全量题库 |
| 劣势 | Engine 数据类题（金额等）需 Chat 上下文承接或字段映射约定 | 冗余字段、与既有语义重复 |
| **推荐度** | ⭐⭐⭐ | ⭐ |

**选定：** 方案 A — **不新增** `onboarding_profile` 列；V2.8 问诊中的**基础偏好信息**写入既有字段；Engine §3 **数据类题**（如 `cash_balance`）由 AI Ed Chat 会话内保留，诊断生成时作为上下文输入，不落 Mixture 新列。

#### 决策 4：Goal 统计缓存

| 维度 | 方案 A：edgen-tracker Redis 1 天缓存（推荐） | 方案 B：每次实时 COUNT |
|------|-----------------------------------------------|------------------------|
| 技术路线 | `goal:stats:{ownerId}` TTL=86400；写操作 evict | OTS 多元索引聚合 |
| 优势 | 满足用户「缓存 1day」；My Goals 首屏轻量 | 绝对实时 |
| 劣势 | 短暂不一致 | 列表页频繁 COUNT 成本 |
| **推荐度** | ⭐⭐⭐ | ⭐⭐ |

**选定：** 方案 A；缓存 miss 时直查 `tracker_goal` + `tracker` 计算三字段后写入 Redis（TTL 86400s）；写操作 evict。

#### 决策 5：删除 Goal 时 Tracker 处理

| 维度 | 方案 A：Goal 软删时级联软删 Tracker（推荐） | 方案 B：Goal 与 Tracker 分离删除（DETACH） |
|------|---------------------------------------------|------------------------------------------|
| 技术路线 | `PUT /goals/{id}` `status=DELETED` 时，下属 tracker 一律 `status=DELETE` | 需 `tracker_action` 区分保留/删除 Tracker |
| 优势 | 语义简单；删除 Goal 后无游离 Tracker；`updateGoal` 无需额外字段 | 可保留独立 Tracker |
| 劣势 | 删除 Goal 即失去关联 Tracker | 接口与产品流程更复杂 |
| **推荐度** | ⭐⭐⭐ | ⭐ |

**选定：** 方案 A；**不**再提供 `tracker_action`。`tracker_record.goal_id` 仍保留历史关联。  
**产品待确认（PC-2）：** 删除后若用户仍需 Tracker，是否引导单独新建 Tracker、二次确认文案与入口 — @产品徐平。

#### 决策 6：ACTIVE Goal 创建限额（会员 / 非会员）

| 维度 | 方案 A：配置项区分会员与非会员（推荐） | 方案 B：统一上限 |
|------|----------------------------------------|------------------|
| 技术路线 | `tracker.goal.maxActiveCountPerOwnerMember` / `maxActiveCountPerOwnerNonMember` 两套配置；校验时按会员态取 max | 沿用现网单一 `maxActiveCountPerOwner` |
| 优势 | 非会员可设更低上限驱动付费；会员权益可配置更高配额 | 实现简单 |
| 劣势 | opensocial 需解析会员态并传入 Dubbo | 无法差异化运营 |
| **推荐度** | ⭐⭐⭐ | ⭐ |

**选定：** 方案 A

**配置（`TrackerProperties.GoalProperties`，Nacos 可热更新）：**

| 配置项 | 默认值（草案） | 说明 |
|--------|---------------|------|
| `tracker.goal.maxActiveCountPerOwnerMember` | `20` | 付费会员（Complete）单用户 `status=ACTIVE` Goal 上限 |
| `tracker.goal.maxActiveCountPerOwnerNonMember` | `3` | 非会员单用户 `status=ACTIVE` Goal 上限 |
| `tracker.goal.maxInactiveCountPerOwner` | `16` | `status=INACTIVE` Goal 上限（**不区分**会员态） |

> 现网 `maxActiveCountPerOwner` 迁移为 **会员** 配置项；非会员新增独立配置。具体数值上线前产品确认。

**会员态解析（限额校验链路）：**

```mermaid
sequenceDiagram
    participant APP as 客户端
    participant OS as opensocial
    participant ET as edgen-tracker
    participant MB as kmember

    APP->>OS: POST/PUT /goals
    OS->>ET: createGoal / updateGoal（Dubbo）
    ET->>MB: RemoteMemberService.getMember(ownerId)<br/>（KMemberReference，同源 GET /members/me）
    MB-->>ET: MemberUserResponse
    ET->>ET: isPaidMember = Active && !isFree<br/>validate*GoalLimit(ownerId)
```

- **edgen-tracker** 在 `createGoal`（`status=ACTIVE`）/ `updateGoal`（`INACTIVE→ACTIVE`）限额校验前，经既有 **`KMemberReference`** Dubbo 查询 kmember，解析是否付费会员。
- **判定口径：** `MemberStatus.isActivePaidMember` — `MemberUserStatus.Active` 且 `!member.isFree()`（与现网 pipeline `isVipMember` 一致）。
- **缓存：** `KMemberReference` Redis `MEMBER_STATUS`；kmember 调用失败或空响应 → 按**非会员**限额（保守策略）。
- **opensocial** `GoalApiDelegate` **不再**查询 kmember 或向 Dubbo 传 `is_paid_member`；S2S（AI Ed 等）直连 Dubbo 时由 edgen-tracker 自行解析。

**校验触发点：**

| 操作 | 校验 | 计数口径 |
|------|------|---------|
| `createGoal` + `status=INACTIVE`（默认） | `validateInactiveGoalLimit` | `count(status=INACTIVE)` |
| `createGoal` + `status=ACTIVE` | `KMemberReference` → `validateActiveGoalLimit(ownerId)` | `count(status=ACTIVE)` |
| `updateGoal` + `status→ACTIVE`（含 INACTIVE 激活） | 同上 | 同上；**不走** createGoal 新建路径 |
| `updateGoal` 其他字段 | 不限额 | — |

**超限错误码：** 均为 `GOAL_COUNT_LIMIT_EXCEEDED`（ACTIVE）/ `GOAL_INACTIVE_LIMIT_EXCEEDED`（INACTIVE）；响应 `msg` 可区分会员引导文案（opensocial 层）。

#### 决策 7：Tracker 创建时机（INACTIVE vs 激活）

| 维度 | 方案 A：INACTIVE 不建 Tracker，激活时创建（推荐） | 方案 B：创建 Goal 时同步 batchCreateTrackers |
|------|---------------------------------------------------|-----------------------------------------------|
| 技术路线 | `createGoal(INACTIVE)` 时 `tracker_specs=null`，跳过 `batchCreateTrackers`；`updateGoal` 激活时必传 `tracker_specs` 并创建 | 与现网一致，Onboarding 即挂 Tracker |
| 优势 | 未激活 Goal 无冗余 Tracker；与「todo 未开始执行」语义一致 | 一次请求完成 |
| 劣势 | 激活请求需携带 tracker 模板 | INACTIVE 阶段产生无效 Tracker |
| **推荐度** | ⭐⭐⭐ | ⭐ |

**选定：** 方案 A

| 阶段 | `tracker_specs` | 服务端行为 |
|------|----------------|-----------|
| `POST /goals` + `INACTIVE` | **必须为 null / 省略** | 仅保存 Goal；**不**调用 `batchCreateTrackers` |
| `POST /goals` + `ACTIVE`（直建） | **必填**（≥1 条） | 保存 Goal + `batchCreateTrackers`（现网行为） |
| `PUT /goals` + `INACTIVE→ACTIVE` | **必填**（≥1 条） | 更新 Goal 状态/字段 + `batchCreateTrackers` |
| `PUT /goals` + 已 ACTIVE Goal | 可选 | 非空时删旧 ACTIVE/STOP tracker 并重建（现网行为） |

> INACTIVE 创建时若传入非空 `tracker_specs` → `GOAL_INVALID_REQUEST`。

### 1.7 风险分析

| 风险 | 概率 | 影响 | 缓解措施 |
|------|------|------|---------|
| R-1：Engine spec 16 维枚举与前端硬编码不一致 | 低 | 环进度错误 | §4.1.3 已冻结全表；前端内置或可选 `GET /meta/checkup-dimensions` |
| R-2：INACTIVE 纳入 active 限额导致无法创建 | 低 | 付费后激活失败 | 限额仅计 ACTIVE；INACTIVE 单独上限；激活走 updateGoal + 会员态限额 |
| R-6：会员态与限额配置不一致 | 中 | 非会员误享会员配额或激活被拒 | edgen-tracker `KMemberReference` 统一查 kmember；kmember 失败按非会员；配置分 member/nonMember 两项 |
| R-3：diagnosis_content 体积过大 | 中 | OTS 列限制 | 单字段 ≤ 64KB；超大 plan 只存摘要 + chat 全文 |
| R-4：stats 缓存与删除不同步 | 低 | 顶部数字短暂不准 | 所有 Goal/Tracker 写操作 evict stats |
| R-5：Engine 偏好题 → owner_preference 字段映射漂移 | 中 | 偏好落库错误 / 复用失败 | @航博 @占鑫 冻结 GAP-9 映射表 |

### 1.8 缺口分析

| 编号 | 类型 | 描述 | 严重程度 | 当前结论 |
|------|------|------|---------|---------|
| GAP-1 | ~~缺失~~ | 16 个 direction_dimension 完整枚举 | — | ✅ 已冻结于 §4.1.3（对齐 Engine §3 + `financial-planner-global-analysis` §4.1） |
| GAP-2 | 缺失 | 理财相关 metric_key / tracker 模板 | 高 | F-12 依赖鲁伟明；`metrics` 在创建 INACTIVE 时写入；**`tracker_specs` 在激活时**由 AI 按模板填充并创建 |
| GAP-4 | 模糊 | review 写入时机 | 中 | Chat review 时 AI Ed `PUT /goals/{id}` 写 `review` + `review_time`；signal 触发可选更新 `current_value` |
| GAP-5 | 矛盾 | Goal PRD 仅 `active` 状态 vs 用户分析 INACTIVE | 高 | **以 V2.8.0 三 PRD + 用户分析为准**，扩展状态 |
| GAP-6 | 缺失 | Memory 系统昵称写入契约 | 低 | ksocial：`POST /v2/owners/{ownerId}/setting`；Memory：**AI Ed 直写**（不经 opensocial） |
| GAP-9 | 缺失 | Engine 问诊题 → `owner_preference` 字段映射表 | 中 | @航博 @占鑫 按体检项输出映射；偏好题落库，数据题留 Chat |
| GAP-7 | ~~缺失~~ | 16 维完整枚举 ID | — | ✅ 同 GAP-1，见 §4.1.3 |
| GAP-8 | 缺失 | 理财 metric / tracker 模板 | 高 | @鲁伟明 提供数据侧；@航博 @占鑫 出 goal+指标+tracker 映射 |

### 1.9 待产品/研发确认项

> 以下事项**尚未冻结**，实现前需相关方签字确认；详见 [§9](#9-待产品研发确认项)。

| 编号 | 主题 | 待确认内容 | 相关方 | 技术侧当前口径 |
|------|------|-----------|--------|---------------|
| PC-1 | Goal 页 **4 个推荐 Goal** | @航博 研究当前能力可支持哪些推荐场景；为每个推荐项给出**预设首问**文案，供前端点击进入 Chat 时携带 | @航博 @产品徐平 @前端 | 推荐数据源仍可为 Engine dimension 优先级；具体 4 项与首问文案待输出 |
| PC-2 | 删除 Goal 与 Tracker | 删除 Goal 时 Tracker **必须**一并软删（否则无业务意义）。若用户仍需原 Tracker 能力，产品确认：是否引导**单独新建 Tracker**、删除二次确认文案与入口如何改 | @产品徐平 | 技术已定：`PUT /goals/{id}` `status=DELETED` 级联 `tracker.status=DELETE`（§决策 5） |

---

## 2. 现有系统分析

### 2.1 技术栈

| 系统 | 技术栈 | 本需求角色 |
|------|--------|-----------|
| opensocial | Java 17, Spring Boot, OpenAPI, Dubbo 网关 | 对外 REST；聚合 member / mixture / tracker / ksocial |
| edgen-tracker | Java, OTS (TableStore), Dubbo, Redis | `tracker_goal` / `tracker` / `tracker_record` 持久化 |
| mixture | Java, OTS, Dubbo | `owner_preference`；Position / Plaid 账户（@鲁伟明） |
| ksocial | Java, OTS, Dubbo | `social_owner_v4` 用户主数据；本期增 `nick_name` |
| Memory 系统 | 独立用户画像服务 | AI Ed **直写**昵称等画像；opensocial 不中转 |

### 2.2 已有能力（Reference Map）

| 能力 | 参考实现 | 缺口 |
|------|---------|------|
| 创建 Goal | `POST /goals` → `IRemoteGoalService#createGoal` | 无 status=INACTIVE、无新字段 |
| 查询 Goal | `GET /goals/{id}?enrich_trackers=true` | 无列表、无 stats |
| 更新 Goal | `PUT /goals/{id}` | 无软删 tracker 分支、无激活专用字段 |
| Goal 表 | `GoalDO` @ `tracker_goal` | 无 category/dimension/diagnosis_content 等 |
| Goal 状态 | `ACTIVE \| COMPLETED` | 无 INACTIVE / DELETED；V2.8.0 不使用 FAILED |
| Tracker 列表 | `IRemoteTrackerService#listTrackersByOwner` | 可复用于 stats 中 tracker 计数 |
| Active Goal 计数 | `GoalRepository#countActiveByOwnerId` | 需扩展 stats 维度 |
| 用户偏好 | `OwnerPreferenceDO` + `POST/GET /agents/preferences` | **无表变更**；复用 risk_level / investment_goals / insight_style 等 |
| 用户昵称 | `OwnerDO` @ `social_owner_v4` | 新增 `nick_name` 列；**查询**经 Owner 相关 GET 接口返回 |
| Owner Setting | `POST /owners/{owner_id}/setting` | 扩展 request body 增 `nick_name`；响应 `Owner` 回传 |
| 会员查询 | `GET /v2/member/members/me`（opensocial-member `getMember`） | Plan / Goal 页直接复用 |

### 2.3 关键集成点

```mermaid
graph LR
    FE[App / AI Ed] --> OS[opensocial]
    OS --> ET[edgen-tracker]
    OS --> MX[mixture]
    OS --> KS[ksocial]
    OS --> MB[kmember]
    AI[AI Ed Chat] --> OS
    AI --> MEM[Memory 系统]
```

---

## 3. 方案架构

### 3.1 高层设计

V2.8.0 后端按 **「一次体检 → 一条 INACTIVE Goal → 激活为 ACTIVE Goal → My Goals 管理」** 组织：

1. **Onboarding 阶段：** 用户选 dimension Top5 → AI Ed 写基础偏好至 Mixture 既有字段 → 生成 diagnosis_content → `createGoal(INACTIVE)`。
2. **Plan 阶段：** 前端 `listGoals` + `member` + 本地环规则渲染。
3. **激活阶段：** AI Ed 完成必要信息采集 → `updateGoal` 设 `has_data=1`、`status=ACTIVE`、current/target + **`tracker_specs` 创建 Tracker**。
4. **My Goals 阶段：** `stats` + `listGoals(ACTIVE)` + `getGoal(enrich)` + review 更新 `goal.review` / `review_time`。

```mermaid
graph TB
    subgraph 客户端
        APP[App]
        AED[AI Ed]
    end

    subgraph opensocial
        GAPI[Goal API]
        MAPI[Member API]
        PAPI[Profile API]
        XAPI[Mixture Proxy]
    end

    subgraph edgen_tracker
        GS[GoalService]
        TS[TrackerService]
        GR[(tracker_goal)]
        TR[(tracker)]
    end

    subgraph mixture
        OP[(owner_preference)]
        POS[Position/Plaid]
    end

    APP --> GAPI
    APP --> MAPI
    AED --> GAPI
    AED --> XAPI
    AED --> PAPI
    GAPI --> GS
    GS --> GR
    GS --> TS
    TS --> TR
    XAPI --> OP
    XAPI --> POS
```

### 3.2 核心时序

> 对外 REST 前缀：`/v2/tracker/goals*`（Goal）、`/v2/agents/preferences`（用户基础偏好）、`/v2/owners/{ownerId}/setting`（昵称）。下文简写为 `/goals` 等，实现时带完整前缀。

#### 3.2.1 Onboarding Goal 模块 — 全流程

```mermaid
sequenceDiagram
    autonumber
    participant U as 用户
    participant APP as App 前端
    participant AED as AI Ed
    participant OS as opensocial
    participant KS as ksocial
    participant MEM as Memory 系统
    participant MX as mixture
    participant MB as kmember
    participant ET as edgen-tracker

    Note over U,ET: Step 0 — Ed 称呼（Nice to meet you）
    U->>APP: 输入 nickName
    APP->>OS: POST /owners/{ownerId}/setting {nick_name}
    OS->>KS: Dubbo updateOwner(nick_name)
    KS-->>APP: 200 OK
    APP->>AED: 通知昵称已设置
    AED->>MEM: 直写用户昵称（不经 opensocial）
    Note right of AED: Memory 同步由 AI Ed 负责

    Note over U,ET: Step 1 — dimension Top5 选择
    U->>APP: 选择 Top5 dimension 之一
    Note right of APP: 5 个选项 = Engine §3.E<br/>优先级前 5 的 dimension<br/>选中值写入后续 Goal.dimension

    Note over U,ET: Step 2 — 用户基础偏好采集
    U->>APP: 回答问诊（偏好题 + 数据题）
    APP->>AED: 透传答案
    AED->>OS: POST /agents/preferences {risk_level, investment_goals,<br/>insight_style, follow_markets, ...}
    OS->>MX: 写入 owner_preference 既有字段
    Note right of AED: 偏好题 → Mixture 既有列<br/>数据题（金额等）→ Chat 上下文

    Note over U,ET: Step 3/4 — 账户连接
    alt Plaid 主路径
        APP->>MX: Plaid 授权 + 账户同步
        Note right of MX: @鲁伟明 数据链接与 Position
    else 降级上传 / EDGEN_AI 账户
        APP->>MX: 上传 OCR / 创建 EDGEN_AI 账户
        Note right of MX: @鲁伟明
    end

    Note over U,ET: Step 5 — Goal 信息采集（Chat）
    U->>AED: 按选中体检项继续对话
    Note right of AED: @航博 @占鑫 goal 字段采集

    Note over U,ET: Step 6 — 诊断 + 初步计划
    AED->>MB: GET 会员态（是否 Complete）
    MB-->>AED: is_paid
    AED->>AED: 生成 diagnosis_content + plan + metrics
    Note right of AED: @航博 @占鑫 诊断引擎 + 会员门禁

    Note over U,ET: Step 7 — 存储未激活 Goal
    AED->>OS: POST /goals {status:INACTIVE, category, dimension,<br/>diagnosis_content, has_data:0, metrics}
    Note right of OS: tracker_specs=null，不创建 Tracker
    OS->>ET: createGoal（仅 Goal）
    ET-->>OS: id
    OS-->>AED: Goal

    Note over U,ET: Step 8 — 诊断展示（数据源：AI Ed）
    AED-->>APP: 下发 diagnosis_content {issues, plan}
    Note right of AED: 会员 / 非会员统一由 AI Ed 提供展示数据<br/>（Step 7 已持久化至 Goal，回看时可从 Goal 读）

    alt 非会员
        APP->>U: 展示 issues + plan.title + plan.plan_list
        Note right of APP: plan.content 屏蔽（模糊 / Unlock）<br/>@航博 @占鑫 前端实现
    else 会员
        APP->>U: 完整展示 issues + plan（含 plan.content）
        Note right of APP: Chat 报告卡 / Plan F5 均可展示全文
    end

    Note over U,ET: Step 10 — 激活 Goal（付费后 / Set this goal）
    U->>AED: 补全必要信息 + metric 当前/目标值
    AED->>OS: PUT /goals/{id} {status:ACTIVE,<br/>has_data:1, tracker_specs,<br/>current_value, target_value, value_unit, progress_type}
    OS->>ET: updateGoal + batchCreateTrackers
    ET-->>AED: Goal ACTIVE
```

**职责分工（Onboarding）**

| 步骤 | 能力 | 主责 | 协作 | 接口 / 存储 |
|------|------|------|------|------------|
| 0 | Ed 称呼 nickName | 前端 + AI Ed | opensocial、ksocial、Memory 系统 | ksocial：`POST /v2/owners/{ownerId}/setting`；Memory：**AI Ed 直写** |
| 1 | dimension Top5 选择 | @占鑫 前端 | 产品 / Engine | 选项即 dimension 优先级 Top5；选中 → 后续 `Goal.dimension` |
| 2 | 基础偏好采集 | AI Ed | mixture | `POST /v2/agents/preferences` → `risk_level` / `investment_goals` / `insight_style` 等既有字段 |
| 3 | Plaid / 账户 | @鲁伟明 | mixture | Position / Plaid 既有链路 |
| 4 | EDGEN_AI 账户 | @鲁伟明 | mixture | 账户创建与数据存储 |
| 5 | Goal 信息采集 | @航博 @占鑫 | AI Ed Chat | Chat 内部状态 |
| 6 | 诊断 + 计划 | @航博 @占鑫 | kmember | 查会员 + 生成 `diagnosis_content` |
| 7 | 存 INACTIVE Goal | AI Ed | opensocial → edgen-tracker | `POST /v2/tracker/goals` |
| 8 | 诊断展示 | AI Ed → 前端 | @航博 @占鑫 | 统一从 AI Ed 拿 `diagnosis_content`；非会员仅屏蔽 `plan.content` |
| 10 | 激活 Goal | AI Ed | opensocial → edgen-tracker | `PUT /v2/tracker/goals/{id}` |
| — | 理财 metric / tracker | @鲁伟明 | @航博 @占鑫 | 创建 INACTIVE 写 `metrics`；**激活**时写 `tracker_specs` 并创建 Tracker |

---

#### 3.2.2 Plan Goal 模块 — 会员 / 非会员分支

```mermaid
sequenceDiagram
    autonumber
    participant U as 用户
    participant APP as App 前端
    participant OS as opensocial
    participant MB as kmember
    participant ET as edgen-tracker
    participant AED as AI Ed

    U->>APP: 进入 Plan Tab
    APP->>OS: GET /v2/member/members/me
    OS->>MB: Dubbo getMember
    MB-->>OS: MemberResponse
    OS-->>APP: is_paid

    APP->>OS: GET /goals?has_diagnosis=true
    OS->>ET: listGoals
    ET-->>APP: goals[]（全量体检项数据）
    Note right of APP: 每条含 category, dimension, status,<br/>completeness{has_diagnosis, has_data},<br/>diagnosis_content（JSON 报告）

    alt 非会员
        alt goals[] 为空
            APP->>U: Gate 初始态 / 引导 Start checkup
        else goals[] 非空
            APP->>AED: 获取 / 同步 diagnosis_content 展示
            AED-->>APP: diagnosis_content {issues, plan}
            APP->>U: 展示 issues + plan.title + plan_list
            Note right of APP: plan.content 屏蔽；Gate 已体检态 / 模糊报告同规则
        end
    else 会员
        Note over APP: Next step — suggested for you
        APP->>APP: 本地筛选 status=INACTIVE
        APP->>U: Next step todo 卡 + Set this goal

        Note over APP: Diagnosis — checkup 环 + Your check-ups
        APP->>APP: 本地计算 4 领域环进度
        Note right of APP: 输入：goals[].category + completeness<br/>规则：见 §4.8.1
        APP->>APP: 16 维 − goals[].dimension = 未完成体检卡
        APP->>U: 环 + 未完成卡 + 已完成卡（View report / Tell Ed）

        U->>APP: 点击 Set this goal / View report
        alt Goal.status = INACTIVE
            APP->>AED: 进入 Chat
            AED->>U: 引导看报告 + 收集信息激活
            Note right of AED: @航博 @占鑫
        else Goal.status = ACTIVE
            APP->>AED: 进入 Chat
            AED->>U: 直接沟通推进 Goal
        end
    end
```

**职责分工（Plan）**

| 模块 | 能力 | 主责 | 接口 |
|------|------|------|------|
| Gate 判定 | is_paid × has_checkup | 前端 | kmember + `GET /goals?has_diagnosis=true`（是否为空） |
| Next step suggested | INACTIVE + diagnosis | 前端 | 同上接口一次拉取，**本地筛** `status=INACTIVE` |
| Diagnosis 环进度 | 4 环六态 | 前端（规则） | 同上 `goals[]`，按 `category` + 完成度字段本地算，见 §4.8.1 |
| 未完成体检卡 | 16 维差集 | 前端 | §4.1.3 全量表 − `goals[].dimension` |
| 已完成体检卡 | View report / Tell Ed | 前端 + AI Ed | `diagnosis_content.report_summary_headline` |
| Chat 分支 | INACTIVE vs ACTIVE | @航博 @占鑫 | goal.status 驱动 Ed 话术 |

---

#### 3.2.3 My Goals 模块 — 统计 / 列表 / 详情 / Review / 删除

```mermaid
sequenceDiagram
    autonumber
    participant U as 用户
    participant APP as App 前端
    participant OS as opensocial
    participant ET as edgen-tracker
    participant AED as AI Ed

    Note over U,ET: 列表页
    U->>APP: 进入 My Goals
    par 并行
        APP->>OS: GET /goals-stats
        Note right of OS: owner_id 从 JWT 解析
        OS->>ET: getGoalStats
        alt Redis 缓存命中
            ET-->>APP: first_created, active_count,<br/>active_trackers_count
        else 缓存未命中
            ET->>ET: 查 tracker_goal + tracker 计算三字段
            ET->>ET: 写入 Redis TTL 1d
            ET-->>APP: first_created, active_count,<br/>active_trackers_count
        end
        APP->>OS: GET /goals?status=ACTIVE
        ET-->>APP: active goals[]
    end
    APP->>APP: 渲染卡片：进度条 + value_unit/progress_type
    Note right of APP: 列表卡片仅进度条 + 刻度；情绪化总结在详情页 §4.8.2

    Note over U,ET: 详情页 — We walk through together
    U->>APP: 点击 Goal 卡片
    APP->>OS: GET /goals/{id}?enrich_trackers=true
    ET-->>APP: goal（created, current/target, deadline,<br/>review, review_time）+ trackers[]

    APP->>APP: ① 进度情绪化总结（前端规则 §4.8.2）
    Note right of APP: 输入：goal.created + 当前进度% + deadline<br/>按档位选 i18n 文案池，后端不参与

    APP->>APP: ② 进度评价 + 引导追问（§4.8.3）
    Note right of APP: 读 goal.review 非空则出本段

    APP->>U: 陪伴模块（①②）+ Tracker 列表 + 跟 Ed 聊聊 CTA

    Note over U,ET: Chat Review
    U->>AED: 从 CTA 进入 Chat review

    Note over U,ET: 删除 Goal
    U->>APP: 三点菜单 → 删除
    APP->>OS: PUT /goals/{id} {status:DELETED}
    Note right of ET: goal.status=DELETED；<br/>下属 tracker 级联 status=DELETE；<br/>tracker_record.goal_id 保留
    ET->>ET: 删除 evict goal:stats:{ownerId}
    APP->>U: 回列表页，重新统计刷新
```

**职责分工（My Goals）**

| 模块 | 能力 | 主责 | 接口 |
|------|------|------|------|
| 1.1 陪伴天数 | `first_created` | 前端 | `GET /goals-stats` → 前端算 `today - first_created` |
| 1.2 进行中 goal 数 | `active_count` | 后端 stats | 同上；`tracker_goal.status=ACTIVE` |
| 1.3 进行中 tracker 数 | `active_trackers_count` | 后端 stats | 同上；`tracker.status=ACTIVE` 且 `goal_id` 非空 |
| 2.x 列表卡片 | 进度 + 指标 | 前端 | `GET /goals?status=ACTIVE`；卡片配图由前端按 `dimension`/`category` 本地映射 |
| 3.x 详情 — 情绪化总结 | 创建时间 + 进度 + deadline → i18n 文案 | 前端 §4.8.2 | `GET /goals/{id}?enrich_trackers=true` 读 goal 字段 |
| 3.x 详情 — 进度评价+追问 | `review` 字符串 |  | 同上，读 `goal.review` |
| 3.3 review 更新 | review + review_time + 进度 | @航博 @占鑫 AI Ed | `PUT /goals/{id}` |
| 4.x 删除 | 软删 Goal + 级联删 Tracker | 前端 | `PUT /goals/{id}` `status=DELETED` |
| 4.x 推荐 Goal（4 项） | 预设首问 + dimension | @航博 @产品徐平 @前端 | 见 §4.8.5、PC-1；点击带首问进 Chat |
---

#### 3.2.4 激活 Goal（Set this goal 专项）

```mermaid
sequenceDiagram
    participant U as 用户
    participant AED as AI Ed
    participant OS as opensocial
    participant ET as edgen-tracker

    U->>AED: Set this goal / 补全信息
    AED->>AED: 收集必要信息 + metric 当前/目标值 + tracker 模板
    AED->>OS: PUT /goals/{id}
    Note right of OS: status=ACTIVE<br/>has_data=1<br/>tracker_specs（必填）<br/>current_value / target_value<br/>value_unit / progress_type
    OS->>ET: updateGoal + batchCreateTrackers
    ET-->>OS: Goal ACTIVE
    OS-->>AED: Goal
    AED->>U: 引导进入 My Goals / 继续 Chat
```

---

#### 3.2.5 My Goals — Review 更新 review

```mermaid
sequenceDiagram
    participant U as 用户
    participant AED as AI Ed
    participant OS as opensocial
    participant ET as edgen-tracker

    U->>AED: 从详情页进入 chat review
    AED->>AED: 收集事实 + portfolio
    AED->>OS: POST /tracker_records
    AED->>OS: PUT /goals/{id} {review, review_time, current_value?}
    Note right of OS: review 纯字符串（建议 ≤20 字）；<br/>review_time=本次 review 时间（epoch ms）
    OS->>ET: createRecord + updateGoal
    AED->>U: chat 内 4 段 review 结论
```

### 3.3 影响分析

| 维度 | 说明 |
|------|------|
| **侵入性** | edgen-tracker：`GoalDO` +10 列（含 `review` / `review_time`）、新增 listGoals/getGoalStats；opensocial：OpenAPI 增 2 端点 + `Owner` 模型增 `nick_name` + Owner GET 响应扩展；mixture：**无表变更**（复用 preference 既有列）；ksocial：`OwnerDO` +1 列 `nick_name` |
| **兼容性** | 旧 Goal 无新字段 → API 返回 null/省略；旧客户端不识 INACTIVE 需版本门禁；`/owners/{id}/setting` 仅增可选字段 `nick_name`；Owner 查询增可选 `nick_name`，未设置则省略 |
| **风险** | OTS 加列 + **`expire_time`→`deadline` 列重命名**需迁移；`GoalStatusEnum` 扩展需前后端同步发版 |

---

## 4. 详细设计

### 4.1 枚举与常量

#### 4.1.1 GoalStatus（扩展）

| 值 | 含义 | 计入进行中 Goal | 计入历史创建数 | 可转迁 |
|----|------|----------------|---------------|--------|
| `INACTIVE` | 已体检待激活 | 否 | 是 | → ACTIVE, DELETED |
| `ACTIVE` | 推进中 | 是 | 是 | → COMPLETED, DELETED |
| `COMPLETED` | 已完成 | 否 | 是 | — |
| `DELETED` | 用户软删 | 否 | 是 | 不可恢复 |

> V2.8.0 **不使用 `FAILED`**。本期状态集：`INACTIVE` / `ACTIVE` / `COMPLETED` / `DELETED`；`COMPLETED` 后端保留枚举值，前端本期不暴露。  
> **`createGoal` 默认 status = `INACTIVE`**；需直接创建进行中 Goal 时显式传 `ACTIVE`。

#### 4.1.2 GoalCategory（4 领域环）

对齐 `edgen-diagnosis-engine-spec` §1.1 / Plan PRD §4.5.1。

| code | 枚举值 | 展示名（EN） |
|------|--------|-------------|
| `1` | `FINANCIAL_SECURITY` | Financial Security |
| `2` | `CASH_OPTIMIZATION` | Cash Optimization |
| `3` | `WEALTH_BUILDING` | Wealth Building |
| `4` | `LIFE_DECISIONS` | Life Decisions |

**持久化：** `tracker_goal.category` 存 **int code**（1–4）。  
**API：** OpenAPI 暴露字符串枚举 `GoalCategoryEnum`（与上表枚举值一致）；网关层与 Dubbo DTO 互转 code ↔ enum。

```java
// edgen-tracker-common — GoalCategory.java（新增）
public enum GoalCategory {
    FINANCIAL_SECURITY(1),
    CASH_OPTIMIZATION(2),
    WEALTH_BUILDING(3),
    LIFE_DECISIONS(4);

    private final int code;

    GoalCategory(int code) { this.code = code; }

    public int getCode() { return code; }

    @JsonValue
    public String getValue() { return name(); }  // API: "FINANCIAL_SECURITY"

    @JsonCreator
    public static GoalCategory fromValue(String value) { /* name() 匹配 */ }

    public static GoalCategory fromCode(int code) { /* 1–4 匹配 */ }
}
```

```yaml
# opensocial — GoalCategoryEnum.yaml（新增）
type: string
enum:
  - FINANCIAL_SECURITY
  - CASH_OPTIMIZATION
  - WEALTH_BUILDING
  - LIFE_DECISIONS
description: Goal domain ring category; persisted as int code 1–4 in tracker_goal.category
```

#### 4.1.3 GoalDimension（16 体检项）

对齐 `edgen-diagnosis-engine-spec` §3 / `financial-planner-global-analysis` §4.1。

**编码规则：**

- **code（int）：** `{模块序号}×100 + 子项序号` — 如 Cash-3 → `103`，Invest-1 → `301`，Housing-2 → `402`
- **API / DB 唯一标识：** 仅使用 **int code**（如 `103`）；**不**对外暴露 `CASH_3_IDLE_CASH` 等英文字符串枚举
- **文档标识：** Engine 原文 `Cash-3`、`Tax-1` 等（Onboarding / Plan 文案、产品文档引用）
- **sort：** Engine 全局推荐优先级（1 = 最高）；Onboarding Top5 = sort 1–5
- **category：** 映射 §4.1.2 `GoalCategory` 枚举

**全量维度表（16 项）：**

| sort | 文档标识 | code | 名称（CN） | 描述 | category |
|------|---------|------|-----------|------|----------|
| 1 | Cash-3 | `103` | 闲钱偷懒 | 现金中有多少趴在低息账户、未被有效配置增值 | `CASH_OPTIMIZATION` |
| 2 | Tax-1 | `201` | 免税空间没用满 | IRA/HSA/401(k) 等免税账户额度是否充分利用 | `WEALTH_BUILDING` |
| 3 | Invest-1 | `301` | 持仓过度集中 | 单一持仓占比是否过高、组合是否过度押注个别标的 | `WEALTH_BUILDING` |
| 4 | Housing-1 | `401` | 能不能买得起 | 按当前收入与现金，目标城市房价是否在可负担区间 | `LIFE_DECISIONS` |
| 5 | Cash-1 | `101` | 失业撑多久 | 若收入中断，现有现金可支撑多少个月的固定支出 | `FINANCIAL_SECURITY` |
| 6 | Invest-3 | `303` | 雇主敞口 | 工资收入与投资组合是否过度集中在同一雇主/公司 | `WEALTH_BUILDING` |
| 7 | Cash-2 | `102` | 应急金缺口 | 应急金规模是否达到安全线、安全网是否足够 | `FINANCIAL_SECURITY` |
| 8 | Housing-2 | `402` | 首付准备度 | 距离目标房产首付还差多少、筹备进度如何 | `LIFE_DECISIONS` |
| 9 | Invest-2 | `302` | 配置不匹配 | 当前资产配置是否与风险偏好和投资期限匹配 | `WEALTH_BUILDING` |
| 10 | Tax-2 | `202` | RSU 预扣不足 | RSU/股权 vest 时预扣税是否充足、是否存在补税缺口 | `WEALTH_BUILDING` |
| 11 | Cash-5 | `105` | 存钱率 | 税后收入中有多少比例被持续存下、储蓄习惯是否健康 | `CASH_OPTIMIZATION` |
| 12 | Cash-4 | `104` | 低息债 vs 投资 | 低息房贷/学贷应提前偿还还是拿去投资更划算 | `CASH_OPTIMIZATION` |
| 13 | Cash-6 | `106` | 支出漂移 | 支出是否悄然上升、预算是否失控或存在隐性漏损 | `CASH_OPTIMIZATION` |
| 14 | Housing-3 | `403` | 该租还是买 | 在当前市场与个人现金流下，租房 vs 买房哪个更合算 | `LIFE_DECISIONS` |
| 15 | Cash-7 | `107` | 自雇稳定性 | 收入不稳定时（freelancer/自雇）现金流与储备是否可持续 | `FINANCIAL_SECURITY` |
| 16 | Tax-3 | `203` | 报税优化动作 | 年底前还有哪些可执行的节税/税务优化动作 | `LIFE_DECISIONS` |

**按 category 分组（环进度 `N_total`）：**

| category | 含 dimension 数 | 包含项 |
|----------|----------------|--------|
| `FINANCIAL_SECURITY` | 3 | Cash-1, Cash-2, Cash-7 |
| `CASH_OPTIMIZATION` | 4 | Cash-3, Cash-4, Cash-5, Cash-6 |
| `WEALTH_BUILDING` | 5 | Tax-1, Tax-2, Invest-1, Invest-2, Invest-3 |
| `LIFE_DECISIONS` | 4 | Housing-1, Housing-2, Housing-3, Tax-3 |

**Onboarding Top5（sort 1–5）：** 即 Cash-3 / Tax-1 / Invest-1 / Housing-1 / Cash-1；前端 dimension 选择列表按 `sort` 升序取前 5 项。

**持久化：** `tracker_goal.dimension` 存 **int code**（101–403）。  
**API：** 请求/响应 `dimension` 字段为 **integer**（合法值见上表 code 列）；opensocial 与 Dubbo **直传 int**，不做字符串枚举转换。

```java
// edgen-tracker-common — GoalDimension.java（服务端内部校验，不暴露给 API）
public enum GoalDimension {
    CASH_3_IDLE_CASH(103, 1, GoalCategory.CASH_OPTIMIZATION),
    // ... 16 项；Java 枚举名仅实现层使用
    ;

    private final int code;
    private final int sort;
    private final GoalCategory category;

    public static GoalDimension fromCode(int code) { /* 非法 code → 400 */ }
    public static boolean isValidCode(int code) { /* */ }
}
```

```yaml
# opensocial — Goal.yaml（节选）
dimension:
  type: integer
  description: Checkup dimension code, e.g. 103 for Cash-3; see design §4.1.3
  enum: [101, 102, 103, 104, 105, 106, 107, 201, 202, 203, 301, 302, 303, 401, 402, 403]
```

#### 4.1.4 ProgressType

Goal 进度条展示类型：`current_value` / `target_value` 如何渲染；具体单位由 `value_unit` 表达。

| 枚举值 | 说明 | 典型 value_unit |
|--------|------|----------------|
| `PROGRESS_BAR` | 绝对值进度条：展示当前值/目标值，刻度按数值节点 | `USD`、`months` 等 |
| `PROGRESS_RATE` | 比率进度条：展示当前%/目标% 或完成率 | `%` |

**持久化：** `tracker_goal.progress_type` 存枚举字符串。  
**API：** `ProgressTypeEnum`；与 `value_unit` 配对使用（§4.8.4）。

```java
// edgen-tracker-common — ProgressType.java
public enum ProgressType {
    PROGRESS_BAR, PROGRESS_RATE
}
```

```yaml
# opensocial — ProgressTypeEnum.yaml
type: string
enum:
  - PROGRESS_BAR
  - PROGRESS_RATE
description: Goal progress bar semantics; paired with value_unit on tracker_goal
```

#### 4.1.5 GoalListSort（listGoals 排序）

| 枚举值 | 说明 | 排序规则 |
|--------|------|---------|
| `CREATED` | 按创建时间（**默认**） | `tracker_goal.created` **降序**（最新在前） |
| `PRIORITY` | 按体检项优先级 | `GoalDimension.sort` **升序**（1=最高，见 §4.1.3） |

**API：** `GoalListSortEnum`；Query 参数 `sort`，缺省 `CREATED`。  
**Dubbo：** `ListGoalsRequest.sort` 使用 `GoalListSort` 枚举（非自由字符串）。

```java
// edgen-tracker-common — GoalListSort.java
public enum GoalListSort {
    CREATED,   // created DESC
    PRIORITY   // dimension.sort ASC via GoalDimension.fromCode(dimension).getSort()
}
```

```yaml
# opensocial — GoalListSortEnum.yaml
type: string
enum:
  - CREATED
  - PRIORITY
default: CREATED
```

**场景：** Plan Next step / 未完成卡推荐用 `sort=PRIORITY`；My Goals 列表用 `sort=CREATED`（或省略）。

### 4.2 数据模型

#### 4.2.1 tracker_goal 扩展

| 列名 | 类型 | 约束 | 说明 |
|------|------|------|------|
| `category` | int | SearchIndex | GoalCategory code（1–4）；API 层用枚举字符串 |
| `dimension` | int | SearchIndex | GoalDimension code；环进度去重键 |
| `diagnosis_content` | string (JSON) | 可空 | 体检报告 + 初步计划，见 §4.2.2 |
| `completeness` | string (JSON) | 可空 | `{has_diagnosis:0\|1, has_data:0\|1}`；**仅 GET 响应返回**；POST/PUT 请求不传此字段 |
| `value_unit` | string | 可空 | 如 `USD`、`%`、`months` |
| `progress_type` | string | 可空 | ProgressType 枚举 |
| `review` | string | 可空 | Ed 阶段性反馈短文案，供 Goal 详情「进度评价 + 引导追问」 |
| `review_time` | int64 | 可空 | 最近一次 review 写入时间（epoch ms） |

**OTS 迁移（V2.8）：**

| 操作 | 说明 |
|------|------|
| 列重命名 | `tracker_goal.expire_time` → **`deadline`**（SearchIndex 同步更新） |
| 新增列 | category, dimension, diagnosis_content, completeness, value_unit, progress_type, review, review_time |
| 不变 | 主键列名已为 **`id`**；`tracker.goal_id` 外键列名不变 |

**既有列（重命名后）：** id, owner_id, title, status, target_value, current_value, **deadline**, account_ids, metrics, request_id, created, modified。

```mermaid
erDiagram
    TRACKER_GOAL ||--o{ TRACKER : "goal_id"
    TRACKER ||--o{ TRACKER_RECORD : "tracker_id"
    TRACKER_GOAL {
        string id PK
        string owner_id
        string status
        int category
        int dimension
        string diagnosis_content
        string completeness
        int64 deadline
        string metrics
        string review
        int64 review_time
    }
    TRACKER {
        string id PK
        string goal_id FK
        string status
    }
    TRACKER_RECORD {
        string id PK
        string tracker_id FK
        string goal_id
    }
```

#### 4.2.2 diagnosis_content JSON 契约

```json
{
  "checkup_item": "CASH_3_IDLE_CASH",
  "report_summary_headline": "…",
  "l_layer": "L2_LITE | L3_VERIFIED",
  "issues": [
    {
      "headline": "…",
      "why_it_matters": "…",
      "priority_score": 1,
      "confidence_label": "较准 | 估算"
    }
  ],
  "plan": {
    "title": "…",
    "content": "…",
    "plan_list": ["…"]
  },
  "generated_at": 1718000000000
}
```

- 后端 **不校验** schema；`has_diagnosis` 筛选规则：`diagnosis_content` 非空且 JSON 解析后 `issues` 或 `plan` 存在。

**展示规则（会员 / 非会员）：**

| 字段 / 区块 | 数据来源 | 会员 | 非会员 |
|------------|---------|------|--------|
| `issues[]` | **AI Ed** 下发（Onboarding 主路径）；Plan 回看可读 Goal 存储 | ✅ 完整展示 | ✅ 完整展示 |
| `plan.title` | 同上 | ✅ 展示 | ✅ 展示 |
| `plan.plan_list` | 同上 | ✅ 展示 | ✅ 展示 |
| `plan.content` | 同上 | ✅ 完整展示 | ❌ **屏蔽**（模糊 / Unlock to see） |
| `report_summary_headline` | 同上 | ✅ 展示 | ✅ 展示 |

- **统一原则：** Onboarding 完成后，Chat / Plan 的**首次诊断展示**均由 **AI Ed 提供** `diagnosis_content`，不由前端自行拼装。
- **非会员唯一差异：** 仅 `plan.content` 做前端屏蔽；`issues` 与 `plan` 其余字段正常可见。
- **回看路径：** 用户再次进入 Plan Gate / 报告页时，可读 Goal 已存的 `diagnosis_content`，**沿用同一套屏蔽规则**（非会员仍屏蔽 `plan.content`）。

#### 4.2.3 completeness JSON 契约

`tracker_goal.completeness` 与 **API 字段 `completeness` 同结构**（JSON 对象，DB 存字符串，响应原样返回）。

```json
{
  "has_diagnosis": 1,
  "has_data": 0
}
```

| JSON 键 | 取值 | 含义 |
|---------|------|------|
| `has_diagnosis` | `0` | 尚无诊断完成标志 |
| `has_diagnosis` | `1` | 已有有效诊断（`tracker_goal.diagnosis_content` 列非空且有效） |
| `has_data` | `0` | 必要信息**尚未开始采集**（默认态） |
| `has_data` | `1` | 必要信息**采集已完成** |

> **与顶层 `diagnosis_content` 区分：** 顶层 = 诊断报告 JSON 正文；`completeness.has_diagnosis` = 完成度标志 `0\|1`。  
> **必要信息正文**不落库独立字段，采集过程在 Chat / AI Ed；仅以 `has_data` 标志位标记是否完成。

**生命周期：**

- 创建 INACTIVE Goal（Step 7）：`completeness={has_diagnosis:1, has_data:0}`。
- Chat 激活（Step 10）：`has_data=1` + `status=ACTIVE` + current/target + `tracker_specs`。

**服务端组装（`GoalServiceImpl`，仅 POST/PUT 写路径）：**

```java
// 请求拆平字段 → 组装 completeness JSON 落库
Completeness assembleForWrite(String diagnosisContentReport, Integer hasData) {
    int diagFlag = isValidDiagnosisReport(diagnosisContentReport) ? 1 : 0;
    int reqInfo = hasData != null ? hasData : 0;
    return new Completeness(diagFlag, reqInfo);
}

// PUT 部分更新：merge 已有 completeness，仅覆盖传入的 has_data / 新诊断报告
Completeness mergeForUpdate(GoalDO existing, String diagnosisContentReport, Integer hasData) {
    Completeness c = parse(existing.getCompleteness());
    if (diagnosisContentReport != null) {
        c.setHasDiagnosis(isValidDiagnosisReport(diagnosisContentReport) ? 1 : 0);
    }
    if (hasData != null) {
        c.setHasData(hasData);
    }
    return c;
}
```

**读路径（GET）：** 从 DB 读取 `completeness` JSON，**原样**映射为响应字段 `completeness` 对象，不拆平。

#### 4.2.4 API completeness 读写约定

| 方向 | 字段形态 | 说明 |
|------|---------|------|
| **GET 响应** | `completeness` 对象 | `{has_diagnosis:0\|1, has_data:0\|1}`，见 §4.3.0 |
| **POST 请求** | **拆平**，不传 `completeness` | `diagnosis_content`（报告 JSON）+ `has_data`（int，默认 `0`） |
| **PUT 请求** | **拆平**，不传 `completeness` | 可选 `diagnosis_content`（报告 JSON）+ `has_data`（int）；服务端 merge 落库 |

**POST 组装规则：**

| 请求字段 | 落库映射 |
|---------|---------|
| `diagnosis_content`（报告 JSON，非空且有效） | `tracker_goal.diagnosis_content` 列 + `completeness.has_diagnosis=1` |
| `has_data`（省略则 `0`） | `completeness.has_data` |

**PUT 组装规则：**

| 请求字段 | 落库映射 |
|---------|---------|
| `diagnosis_content`（非空） | 更新报告列；`completeness.has_diagnosis=1` |
| `has_data`（非空） | merge `completeness.has_data`（激活传 `1`） |
| 均未传 | `completeness` 保持不变 |

```yaml
# opensocial — CreateGoalRequest / UpdateGoalRequest（节选，写请求）
diagnosis_content:
  type: string
  description: Diagnosis report JSON body (not the completeness flag)
has_data:
  type: integer
  enum: [0, 1]
  description: Completeness flag; server assembles into completeness.has_data

# opensocial — Goal.yaml（节选，读响应）
completeness:
  type: object
  description: Read-only assembled flags; not accepted on POST/PUT body
  properties:
    has_diagnosis:
      type: integer
      enum: [0, 1]
    has_data:
      type: integer
      enum: [0, 1]
```

列表 Query 参数 `has_diagnosis` **保留**（筛选语义：是否存在有效诊断报告），与响应体 `completeness` 独立。

#### 4.2.5 tracker_goal.review / review_time

| 列名 | 类型 | 说明 |
|------|------|------|
| `review` | string | Ed 阶段性反馈短文案，供 Goal 详情「进度评价 + 引导追问」中 `{建议}` 占位 |
| `review_time` | int64 | 最近一次 review 写入时间（epoch ms）；与 `review` 同写同清 |

- **纯字符串**，非 JSON；示例：`"每月定投 $500"`。
- 建议长度 ≤ 20 字（产品文案约束，后端不校验）。
- Goal 详情读取：直接读 `goal.review` 填入引导追问文案的 `{建议}` 占位；无 `review` 时不展示 §4.8.3 段落。
- 更新入口：`PUT /goals/{id}` 写入 `review` + `review_time`；AI Ed 在 Chat review 流程中与 `current_value` 等同请求更新。

#### 4.2.6 mixture.owner_preference — 复用既有字段（无表变更）

V2.8 **不新增** `onboarding_profile` 列。用户**基础偏好信息**通过既有 `POST /v2/agents/preferences` 写入：

| 既有字段 | 类型 | V2.8 用途（示例） |
|---------|------|------------------|
| `risk_level` | int | 风险承受度（映射 Engine 偏好题，如 `risk_tolerance`） |
| `investment_goals` | string[] | 投资/理财目标倾向 |
| `follow_markets` | string[] | 关注市场 |
| `follow_themes` | string[] | 关注主题 |
| `insight_style` | string | 建议风格 SIMPLE / BALANCED / PRO（映射 `tax_stance` / `cash_comfort` 等） |
| `agent_ids` | string[] | 关注的 Agent |

**问诊分流规则：**

| 题目类型 | 存储位置 | 说明 |
|---------|---------|------|
| **偏好题**（chip 单选/多选） | `owner_preference` 既有字段 | AI Ed 映射后 `POST /agents/preferences` |
| **数据题**（金额/百分比/文本） | AI Ed Chat 会话上下文 | 诊断生成时作为输入；不落 Mixture 新列 |
| **选中 dimension** | 后续 `Goal.dimension` | Step 1 选择结果，创建 Goal 时写入 |

> 完整「Engine 字段 → preference 列」映射表由 @航博 @占鑫 在联调前冻结（GAP-9）。后续体检 Core 题复用：AI Ed 读 `GET /agents/preferences` + Chat 历史决定是否跳过。

#### 4.2.7 ksocial.social_owner_v4 扩展

| 列名 | 类型 | 约束 | 说明 |
|------|------|------|------|
| `nick_name` | string | 可空，max 64 | Ed 对用户的称呼；Onboarding 1.2 写入 |

- **写入路径：** `POST /v2/owners/{owner_id}/setting` body 增 `nick_name` → opensocial-index → ksocial Dubbo `updateOwner`。
- **Memory 同步：** **AI Ed 直写 Memory 系统**（不经 opensocial S2S）；前端设置昵称后通知 AI Ed，或由 AI Ed 在 Onboarding 流程中主动同步。
- **读取路径：** 所有 **Owner 查询类接口** 的响应 `Owner` / `rows[]` **须返回** `nick_name`（用户未设置则省略）；Welcome 屏 `{first_name}`、Onboarding 回显等前端读 `GET /v2/owners/{UniqueKey}` 等；Memory 供 Ed 对话称呼。

#### 4.2.8 owner setting API 扩展

现有 `POST /owners/{owner_id}/setting` 仅含 `locale`，扩展为：

```yaml
properties:
  locale:
    type: string
  nick_name:
    type: string
    maxLength: 64
    description: Ed 称呼用户的昵称
required: []  # locale 与 nick_name 至少传一
```

### 4.3 API 规格（OpenSocial 对外）

> 基础路径：`https://{host}/v2/tracker/`（Goal/Tracker）、`https://{host}/v2/`（owners/agents/member）。所有 Goal 接口经 `opensocial-tracker` 暴露，下游 Dubbo `edgen-tracker`。

opensocial 对外 Swagger 变更（Goal / listGoals / goals-stats、`ProgressTypeEnum` 等）见：

[opensocial-tracker openapi.yaml · ospdev_20260608_v2.8.0](https://gitlab.com/Keccak256-evg/gwave-dev/opensocial/-/blob/ospdev_20260608_v2.8.0/opensocial-tracker/src/main/resources/openapi.yaml?ref_type=heads)

**V2.8 OpenAPI 源文件对齐（opensocial-common，未提交）：**

| 文件 | 变更 |
|------|------|
| `components/tracker/Goal.yaml` | 主键 **`id`**；**`deadline`**；移除 `overall_progress` |
| `components/tracker/CreateGoalRequest.yaml` / `UpdateGoalRequest.yaml` | **`deadline`** |
| `components/tracker/GoalListSortEnum.yaml` | 新增 `CREATED` / `PRIORITY` |
| `paths/tracker/goals.yaml` | `sort` 引用 `GoalListSortEnum` |
| `paths/tracker/goals_id.yaml` | 自 `goals_goal_id.yaml` 重命名；GET path 参数 **`id`** |
| `paths/tracker/build_openapi.yaml` | `$ref` 指向 `goals_id.yaml` |

**映射约定：** API / Dubbo / `tracker_goal` **同名字段**：`id`、`deadline`（`GoalConvert` 直传，无 `goalId` / `expireTime` 别名）。`tracker.goal_id` / `tracker_record.goal_id` 外键列名**不变**，值指向 `tracker_goal.id`。

**变更标记：**

| 标记 | 含义 |
|------|------|
| **新增** | V2.8.0 新加字段 / 新接口 |
| **修改** | 既有字段：枚举、默认值、必填规则或语义变更 |
| **不变** | 与现网 OpenAPI 一致，本期不改 |

**通用响应信封（Goal 类接口）：** `GoalDetailResponse` / `GoalPaginationResponse` 均继承 `BaseResponse`。

| 字段 | 变更 | 必有 | 说明 |
|------|------|------|------|
| `code` | 不变 | ✅ | 业务码，成功一般为 `0` |
| `msg` | 不变 | ✅ | 提示文案 |
| `data` | 不变 | ✅ | 单 Goal 或分页体；失败时可为 `null` |

---

#### 4.3.0 Goal 对象字段总表（响应 `data` / `rows[]`）

以下字段出现在 `POST/GET/PUT /goals` 与 `GET /goals` 列表的 `Goal` 资源中。

| 字段 | 变更 | 响应必有 | 类型 | 说明 |
|------|------|---------|------|------|
| `id` | **修改** | ✅ | string | 主键 `tracker_goal.id`（API/Dubbo/DB 统一 `id`；原 Dubbo `goalId` / OpenAPI `goal_id` 废弃） |
| `owner_id` | 不变 | ✅ | string | OSP 用户 ID |
| `title` | 不变 | ✅ | string | 展示标题，max 256 |
| `status` | **修改** | ✅ | `GoalStatusEnum` | 本期枚举：`INACTIVE` / `ACTIVE` / `COMPLETED` / `DELETED`（**移除 `FAILED`**） |
| `target_value` | 不变 | ✅ | number | 目标值；INACTIVE 创建时可为 `0` |
| `current_value` | 不变 | — | number | 当前值；未设置时可省略 |
| `deadline` | **修改** | — | int64 | Goal 截止时间（epoch ms）；列 `tracker_goal.deadline` |
| `account_ids` | 不变 | — | string[] | 绑定账户；无绑定时可空数组或省略 |
| `metrics` | 不变 | ✅ | string | GoalMetrics JSON 字符串 |
| `category` | **新增** | — | `GoalCategoryEnum` | 领域环；理财 Goal 创建后必有 |
| `dimension` | **新增** | — | int | 体检项 code（101–403），见 §4.1.3；理财 Goal 创建后必有 |
| `diagnosis_content` | **新增** | — | string (JSON) | 诊断报告正文，见 §4.2.2（**非** completeness 内标志位） |
| `completeness` | **新增** | ✅† | object (JSON) | `{has_diagnosis:0\|1, has_data:0\|1}`，见 §4.2.3 |
| `value_unit` | **新增** | — | string | 进度单位，如 `USD`、`%`、`months` |
| `progress_type` | **新增** | — | `ProgressTypeEnum` | `PROGRESS_BAR` / `PROGRESS_RATE` |
| `review` | **新增** | — | string | Ed 阶段性反馈短文案，见 §4.2.5 |
| `review_time` | **新增** | — | int64 | 最近一次 review 时间（epoch ms） |
| `trackers` | 不变 | 条件 | `Tracker[]` | 仅 `GET /goals/{id}?enrich_trackers=true` 时填充（path 参数名 `id`） |
| `created` | 不变 | ✅ | int64 | 创建时间（epoch ms） |
| `modified` | 不变 | ✅ | int64 | 更新时间（epoch ms） |

> † V2.8 理财 Goal 创建后 `completeness` **必有**；老 Goal 无体检数据时可省略。  
> **仅 GET 响应返回** `completeness`；POST/PUT 请求用拆平字段 `has_data` + `diagnosis_content`（报告），见 §4.2.4。  
> 环进度读 `completeness.has_diagnosis` / `completeness.has_data`（§4.8.1）。  
> `review` / `review_time` 仅 My Goals 详情使用，列表可不返回。

**`trackers[]` 子对象（`enrich_trackers=true` 时）：**

| 字段 | 变更 | 必有 | 说明 |
|------|------|------|------|
| `tracker_id` | 不变 | ✅ | Tracker 主键 |
| `goal_id` | 不变 | ✅ | 所属 Goal |
| `owner_id` | 不变 | ✅ | 所有者 |
| `title` | 不变 | ✅ | 标题 |
| `description` | 不变 | — | 描述 |
| `status` | 不变 | ✅ | `ACTIVE` / `STOP` / `DELETE` |
| `condition_logic` | 不变 | ✅ | `AND` / `OR` |
| `conditions` | 不变 | ✅ | 条件数组 |
| `created` / `modified` | 不变 | ✅ | 时间戳 |
| `last_triggered` / `next_triggered` | 不变 | — | 调度相关 |
| `triggers_count` / `total_record` 等 | 不变 | — | 列表统计字段，getGoal enrich 时按需返回 |

---

#### 4.3.1 POST /goals — createGoal（扩展）

**完整路径：** `POST /v2/tracker/goals`  
**HTTP：** `201 Created`（幂等重复 `request_id` 亦返回已有 Goal）

**请求体 `CreateGoalRequest`：**

| 字段 | 变更 | 必填 | 类型 | 说明 |
|------|------|------|------|------|
| `owner_id` | 不变 | ✅ | string | JWT 用户由网关覆盖；S2S 必传 |
| `title` | 不变 | ✅ | string | max 256 |
| `request_id` | 不变 | ✅ | string | 幂等键；同 owner 重复返回已有 Goal |
| `metrics` | 不变 | ✅ | string | GoalMetrics JSON |
| `status` | **修改** | — | `GoalStatusEnum` | **默认 `INACTIVE`**（现网默认 ACTIVE）；显式传 `ACTIVE` 可直建进行中 Goal |
| `target_value` | 不变 | —* | number | 现网必填；V2.8 INACTIVE 路径**可传 0 或省略**（网关默认 0） |
| `category` | **新增** | ✅† | `GoalCategoryEnum` | 默认 INACTIVE 创建时**必填** |
| `dimension` | **新增** | ✅† | int | 体检项 code（101–403）；INACTIVE 创建时**必填** |
| `diagnosis_content` | **新增** | ✅† | string (JSON) | 诊断报告正文；服务端据此设 `completeness.has_diagnosis=1` |
| `has_data` | **新增** | — | int | `0\|1`；默认 `0`；服务端组装进 `completeness.has_data` |
| `current_value` | 不变 | — | number | 默认 0 |
| `deadline` | **修改** | — | int64 | 截止时间 epoch ms；列 `tracker_goal.deadline` |
| `account_ids` | 不变 | — | string[] | 可空 |
| `value_unit` | **新增** | — | string | 激活前可空 |
| `progress_type` | **新增** | — | `ProgressTypeEnum` | 激活前可空 |
| `tracker_specs` | **修改** | 条件‡ | `CreateTrackerRequest[]` | **INACTIVE 创建：必须为 null/省略**；**激活（INACTIVE→ACTIVE）：必填 ≥1 条**；直建 `ACTIVE`：必填 |

> † 当 `status` 省略或 `INACTIVE` 时，`category` / `dimension` / `diagnosis_content` 必填；**`tracker_specs` 不得传入**；服务端按 §4.2.4 组装 `completeness`。  
> ‡ 直建 `ACTIVE` Goal（非 Onboarding）：`target_value` + `tracker_specs` 必填。

**`tracker_specs[]` 单项（`CreateTrackerRequest`，不变）：**

| 字段 | 必填 | 说明 |
|------|------|------|
| `title` | ✅ | max 200 |
| `condition_logic` | ✅ | `AND` / `OR` |
| `conditions` | ✅ | ≥1 条 |
| `description` / `payload` / `created_by` / `request_id` / `owner_id` | — | 可选 |

**响应 `data`（Goal）：** 见 §4.3.0；创建成功时 `id` / `status` / `completeness` 等**必有**。`trackers` **不返回**（与现网一致）。

**错误码：**

| code | 场景 |
|------|------|
| `GOAL_COUNT_LIMIT_EXCEEDED` | ACTIVE 超限（按 kmember 解析的会员态取 member/nonMember 配置） |
| `GOAL_INACTIVE_LIMIT_EXCEEDED` | INACTIVE 超限（`maxInactiveCountPerOwner`，默认 16） |
| `GOAL_INVALID_REQUEST` | 缺必填 / 非法枚举；INACTIVE 创建时传入非空 `tracker_specs` |

---

#### 4.3.2 GET /goals — listGoals（**新增**）

**完整路径：** `GET /v2/tracker/goals`  
**HTTP：** `200 OK`

**Query 参数：**

| 参数 | 变更 | 必填 | 类型 | 说明 |
|------|------|------|------|------|
| `owner_id` | **新增** | — | string | JWT 自动覆盖 `ospOwnerId` |
| `status` | **新增** | — | string[] | 可多选：`INACTIVE` / `ACTIVE` / `COMPLETED` / `DELETED` |
| `has_diagnosis` | **新增** | — | boolean | `true`：仅返回有效诊断 Goal（列非空且 JSON 含 `issues` 或 `plan`） |
| `category` | **新增** | — | string | `GoalCategoryEnum` 筛选 |
| `dimension` | **新增** | — | int[] | 体检项 code 筛选（101–403） |
| `sort` | **新增** | — | `GoalListSortEnum` | 默认 `CREATED`（按 `created` 降序）；`PRIORITY` 按 dimension Engine sort 升序 |
| `limit` | **新增** | — | int | 默认 20，max 50 |
| `next_token` | **新增** | — | string | 游标；首页省略 |

**响应 `data`（`GoalPagination`）：**

| 字段 | 变更 | 必有 | 类型 | 说明 |
|------|------|------|------|------|
| `rows` | **新增** | ✅ | `Goal[]` | 当前页；元素字段见 §4.3.0 |
| `next_token` | **新增** | — | string | 下一页游标；末页省略 |
| `total_count` | **新增** | — | int | 可选总数（本期可不实现） |

**场景映射：**

| 前端场景 | 参数 |
|---------|------|
| Plan Next step | `has_diagnosis=true` + 本地筛 `status=INACTIVE` |
| Plan Diagnosis 列表 | `has_diagnosis=true`（同一次响应） |
| My Goals 列表 | `status=ACTIVE` |
| 非会员 Gate | `has_diagnosis=true`，取第一条 |

---

#### 4.3.3 GET /goals-stats — getGoalStats（**新增**）

**完整路径：** `GET /v2/tracker/goals-stats`  
**HTTP：** `200 OK`

**鉴权：** 不传 `owner_id` path/query 参数；opensocial 从登录态 JWT 解析 `ospOwnerId` 作为统计主体，再透传 Dubbo `GetGoalStatsRequest.ownerId`（S2S 按既有网关规则）。

**Path / Query 参数：** 无

**响应 `data`（`GoalStats`）：**

| 字段 | 变更 | 必有 | 类型 | 说明 |
|------|------|------|------|------|
| `first_created` | **新增** | —* | int64 | 历史上**第一条曾激活过**的 Goal `created`（ms）；曾激活后软删仍保留该时间；从未激活的 INACTIVE 不参与；无任何已激活 Goal 时为 `null` |
| `active_count` | **新增** | ✅ | int | `status=ACTIVE` 计数 |
| `active_trackers_count` | **新增** | ✅ | int | `tracker.status=ACTIVE` 且 **`goal_id` 非空** 计数；不含独立 tracker |

> *无历史 Goal 时 `first_created=null`，其余两字段为 `0`。

**缓存：** Redis `tracker:goal:stats:{ownerId}`，TTL 1d；`createGoal` / `updateGoal` / tracker 写操作 evict。

**前端衍生（不在接口返回）：** 陪伴天数 = `today - first_created`（Day 1 起算）。

---

#### 4.3.4 GET /goals/{id} — getGoal（扩展）

**完整路径：** `GET /v2/tracker/goals/{id}`  
**OpenAPI 源文件：** `paths/tracker/goals_id.yaml`（自 `goals_goal_id.yaml` 重命名）  
**HTTP：** `200 OK`

**参数：**

| 参数 | 变更 | 必填 | 类型 | 说明 |
|------|------|------|------|------|
| `id` | **修改** | ✅ | string (path) | Goal 主键（对应 `Goal.id` / `tracker_goal.id`） |
| `enrich_trackers` | 不变 | — | boolean (query) | 默认 `false`；`true` 时填充 `trackers[]` |

**响应 `data`（Goal）：** 见 §4.3.0 全表。成功时 `id` / `owner_id` / `title` / `status` / `metrics` / `created` / `modified` **必有**；V2.8 理财 Goal 另含 `category` / `dimension` / `completeness`。

> **实现备注：** `build_openapi.yaml` 路径模板与 PUT 段 path 参数须与 GET 统一为 `{id}`（codegen 前对齐，与 `/trackers/{id}` 一致）。

---

#### 4.3.5 PUT /goals/{id} — updateGoal（扩展）

**完整路径：** `PUT /v2/tracker/goals/{id}`  
**HTTP：** `200 OK`  
**语义：** 部分更新；**仅非空字段**写入（与现网一致）。

**请求体 `UpdateGoalRequest`：**

| 字段 | 变更 | 必填 | 类型 | 说明 |
|------|------|------|------|------|
| `owner_id` | 不变 | ✅ | string | 须与 Goal 所有者一致 |
| `status` | **修改** | — | `GoalStatusEnum` | 支持 `INACTIVE→ACTIVE`、`→DELETED` 等 |
| `title` | 不变 | — | string | 非空时更新 |
| `target_value` | 不变 | — | number | |
| `current_value` | 不变 | — | number | |
| `metrics` | 不变 | — | string | 非空时全量替换 |
| `deadline` | **修改** | — | int64 | 同 createGoal；列 `tracker_goal.deadline` |
| `account_ids` | 不变 | — | string[] | 非空时**全量替换**（非 merge） |
| `tracker_specs` | **修改** | 条件 | array | **INACTIVE→ACTIVE 激活：必填 ≥1 条**，`batchCreateTrackers`；已 ACTIVE Goal 非空时删旧 ACTIVE/STOP 并重建 |
| `category` | **新增** | — | `GoalCategoryEnum` | |
| `dimension` | **新增** | — | int | 体检项 code（101–403） |
| `diagnosis_content` | **新增** | — | string (JSON) | 非空时更新报告列 + `completeness.has_diagnosis=1` |
| `has_data` | **新增** | — | int | `0\|1`；非空时 merge `completeness.has_data`（激活传 `1`） |
| `value_unit` | **新增** | — | string | |
| `progress_type` | **新增** | — | `ProgressTypeEnum` | |
| `review` | **新增** | — | string | Ed 反馈短文案；Chat review 时写入，建议 ≤20 字 |
| `review_time` | **新增** | — | int64 | 与 `review` 同写；本次 review 时间（epoch ms） |

**删除约定：** `status→DELETED` 时，服务端**级联**将该 Goal 下属 tracker 全部 `status=DELETE`；**无** `tracker_action` 参数。

**激活约定：** `status=ACTIVE`（自 INACTIVE）+ `has_data=1` + `tracker_specs`（≥1 条）+ `current_value`/`target_value` 有值 → 不占新建 ACTIVE 配额；服务端 `batchCreateTrackers`。

**响应 `data`（Goal）：** 见 §4.3.0；返回更新后全量 Goal。

---

#### 4.3.6 PUT /trackers/{tracker_id} — updateTracker（**不变**）

**完整路径：** `PUT /v2/tracker/trackers/{tracker_id}`  
**HTTP：** `200 OK`

V2.8 **不扩展** `UpdateTrackerRequest`。Goal review 文案改由 `PUT /goals/{id}` 的 `review` / `review_time` 写入 `tracker_goal` 表（§4.2.5）。

---

#### 4.3.7 POST /owners/{owner_id}/setting — updateOwnerSetting（扩展）

**完整路径：** `POST /v2/owners/{owner_id}/setting`  
**HTTP：** `200 OK`

**Path：** `owner_id`（不变，✅ 必填）

**请求体：**

| 字段 | 变更 | 必填 | 类型 | 说明 |
|------|------|------|------|------|
| `locale` | 不变 | —* | string | 语言，如 `en-us` |
| `nick_name` | **新增** | —* | string | Ed 称呼；写 ksocial；max 64 |

> *`locale` 与 `nick_name` **至少传一**（V2.8 放宽现网仅 `locale` 必填）。Memory 同步由 AI Ed 直写，不经本接口。

**响应 `data`（`Owner`）：** 见 §4.3.10；若本次写入 `nick_name`，响应**须**回传更新后的值。

---

#### 4.3.8 POST/GET /agents/preferences — 用户基础偏好（**不变**）

**完整路径：** `POST/GET /v2/agents/preferences`

**POST 请求体 `AddPreferenceRequest`（全部不变，V2.8 复用存 Onboarding 偏好）：**

| 字段 | 变更 | 必填 | 类型 | 说明 |
|------|------|------|------|------|
| `risk_level` | 不变 | — | int | 1–6 风险档位 |
| `investment_goals` | 不变 | — | string[] | 投资目标倾向 |
| `follow_markets` | 不变 | — | string[] | 关注市场 |
| `follow_themes` | 不变 | — | string[] | 关注主题 |
| `insight_style` | 不变 | — | string | `SIMPLE` / `BALANCED` / `PRO` |
| `agent_ids` | 不变 | — | string[] | 关注 Agent |

**POST 响应：** `BaseResponse`（`code` / `msg` 必有，无 `data`）。

**GET 响应 `data`（`OwnerPreference`）：** 同上字段，均为**可选返回**（用户未设置则省略）。

---

#### 4.3.9 GET /members/me — 会员态（**不变**）

**完整路径：** `https://{host}/v2/member/members/me`（opensocial-member `getMember`，下游 Dubbo kmember）。  
**用途：** Plan Gate `is_paid`；从 `MemberResponse` 解析会员等级/Complete 态判定是否付费会员；响应字段本期**不变**。诊断展示数据来自 AI Ed / Goal `diagnosis_content`，非会员仅屏蔽 `plan.content`（§4.2.2）。

---

#### 4.3.10 Owner 查询接口 — `nick_name` 返回（**修改**）

> 基础路径：`https://{host}/v2/owners/`（opensocial-index）。本期在既有 Owner 查询响应中扩展 `nick_name`，**不新增**查询端点。

**`Owner` 对象新增字段：**

| 字段 | 变更 | 必有 | 类型 | 说明 |
|------|------|------|------|------|
| `nick_name` | **新增** | — | string | Ed 称呼；ksocial `social_owner_v4.nick_name`；未设置则**省略** |

**受影响接口（响应 `data` / `rows[]` 均为 `Owner`）：**

| 接口 | operationId | 变更 | 说明 |
|------|-------------|------|------|
| `GET /v2/owners/{UniqueKey}` | `getOwnerByUniqueKey` | **修改** | 单条 `OwnerResponse.data` 增 `nick_name` |
| `GET /v2/owners` | `listOwner` | **修改** | 分页 `rows[]` 每项增 `nick_name` |
| `GET /v2/owners/authorized` | `listAuthorizedOwners` | **修改** | 分页 `rows[]` 每项增 `nick_name` |

**实现要点：**

- **ksocial** `OwnerDTO` / Dubbo `getOwner` / `listOwner` 等读路径映射 `nick_name`。
- **opensocial** `Owner.yaml` OpenAPI 增字段；`OwnerConvert` 透传 ksocial 返回值。
- **POST** `/owners/{owner_id}/setting` 响应同属 `Owner`，写入后须回传 `nick_name`（§4.3.7）。

### 4.4 Dubbo 契约扩展（edgen-tracker）

```java
// IRemoteGoalService 新增
ListGoalsResponse listGoals(ListGoalsRequest request);
GoalStatsDTO getGoalStats(GetGoalStatsRequest request);

// CreateGoalRequest / UpdateGoalRequest（写请求，拆平）
String diagnosisContent;      // 报告 JSON → 列 + completeness.has_diagnosis 标志
Integer hasData;              // 0|1 → 组装 completeness.has_data
String review;                // → tracker_goal.review
Long reviewTime;              // → tracker_goal.review_time

// GoalDTO（读响应）— 字段重命名
String id;                    // 原 goalId
Long deadline;                // 原 expireTime
String completeness;
String review;
Long reviewTime;

// GetGoalRequest / UpdateGoalRequest
String id;                    // 原 goalId
Long deadline;                // 原 expireTime（UpdateGoalRequest 可选）

// GoalDO @Column
@Column(name = "deadline") private Long deadline;  // 原 expire_time
// UPDATE_FIELD: DEADLINE("deadline", "deadline")  替换 EXPIRE_TIME

// GoalServiceImpl：POST/PUT assemble/merge → tracker_goal.completeness；GET 透传
String ownerId;
List<GoalStatus> statuses;
Boolean hasDiagnosis;   // 筛选：映射 completeness.has_diagnosis=1
Integer category;
List<Integer> dimensions;
GoalListSort sort;  // CREATED | PRIORITY；缺省 CREATED
int limit;
String nextToken;

// ListGoalsRequest 核心字段
```

**Repository 新增：**

- `GoalRepository#listByOwner(ListGoalsQuery)` — 使用 `index_search_tracker_goal` 组合 term 查询；结果走 `GOAL_LIST` 分页缓存（已有 cache name，补实现）。
- `GoalRepository#countActiveByOwnerId` — stats `active_count`。
- `GoalRepository#minCreatedAmongEverActivatedGoals` — stats `first_created`：min(`created`)  among 曾 `batchCreateTrackers` 的 Goal（含 `status=DELETED`；以存在 `tracker.goal_id` 关联行为准，含 `status=DELETE` 的 tracker）。
- `TrackerRepository#countActiveByOwnerId` — stats `active_trackers_count`（`status=ACTIVE` 且 `goal_id` 非空，不含独立 tracker）。

**限额调整：**

```java
// TrackerProperties.GoalProperties（扩展）
private int maxActiveCountPerOwnerMember = 20;
private int maxActiveCountPerOwnerNonMember = 3;
private int maxInactiveCountPerOwner = 16;

// GoalServiceImpl — 注入 KMemberReference（既有组件）
@Resource private KMemberReference kMemberReference;

private void validateActiveGoalLimit(String ownerId) {
    boolean isPaidMember = kMemberReference.isVipMember(ownerId);
    long activeCount = goalRepository.countActiveByOwnerId(ownerId);
    int max = isPaidMember
        ? goalProperties.getMaxActiveCountPerOwnerMember()
        : goalProperties.getMaxActiveCountPerOwnerNonMember();
    if (activeCount >= max) {
        throw new TrackerException(TrackerResultEnum.GOAL_COUNT_LIMIT_EXCEEDED);
    }
}

private void validateInactiveGoalLimit(String ownerId) { /* count INACTIVE vs maxInactiveCountPerOwner */ }
```

- `createGoal`：`status=INACTIVE`（默认）→ 仅 `validateInactiveGoalLimit`；**禁止** `tracker_specs`；**不** `batchCreateTrackers`；**不**查 kmember。
- `createGoal`：`status=ACTIVE` → `validateActiveGoalLimit(ownerId)`（内查 kmember）+ **必填** `tracker_specs` + `batchCreateTrackers`。
- `updateGoal`：`status→ACTIVE`（原 INACTIVE）→ `validateActiveGoalLimit(ownerId)` + **必填** `tracker_specs` + `batchCreateTrackers`。

### 4.5 组件职责（Level 2）

```mermaid
classDiagram
    class GoalApiDelegate {
        +createGoal()
        +listGoals()
        +getGoalStats()
        +getGoal()
        +updateGoal()
    }
    class GoalReference {
        +createGoal()
        +listGoals()
        +getGoalStats()
    }
    class RemoteGoalServiceImpl {
        +createGoal()
        +listGoals()
        +getGoalStats()
    }
    class GoalServiceImpl {
        +createGoal()
        +listGoals()
        +getGoalStats()
        +updateGoal()
        +softDeleteGoal()
    }
    class GoalRepository {
        +listByOwner()
        +countActiveByOwnerId()
    }
    GoalApiDelegate --> GoalReference
    GoalReference --> RemoteGoalServiceImpl
    RemoteGoalServiceImpl --> GoalServiceImpl
    GoalServiceImpl --> GoalRepository
```

**设计决策：**

- **列表放 edgen-tracker 而非 OpenSocial 拼调**：避免网关层 N+1；OTS 索引已含 owner_id + status。
- **stats 聚合在 edgen-tracker**：cache miss 时同服务内查 `tracker_goal` + `tracker` 计算三字段后写 Redis。
- **环进度不算后端**：Plan PRD 明确前端按 16 维与 `completeness` 规则绘制；后端只保证 `listGoals` 返回 dimension + `completeness`。

### 4.6 前端 / AI Ed 契约摘要

| 模块 | 调用方 | 接口 | 主责 |
|------|--------|------|------|
| Onboarding 0 nickName | 前端 | `POST /v2/owners/{ownerId}/setting`；读 `GET /v2/owners/{UniqueKey}` | 前端 + ksocial |
| Onboarding 1 dimension Top5 | 前端 | 无后端（选项=Engine dimension Top5） | @占鑫 |
| Onboarding 2 基础偏好 | AI Ed | `POST /v2/agents/preferences` | AI Ed + mixture |
| Onboarding 3–4 账户 | 前端 / AI Ed | mixture Plaid / EDGEN_AI | @鲁伟明 |
| Onboarding 5–6 采集+诊断 | AI Ed | kmember + 内部 LLM | @航博 @占鑫 |
| Onboarding 7 存 Goal | AI Ed | `POST /v2/tracker/goals` | AI Ed |
| Onboarding 8 展示 | 前端 / AI Ed | Chat + Plan | @航博 @占鑫 |
| Onboarding 10 激活 | AI Ed | `PUT /v2/tracker/goals/{id}` | AI Ed |
| Plan Gate | 前端 | kmember + `GET /goals` | 前端 |
| Plan Next step + Diagnosis | 前端 | `GET /goals?has_diagnosis=true` 一次拉取 | 本地筛 INACTIVE + §4.8.1 环进度 |
| My Goals stats | 前端 | `GET /v2/tracker/goals-stats` | 前端 |
| My Goals 列表 | 前端 | `GET /goals?status=ACTIVE` | 前端 |
| Goal 详情 | 前端 | `GET /goals/{id}?enrich_trackers=true` | 前端 + §4.8.2 规则 |
| Goal review | AI Ed | tracker_record + `PUT /goals/{id}`（`review` / `review_time`） | @航博 @占鑫 |
| Goal 删除 | 前端 | `PUT /goals/{id}` `status=DELETED`（级联删 Tracker） | 前端 |
| 推荐 Goal（4 项） | 前端 + Chat | Engine dimension 优先级 − 已有 dimension；预设首问 | @航博 @产品徐平 @前端（PC-1） |

### 4.7 技术挑战

| 方面 | 决策 | 理由 |
|------|------|------|
| OTS 加列 | 新列 nullable；不发历史回填 | 旧 Goal 兼容 |
| has_diagnosis 查询 | 多元索引 term `diagnosis_content` 存在性 + 应用层 JSON 校验 | OTS 不便 JSON 内部查询 |
| 删除 Goal | status=DELETED 非物理删 | 统计「创建的 goal」需计入 |
| tracker_record 保留 goal_id | 删除时不批量改 record | PRD 历史信号保留 |

### 4.8 前端计算规则（后端只供数）

#### 4.8.1 Plan Diagnosis — 数据拉取与 4 领域环进度

**唯一数据接口：** 前端进入 Plan Tab 后调用一次：

```
GET /v2/tracker/goals?has_diagnosis=true
```

**响应使用范围（同一份 `goals[]`，前端本地分流）：**

| 用途 | 本地筛选 / 计算 |
|------|----------------|
| Gate `has_completed_checkup` | `goals.length > 0` |
| Next step suggested | `goals.filter(g => g.status === 'INACTIVE')` |
| Diagnosis 4 环进度 | 按 `category` 分组 + 完成度字段聚合（见下） |
| Your check-ups 已完成卡 | `goals[].dimension` 命中集合 |
| Your check-ups 未完成卡 | §4.1.3 16 项 − 已命中 `dimension` |

**每条 Goal 参与环计算的关键字段：**

| 字段 | 说明 |
|------|------|
| `category` | 1–4，对应 4 个领域环 |
| `dimension` | 1–16，该环下的体检项 |
| `completeness.has_diagnosis` | `0\|1`；=1 表示已有诊断（已体检） |
| `completeness.has_data` | `0\|1`；=0 未开始采集必要信息，=1 必要信息已补齐 |

**环与 category 映射：** 见 §4.1.2（`FINANCIAL_SECURITY`=1 / `CASH_OPTIMIZATION`=2 / `WEALTH_BUILDING`=3 / `LIFE_DECISIONS`=4）。

**单环状态推导算法（前端本地，对齐 Engine §2 六态）：**

对某一 `category` 环，设：

- `N_total` = §4.1.3 该 `category` 下 dimension 数量（3 / 4 / 5 / 4）
- `N_diag` = 该 category 下 `completeness.has_diagnosis = 1` 的 Goal 数（去重 dimension）
- `N_full` = 该 category 下 `completeness.has_diagnosis = 1` **且** `completeness.has_data = 1` 的 Goal 数（去重 dimension）

| 条件 | 环状态 |
|------|--------|
| `N_diag = 0` | `empty` |
| `N_diag > 0` 且 `N_full = 0`（有诊断但必要信息未补齐） | `lite` |
| `N_full > 0` 且 `N_full / N_total ≥ 0.5` | `half_plus` |
| `N_full = N_total` | `full` |
| `N_full > 0` 且未达 half_plus / full | `progress` |

> 环状态 **仅前端展示**，后端本期不算；`has_new` 六态待后续 signal 驱动再补。

**Your check-ups 列表：**

- **未完成卡：** §4.1.3 全量 16 项 − `goals[].dimension` 已存在集合；列表按 `sort` 升序。
- **已完成卡：** 已返回 `dimension` → Engine §3 体检项名称 + `diagnosis_content.report_summary_headline`。

#### 4.8.2 My Goals 详情页 — 进度情绪化总结

> **适用范围：** Goal 详情页 `We walk through together` 模块**第一行情绪化文案**（非 `goal.review`）。

**数据来源：** `GET /goals/{id}?enrich_trackers=true` 返回的 **goal 字段**（不用 tracker）。

| 输入字段 | API 字段 | 说明 |
|---------|---------|------|
| 创建时间 | `goal.created` | 算陪伴天数、是否 ≤14 天 |
| 当前进度 | `current_value` / `target_value` → 进度% | 与已用时间%对比 |
| 计划完成时间 | `goal.deadline` | 可空 |

**已用时间%：** `(today - created) / (deadline - created)`；无 `deadline` 走「无截止时间」档。

**进度档位（与 Goal PRD §4.3.3 一致）：**

| 档位 | 判定 |
|------|------|
| 刚开始 | 创建 ≤ 14 天 |
| 节奏很好 | 创建 >14 天，有 `deadline`，已用时间% < 进度% × 0.85 |
| 节奏稳 | 差距在 ±15% 内 |
| 节奏慢 | 已用时间% > 进度% × 1.15 |
| 无截止时间 | 创建 >14 天且无 `deadline` |

**展示：** 前端按档位从 i18n 文案池随机/轮询取一句 — **纯前端多语言**，后端不生成、不存储。

#### 4.8.3 My Goals 详情页 — 进度评价 + 引导追问

> **适用范围：** `We walk through together` 模块**第二段**（情绪化总结下方）；与 §4.8.2 **独立**，数据来自 Goal。

**数据来源：** 同一次 `GET /goals/{id}?enrich_trackers=true` 的 `goal.review`（纯字符串）；`review_time` 可供前端展示「上次建议时间」。

**展示条件（同时满足）：**

| 条件 | 说明 |
|------|------|
| 创建 > 14 天 | 与 §4.8.2「刚开始」档互斥 |
| 存在可引用的 `review` | `goal.review` 非空 |

**文案结构（Goal PRD §4.3.4）：**

```text
"{连接词}，上次我建议你 {建议}，{按 §4.8.2 当前档位生成的追问}"
```

- `{建议}` = 最新 `review` 字符串（直接填入，非 JSON 解析）
- 连接词 + 追问句：前端 i18n 文案池，按 §4.8.2 当前档位选档（每档 3 条）

**Fallback：** 无 `review` 时，只展示 §4.8.2 情绪化总结 + 陪伴时间，**不展示**本段及「跟 Ed 聊聊」CTA。

**CTA：** 「跟 Ed 聊聊」与进度评价 + 引导追问**同步展示/隐藏**；点击后 Chat 第一问复用追问句。

#### 4.8.4 My Goals 列表卡片 — 进度与刻度

按 `progress_type` + `value_unit` 展示进度条：

| progress_type | 展示 |
|------------|------|
| `PROGRESS_BAR` | 横向进度条 + 当前值/目标值；刻度按 `value_unit` 格式化（金额、月数等绝对值） |
| `PROGRESS_RATE` | 横向进度条 + 当前%/目标%；`value_unit` 通常为 `%` |

`value_unit` + `progress_type` 来自 Goal 字段；列表卡片配图不在后端存储，由前端按 `dimension` / `category` 本地映射。

#### 4.8.5 推荐 Goal（Goal 页 4 项）

> **待产品确认（PC-1）：** @航博 研究当前能力可支持哪些推荐场景；@航博 @产品徐平 @前端 共同敲定 **4 个**推荐项及每项**预设首问**文案（前端点击进入 Chat 时携带）。

- **展示数量：** Goal 列表页固定 **4 个**推荐卡片（非 Onboarding Top5 的 5 项）。
- **数据源（草案）：** Engine §3.E dimension 按 `sort` 升序，排除 `listGoals` 已存在的 `dimension`（含 INACTIVE + ACTIVE）后取前 4 项。
- **展示条件：** `active_count ≤ 3` 或 `active_count = 0` 时展示推荐区；>3 不展示。
- **交互：** 点击推荐卡 → 带**预设首问**进入 Chat；由 AI Ed / Chat 引导创建 Goal（可能无 `dimension`，见 PC-1 冻结结果）。
- **后端本期：** 可不新增独立接口；推荐列表与首问文案可由前端常量 + PC-1 产出物配置。

---

## 5. 非功能需求

### 5.1 性能

| 指标 | 目标 |
|------|------|
| GET /goals-stats（命中缓存） | P99 ≤ 50ms |
| GET /goals-stats（miss） | P99 ≤ 300ms |
| GET /goals?limit=20 | P99 ≤ 300ms |
| POST /goals | P99 ≤ 500ms（含 batch trackers） |

### 5.2 安全

- 所有 Goal/Tracker 接口校验 `owner_id` 与 JWT `ospOwnerId` 一致（S2S 除外）。
- `diagnosis_content` 仅 owner 可读；无跨用户列表。

### 5.3 可观测性

| 指标 | 说明 |
|------|------|
| `goal.create.total{status}` | 按状态计数 |
| `goal.create.limit_exceeded.total{member}` | ACTIVE 超限，按 member/nonMember 分维度 |
| `goal.activate.total` | INACTIVE→ACTIVE |
| `goal.stats.cache.hit` | 缓存命中率 |
| `goal.delete.total` | Goal 软删计数（含级联 Tracker 删除） |

---

## 6. 实施计划

### 阶段 1：edgen-tracker 数据模型与 Dubbo（P0）

**任务：**
1. 扩展 `GoalDO` / `GoalStatus`（含 `review` / `review_time`）
2. 实现 `listGoals` / `getGoalStats` + Repository 查询
3. 扩展 `createGoal` / `updateGoal`（含软删 Goal + 级联软删 Tracker）
4. stats Redis 缓存与 evict 钩子
5. 会员/非会员 ACTIVE 限额：`maxActiveCountPerOwnerMember` / `maxActiveCountPerOwnerNonMember` + `KMemberReference.isVipMember`

**验收：**
- 单元测试覆盖 INACTIVE 创建、激活、删除级联 Tracker
- Dubbo 契约与 DTO 字段对齐 §4.2

**依赖：** 无  
**风险：** OTS 索引变更需运维配合

### 阶段 2：opensocial OpenAPI 与 Delegate（P0）

**任务：**
1. 扩展 Goal/Tracker YAML 与枚举
2. 新增 `GET /goals`、`GET /goals-stats` paths
3. `GoalReference` / `GoalConvert` 映射新字段
4. 错误码映射 `GOAL_INACTIVE_LIMIT_EXCEEDED`
5. ~~`createGoal` / `updateGoal` Delegate 查 kmember~~（已取消；限额在 edgen-tracker 内解析）

**验收：**
- OpenAPI codegen 通过
- Delegate 集成测试（Mock Dubbo）

**依赖：** 阶段 1

### 阶段 3：ksocial 昵称 + 偏好联调（P0）

**任务：**
1. `OwnerDO.nick_name` + ksocial Dubbo update / read 映射
2. opensocial：`Owner.yaml` 增 `nick_name`；`POST /owners/{id}/setting` 请求体扩展
3. opensocial：Owner 查询 Delegate（`getOwnerByUniqueKey` / `listOwner` / `listAuthorizedOwners`）响应透传 `nick_name`
4. AI Ed：偏好题 → `POST /agents/preferences` 字段映射（**无 mixture 表变更**）
5. AI Ed：昵称 → Memory 系统直写契约

**验收：**
- POST setting `nick_name` 后，GET Owner 查询接口响应含 `nick_name`
- POST preferences 后 GET 反映 risk_level / insight_style 等更新
- Memory 中昵称与 ksocial 一致（AI Ed 同步后）

**依赖：** 无（可与阶段 1 并行）

### 阶段 4：AI Ed 联调契约（P0）

**任务：**
1. 诊断生成 → `createGoal(INACTIVE)` 模板
2. 激活 → `updateGoal(ACTIVE)` + `tracker_specs` 模板
3. review → `goal.review` + `review_time` + `tracker_record` 写入顺序
4. 理财 metric / tracker_specs 模板（依赖 Engine + 鲁伟明）

**验收：**
- 端到端：Onboarding hook → INACTIVE Goal → Plan 可见
- review 后 Goal 详情可读到最新 `goal.review` / `review_time`

**依赖：** 阶段 1、2、3

### 阶段 5：统计缓存与删除缓存失效（P1）

**任务：**
1. 创建/更新/删除 Goal 时 evict stats
2. Tracker status/goal_id 变更时 evict stats
3. 验证 1 天 TTL 与手动 evict

**验收：**
- 删除 Goal 后 stats 下次请求反映新数字

**依赖：** 阶段 1、2

---

## 7. 验收标准

### 7.1 业务验收标准

#### F-1/F-2：数据模型（P0）

**AC-1.1: 创建 INACTIVE Goal**
- 前置条件: 用户已完成 Onboarding 问诊
- 触发动作: AI Ed `POST /goals`（可省略 status，默认 INACTIVE），含 category/dimension/diagnosis_content
- 预期结果: 返回 `id`；DB status=INACTIVE；`completeness={has_diagnosis:1, has_data:0}`；**该 Goal 下无 Tracker 行**
- 验证方式: 集成测试 + DB 断言

**AC-1.2: review 更新**
- 前置条件: 存在 ACTIVE Goal
- 触发动作: `PUT /goals/{id}` 带 `review`（如 `"每月定投 $500"`）+ `review_time`
- 预期结果: GET goal 后 `review` / `review_time` 可见；`tracker_goal` 表有对应列值
- 验证方式: API 测试 + DB 断言

#### F-3/F-4：列表与统计（P0）

**AC-2.1: Plan suggested 列表**
- 前置条件: 用户有 2 条 INACTIVE + 1 条 ACTIVE Goal，均有 diagnosis_content
- 触发动作: `GET /goals?has_diagnosis=true`，前端筛 `status=INACTIVE`
- 预期结果: 全量 3 条有诊断；Next step 展示 2 条 INACTIVE
- 验证方式: API 测试

**AC-2.2: My Goals 统计**
- 前置条件: 用户历史上首条**已激活** Goal created=T1（该 Goal 现为 DELETED，但曾激活并建过 Tracker）、另有 2 ACTIVE Goal、2 ACTIVE tracker
- 触发动作: `GET /goals-stats`（缓存 miss；owner 由 JWT 解析）
- 预期结果: `first_created=T1`, `active_count=2`, `active_trackers_count=2`；响应写入 Redis TTL 1d
- 验证方式: API 测试 + Redis key 断言

#### F-5：激活（P0）

**AC-3.1: INACTIVE → ACTIVE**
- 前置条件: 存在 INACTIVE Goal（下属无 Tracker）
- 触发动作: `PUT /goals/{id}` status=ACTIVE + has_data=1 + **tracker_specs（≥1）** + current/target value
- 预期结果: status=ACTIVE；响应 `completeness.has_data=1`；**下属 Tracker 已创建**；`GET enrich_trackers=true` 可见
- 验证方式: 集成测试

**AC-3.2: 非会员 ACTIVE 超限**
- 前置条件: 非会员用户已有 `maxActiveCountPerOwnerNonMember` 条 ACTIVE Goal（配置默认 3）
- 触发动作: `POST /goals` status=ACTIVE 或 `PUT` 激活第 N+1 条
- 预期结果: `GOAL_COUNT_LIMIT_EXCEEDED`；kmember 返回非会员（或查询失败按非会员）
- 验证方式: 集成测试 + 配置 mock

**AC-3.3: 会员 ACTIVE 更高配额**
- 前置条件: 会员用户 ACTIVE Goal 数 = `maxActiveCountPerOwnerNonMember` 且 < `maxActiveCountPerOwnerMember`
- 触发动作: `POST /goals` status=ACTIVE（kmember mock 为付费会员）
- 预期结果: 创建成功（非会员同数量会失败）
- 验证方式: 集成测试

#### F-6：删除（P0）

**AC-4.1: 删除 Goal 级联删 Tracker**
- 前置条件: Goal 下有 ≥1 ACTIVE tracker
- 触发动作: `PUT /goals/{id}` status=DELETED
- 预期结果: Goal status=DELETED；下属 tracker 全部 status=DELETE；`tracker_record.goal_id` 不变；stats 缓存失效
- 验证方式: DB 断言 + Redis key miss

### 7.2 非功能验收标准

| 指标 | 标准值 | 验证方式 |
|------|--------|---------|
| stats 缓存命中 P99 | ≤ 50ms | 压测 |
| listGoals P99 | ≤ 300ms | 压测 |

### 7.3 设计约束

#### 架构约束
- Goal 写路径必须经 opensocial → edgen-tracker Dubbo，禁止前端直连 tracker 服务。

#### API 契约约束
- `INACTIVE` 拼写固定，不可用 `UNACTIVE` / `PENDING`。
- `has_diagnosis=true` 时服务端必须过滤空串与无效 JSON。

#### 数据模型约束
- `tracker_goal.metrics` 保持不透明 JSON，服务端不做结构校验。
- 软删 Goal 使用 status=DELETED，不做物理删除。

#### 限额约束
- ACTIVE Goal 上限：`count(status=ACTIVE)` 与会员态对应的 `maxActiveCountPerOwner*` 比较。
- INACTIVE Goal 上限：不区分会员，统一 `maxInactiveCountPerOwner`。
- ACTIVE 限额会员态由 **edgen-tracker** `KMemberReference` 查 kmember 解析；kmember 失败按非会员限额；**不**经 OpenAPI / Dubbo 请求体传递。

#### 性能约束

| 指标 | 约束值 | 说明 |
|------|--------|------|
| stats 缓存 TTL | 86400s | 用户分析要求 1 天 |
| listGoals 默认 limit | 20 | 防止 Plan 一次拉取过大 |

### 7.4 验收标准汇总

| 功能 | 优先级 | AC 数量 | 覆盖范围 |
|------|--------|---------|---------|
| 数据模型 | P0 | 2 | 创建 + review |
| 列表统计 | P0 | 2 | Plan + My Goals |
| 激活 | P0 | 1 | 状态转迁 |
| 删除 | P0 | 1 | 级联删 Tracker + 缓存 |
| **合计** | — | **6** | — |

---

## 8. 未来增强（可选）

- **GET /meta/checkup-dimensions**：可选；§4.1.3 已冻结，前端亦可内置常量表。
- **Goal COMPLETED 产品化**：V2.8.0 未暴露，后续庆祝 / 归档流程可启用。
- **stats 近实时**：若产品不满 1 天缓存，可改 TTL 或订阅式失效。

---

## 9. 待产品/研发确认项

与 [§1.9](#19-待产品研发确认项) 摘要一致，展开说明如下。

### PC-1：Goal 页 4 个推荐 Goal + 预设首问

| 项 | 说明 |
|----|------|
| **背景** | My Goals 列表在进行中 Goal 较少时展示推荐区，引导用户通过 Chat 创建新 Goal |
| **待 @航博** | 研究当前诊断引擎 / AI Ed **实际可支持**的推荐场景（对应哪些 `dimension` code、是否需账户数据等） |
| **待 @产品徐平** | 确定最终 **4 个**推荐项的文案、排序与展示规则（是否与 Engine sort 完全一致） |
| **待 @前端** | 点击推荐卡时将**预设首问**传入 Chat 首条消息（或 Ed 约定的 query 参数）；无后端接口时前端配置表驱动 |
| **产出物** | 推荐配置表：`{ dimension_code?, title, preset_question, sort }` × 4 |

### PC-2：删除 Goal 时级联删除 Tracker

| 项 | 说明 |
|----|------|
| **技术已定** | 删除 Goal（`status=DELETED`）时，下属 Tracker **必须**软删（`status=DELETE`）。保留 Goal 而删 Tracker 或反之均无业务意义 |
| **待 @产品徐平** | 若用户删除 Goal 后仍需要原 Tracker 监控能力：是否在产品上引导用户**单独新建 Tracker**（不挂靠 Goal）？删除二次确认弹窗文案、按钮与后续入口如何设计 |
| **关联** | 决策 5（§1.6）、`PUT /goals/{id}` 删除约定（§4.3.5）、AC-4.1 |
