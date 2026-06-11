# Onboarding 流程说明

V2 整体流程图，含各步骤调用的接口、参数、返回值。

---

## 1. 流程图

> **前置门禁（不在本流程图内）：** ③ 查询 opensocial 后，若已有 INACTIVE / ACTIVE / COMPLETED Goal，**不进入 Onboarding**（有草稿 → 跳转 Plan 页面 `plan_guide_resume`；已完成 → 进入主页）。以下流程图仅描述「无任何 Goal」的用户。

```mermaid
flowchart TD
    A["① 用户登录"] --> B["② 检查昵称"]
    B -- "无昵称" --> C["弹昵称设置框<br/>POST /v2/user<br/>→ 直调 ksocial"]
    C --> D["③ 门禁通过<br/>无任何 Goal<br/>（无 INACTIVE 且无 ACTIVE/COMPLETED）"]
    B -- "已有昵称" --> D["③ 门禁通过<br/>无任何 Goal<br/>（无 INACTIVE 且无 ACTIVE/COMPLETED）"]
    D --> E2{"上次是否在问答/持仓阶段退出？<br/>（尚未生成诊断草稿）"}
    E2 -- "本地有 chatId" --> Z["恢复上次 Onboarding Chat<br/>POST /api/stream（沿用 chatId）"]
    E2 -- "本地无 chatId" --> F["④ 创建新 Onboarding Chat<br/>POST /api/stream<br/>referenceType=onboarding_guide"]

    F --> H["⑤ 多轮问答<br/>Agent: ask_user_question<br/>收集意图/风险偏好等"]

    H --> I{"Agent 判断<br/>需要持仓?"}
    I -- "Yes" --> J["⑥ request_portfolio<br/>交互式工具<br/>→ SSE 结束，Chat 挂起"]

    I -- "不需要持仓" --> M2["⑨ Agent 模型推理诊断<br/>综合偏好+追问（无持仓数据）<br/>→ 合成 summary + riskItems + goalDraft"]

    J --> K["⑦ 前端展示持仓绑定 UI<br/>用户连接券商/上传截图"]
    K --> L["⑧ request_portfolio 返回<br/>tool_message → Agent 恢复<br/>（仅含链接结果，不含诊断）"]

    L --> L2["⑧.5 Agent 追问<br/>ask_user_question<br/>投资关注点/风险容忍度补充等"]

    L2 --> M2["⑨ Agent 模型推理诊断<br/>综合持仓数据+偏好+追问<br/>→ 合成 summary + riskItems + goalDraft"]

    M2 --> N2["⑩ present_risk_and_goals<br/>交互式工具<br/>→ 后端中间件保存 INACTIVE Goal<br/>→ SSE 结束，Chat 挂起"]

    N2 --> O2["⑪ 前端纯展示（不调接口）<br/>检测总结 + 风险项 + Goal 草稿<br/>（Goal 标题 + Tracker 标题，仅展示）"]

    O2 -- "接受草稿，继续激活" --> R2["⑫ present_risk_and_goals 返回<br/>tool_message：用户接受了这个草稿，请进行下一步"]
    O2 -- "拒绝建议，结束 Onboarding" --> X_REJ["提交 tool_message<br/>文案：用户拒绝了这个建议，请结束 Onboarding。<br/>引导用户可以进入Plan页面继续进行当前goal创建<br/>（仅提交 tool_message，不附带 onboarding_after）"]

    R2 --> P["Agent 继续收集字段<br/>ask_user_question"]

    P --> S{"字段齐备?"}
    S -- "字段未齐备" --> P["Agent 继续收集字段<br/>ask_user_question"]
    S -- "字段已齐备" --> T["⑬ manage_goal(action=save)<br/>→ 内部触发 save_goal 交互式工具"]

    T --> U["⑭ 前端渲染 Goal 卡片<br/>用户确认"]
    U --> V["⑮ POST /api/goals/confirm-save<br/>→ Goal 持久化"]
    V --> W["⑯ save_goal 返回成功<br/>tool_message → Agent"]

    W --> X_OK["⑯-B 提交 tool_message + onboarding_after<br/>文案：Goal 创建成功"]

    X_REJ --> Y["⑰ 激活欢迎引导<br/>Agent 生成总结+推荐卡片"]
    X_OK --> Y
```

---

## 2. 各步骤详细说明

### ② 检查昵称

**前端逻辑：**

```
用户登录后 → 检查 ksocial 是否有昵称
  ├── 无昵称 → 弹昵称设置框 → POST /v2/user（直调 ksocial）
  │             设置完成后继续
  └── 已有昵称 → 跳过
  ↓
进入 onboarding 路由决策
```

**读接口：** `GET /v2/user/{id}`（ksocial REST）返回 `UserResponse`，含 `nick_name` 字段。

> Opensocial 对应读接口：所有 Owner 查询（`GET /v2/owners/{UniqueKey}`、`GET /v2/owners` 等）响应也返回 `nick_name`。

---

### ③-a GET /api/user/onboarding-status

**用途：** 判断用户是否需走 onboarding

```typescript
// Response（MVP 简化：仅 not_started / completed 两态）
{
    onboardingStage: 'not_started' | 'completed',
}
```

**前端门禁逻辑（在进入 Onboarding 流程图之前执行）：**

```
查询 opensocial GET /goals?has_diagnosis=true
  │
  ├── 有 INACTIVE Goal → 不进入 Onboarding，跳转 Plan 页面（plan_guide_resume）
  ├── 有 ACTIVE / COMPLETED Goal → 不进入 Onboarding，进入主页
  │
  └── 无任何 Goal → 进入下方 Onboarding 流程图
        ├── 本地有 chatId → 恢复上次 Chat（草稿创建前的中途退出）
        └── 本地无 chatId → 创建新 Chat → POST /api/stream (referenceType=onboarding_guide)
```

---

### ③-b POST /v2/user（ksocial）

**请求：** `{ nick_name: string }`
**响应：** `UserResponse` 含 `nick_name` 字段

前端**直接调用 ksocial** REST API（`https://{region}-{environment}.social-api.{domain}/v2/user`），不经 perplexica。

> Opensocial 也有对应写接口 `POST /v2/owners/{owner_id}/setting`（扩展 `nick_name`），供 S2S 场景使用。读接口 `GET /v2/owners/{UniqueKey}` 等响应中也返回 `nick_name`。
>
> Memory 同步由 AI Ed 独立完成，不在本接口范围内。

---

### ④ POST /api/stream（referenceType=onboarding_guide）

**前端调用方式：**

```typescript
// 创建新 chat（无已有 chat 时）
const question = `[Meet Ed](referenceType=onboarding_guide)${
    nickname ? `\n我的名字是${nickname}` : ''
}`;
const { chatId } = await api.createChat({ question });
setResolvedChatId(chatId);

// 或打开已有 chat
setResolvedChatId(existingOnboardingChatId);
```

**后端处理：** 注入 onboarding 相关 system prompt + Skill，Agent 开始执行。

---

### ⑤ 多轮问答

Agent 通过 `ask_user_question` 交互式工具收集字段：

| 轮次 | 收集内容 | 工具 | 存储 |
|------|---------|------|------|
| 1 | 投资意图（Goal 类型） | `ask_user_question` 单选 | `save_onboarding_progress` |
| 2 | 风险偏好 | `ask_user_question` 单选（5 档） | `save_onboarding_progress` |
| 3~6 | 动态追问（0~4 轮） | `ask_user_question` 单选/多选 | `save_onboarding_progress` |

每轮流程：

```
Agent → ask_user_question → SSE(interactive-tool) → SSE finish
  ↓ 前端渲染选项卡片
用户选择 → tool_message → Agent 继续 → save_onboarding_progress
```

> `ask_user_question` 选项格式变更见 [analysis/ask-user-question-option-recommended.md](../analysis/ask-user-question-option-recommended.md)。

---

### ⑥ request_portfolio（交互式工具）

Agent 判断需要持仓时调用：

```json
{
    "name": "request_portfolio",
    "arguments": {
        "title": "让我了解一下你的资产情况",
        "connectLabel": "连接投资组合",
        "uploadLabel": "上传截图",
        "skipLabel": "以后再说"
    }
}
```

→ SSE 发出 `interactive-tool` 事件 → SSE `finish` → **Chat 挂起**

---

### ⑦ 前端持仓绑定 + 识别 + 保存

前端收到 `interactive-tool(toolName=request_portfolio)` 后渲染持仓绑定 UI。

用户选择 **上传截图/PDF** 时的完整流程（详见 [attachment-recognize-v2-changes.md](../analysis/attachment-recognize-v2-changes.md)）：

```
① 用户选择文件（图片 或 PDF）
② POST /api/attachments/upload 上传 → 返回 temp URL
     （PDF 限制：20MB / 50 页）
③ POST /api/portfolio/recognize 识别 → 返回结构化持仓数据
④ 前端展示结果，用户可修正（可选）
⑤ 用户确认 → 前端直写 Financial Planner
     → POST /v2/financial/accounts（创建 MANUAL 投资账户，如不存在）
     → POST /v2/financial/records 逐条写入持仓（type: POSITION_ASSET）
```

> `POST /api/portfolio/save` 为 Legacy wrapper，非 V2 主路径。详见 [holdings-api-migration-perplexica.md](../analysis/holdings-api-migration-perplexica.md) §2。

其他用户操作：

| 操作 | 行为 |
|------|------|
| 连接券商 | 跳转券商 OAuth 流程 → 回传 holdings（无需前端 save）|
| 跳过 | `hasBoundPortfolio=false`，跳过后续诊断 |

**持仓绑定后** → 不触发诊断，直接提交 tool_message 恢复 Chat。

---

### ⑧ request_portfolio 返回（语义化文案）

用户完成持仓绑定操作后，前端提交 tool_message **恢复 Chat**。`content` 为语义化自然语言，描述链接结果（不含诊断），Agent 据此决定下一步：

| 状态 | `content` 须传达的语义 |
|------|----------------------|
| 跳过 | 明确用户跳过持仓绑定，引导 Agent 不依赖持仓继续 |
| 成功 | 描述链接结果摘要（项数、平台等），引导 Agent 继续下一步 |
| 成功（延迟） | 说明链接已提交但数据同步延迟，引导 Agent 不等待、继续下一步 |

> content 具体格式（纯文本 or `JSON.stringify(对象)`）由前端自行设计，保持语义化即可。

```json
POST /api/stream {
    "messages": [{
        "chatId": "chat_xxx",
        "messageId": "msg_new",
        "role": "tool",
        "toolCallId": "tc_portfolio",
        // content：语义化自然语言，须包含操作结果 + 下一步引导
        // 格式由前端自行设计（纯文本 or JSON.stringify 均可）
        "content": "{toolMessage}",
        "searchMode": 1
    }]
}
```

Agent 收到后决定是否继续追问或直接进入诊断推理阶段。

---

### ⑧.5 Agent 追问（新增）

Agent 在获得持仓数据后，通过 `ask_user_question` 追问用户补充信息，确保诊断更精准：

| 追问维度 | 示例问题 | 目的 |
|---------|---------|------|
| 投资关注点 | "你目前最担心的投资问题是什么？" | 定位用户核心关切 |
| 风险容忍度补充 | "如果持仓回撤 15%，你会怎么做？" | 验证风险偏好 |
| 近期资金需求 | "未来 6 个月是否有大额支出计划？" | 影响流动性建议 |
| 投资期限 | "这笔钱你预计多久不会动用？" | 影响配置建议 |

> Agent 可根据已收集信息的完整度决定追问 0~3 轮。

---

### ⑨ Agent 模型推理诊断（新增）

Agent 综合以下信息进行推理，合成诊断结果：

1. **持仓数据** — `request_portfolio` 阶段获取的持仓结构（标的、比例、行业分布等）
2. **用户偏好** — Onboarding 对话中已收集的风险偏好、投资目标、投资期限
3. **追问补充** — ⑧.5 阶段追问得到的额外信息

Agent 推理输出：
- `summary`：2-4 句话的检测总结
- `riskItems`：3+ 条风险检测项，每条含标题、描述、风险等级
- `goalDraft`：一个推荐的 Goal 草稿（标题 + Tracker 标题，仅展示）

> **无独立诊断工具或接口。** 诊断完全由 Agent 利用模型能力在上下文中推理完成。

---

### ⑩ present_risk_and_goals（交互式工具，新增）

Agent 推理完成后调用（详见 [analysis/present-risk-and-goals-tool.md](../analysis/present-risk-and-goals-tool.md)）：

```json
{
    "name": "present_risk_and_goals",
    "arguments": {
        "summary": "你的投资组合整体风险偏高...",
        "riskItems": [
            {
                "title": "NVDA 个股集中度过高",
                "description": "NVDA 占你总持仓的 40%...",
                "riskLevel": "high"
            }
        ],
        "goalDraft": {
            "title": "把 NVDA 占比从 40% 降到 15%",
            "summary": "通过分批减持将 NVDA 单一个股占比从 40% 降低至 15%",
            "trackerSpecs": [
                {
                    "title": "NVDA 持仓占比监控",
                    "description": "监控 NVDA 占总持仓比例是否逐步降至目标水平"
                }
            ]
        }
    }
}
```

**参数说明：**

| 参数 | 必填 | 说明 |
|------|------|------|
| summary | 是 | Agent 推理合成的检测总结 |
| riskItems | 是 | 检测结果项数组（3+ 条），每条含 title / description / riskLevel |
| goalDraft | 是 | Goal 草稿，含 title / summary / trackerSpecs；goalId 由 Perplexica 注入 |

→ 后端中间件前置保存 INACTIVE Goal → 注入 goalId → SSE 发出 `interactive-tool(toolName=present_risk_and_goals)` 事件 → SSE `finish` → **Chat 挂起**。

> Agent 也可能根据情况**跳过**（如用户已选择跳过持仓绑定），直接进入字段收集阶段。

---

### ⑪ 前端纯展示

**用途：** 展示持仓检测结果 + Goal 草稿

**调用时机：** 前端收到 `present_risk_and_goals` 交互式工具后。

**注意：前端不调任何接口。** 所有展示数据已包含在交互式工具的参数中。

**展示三部分内容：**

```
┌──────────────────────────────────┐
│  检测总结（summary）              │
│  "你的投资组合整体风险偏高..."     │
├──────────────────────────────────┤
│  检测结果项（riskItems × N）       │
│  🔴 NVDA 个股集中度过高   高风险   │
│      NVDA 占你总持仓的 40%...     │
│  🟡 现金闲置比例偏高       中风险   │
│  🟢 债券久期偏短          低风险   │
│  ...（3+ 条）                    │
├──────────────────────────────────┤
│  Goal 草稿（仅展示）              │
│  📋 目标：把 NVDA 占比从 40%      │
│           降到 15%               │
│  📊 追踪：NVDA 持仓占比监控       │
│  （不设详细参数，后续走           │
│   manage_goal 正式创建）          │
└──────────────────────────────────┘
```

**前端处理：**

```typescript
function handlePresentRiskAndGoals(toolCall) {
    const { summary, riskItems, goalDraft } = toolCall.args;
    // goalDraft.goalId 由后端中间件注入；前端本地记住，confirm-save 时使用（不回传 Agent）
    const localGoalId = goalDraft.goalId;

    // 直接渲染，不调任何接口
    showDiagnosisResults({ summary, riskItems, goalDraft });

    const userChoice = await showContinueOrExitDialog();
    if (userChoice === 'exit') {
        // 拒绝建议：仅提交 tool_message，Agent 自行引导结束并提示进入 Plan 页面
        submitToolMessage(
            toolCall.toolCallId,
            '用户拒绝了这个建议，请结束 Onboarding。引导用户可以进入Plan页面继续进行当前goal创建。'
        );
        return;
    }
    // 接受草稿：提交 tool_message 恢复 Chat，进入字段补全流程
    submitToolMessage(toolCall.toolCallId, '用户接受了这个草稿，请进行下一步');
}
```

**Goal 草稿保存机制（后端中间件前置处理）：**

```
Agent 调用 present_risk_and_goals(args)
  ↓
后端中间件拦截
  ├── 调用 opensocial POST /goals
  │     { status: INACTIVE, title: args.goalDraft.title,
  │       category: inferredCategory,              // 中间件从 Chat 上下文推断
  │       dimension: inferredDimension,             // 中间件从 Chat 上下文推断
  │       diagnosis_content: JSON.stringify({summary, riskItems}),
  │       has_data: 0 }
  │     （tracker_specs 不传，不创建 Tracker）
  ├── 获取 goalId
  └── 注入 args
  ↓
发出 SSE interactive-tool → 前端收到含 goalId 的完整数据
```

> `category` / `dimension` 在 INACTIVE 创建时**必填**（见 [goal-api-v2-diff.md](../analysis/goal-api-v2-diff.md) §1 关键约束）。所有场景均由中间件从 Chat 上下文推断（维度 / category 名称在自然语言中携带）。

---

### ⑫ present_risk_and_goals 返回（用户接受草稿时）

用户接受诊断草稿并选择继续激活时，前端提交 tool_message 恢复 Chat。`content` 为语义化自然语言（纯文本或 `JSON.stringify(对象)` 均可），告知 Agent 用户已接受草稿：

```json
POST /api/stream {
    "messages": [{
        "chatId": "chat_xxx",
        "messageId": "msg_new",
        "role": "tool",
        "toolCallId": "tc_present_risk",
        "content": "用户接受了这个草稿，请进行下一步",
        "searchMode": 1
    }]
}
```

Agent 收到后继续补全字段 → `manage_goal(save)` → `confirm-save` 激活 Goal。

### ⑪→⑯ 用户拒绝建议时（提前结束 Onboarding，仅提交 tool_message）

用户拒绝诊断建议时，**不经过 ⑫–⑮**，直接提交一条 tool_message（不附带 onboarding_after），由 Agent 自行引导结束并提示用户可进入 Plan 页面：

```json
POST /api/stream {
    "messages": [
        {
            "chatId": "chat_xxx",
            "messageId": "msg_reject",
            "role": "tool",
            "toolCallId": "tc_present_risk",
            "content": "用户拒绝了这个建议，请结束 Onboarding。引导用户可以进入Plan页面继续进行当前goal创建。",
            "searchMode": 1
        }
    ]
}
```

INACTIVE Goal 草稿仍保留在 opensocial（`has_data=0`），用户可从 Plan 列表查看并继续创建。Agent 收到后自行输出结束语并引导用户进入 Plan 页面。

---

### ⑬ manage_goal(action=save)

Agent 字段齐备后调用，参数同 V1：

```json
{
    "name": "manage_goal",
    "arguments": {
        "action": "save",
        "title": "把 NVDA 占比从 40% 降到 15%",
        "summary": "降低单一个股集中度",
        "hasBoundPortfolio": true,
        "metrics": [
            {
                "metric_key": "max_position_pct",
                "weight": 1.0,
                "target_config": { "single_position_cap_pct": 15 }
            }
        ],
        "trackerSpecs": [...]
    }
}
```

→ 后端 middleware 检测 `action=save` → 内部 emit `save_goal` interactive-tool → SSE finish → Chat 挂起。

**goalId 规则（D-9）：**

- 前端从 SSE `goalDraft.goalId` 本地记住；`confirm-save` 请求体携带 `goalId` 激活 INACTIVE 草稿。
- Agent 调用 `manage_goal(action=save)` 时**不需要**携带 `goal_id`。

> `goalId` 与 `draft_id` 已统一为 Goal 主键 `id`；由前端本地持有，`confirm-save` 时携带（见 [changes-summary.md](../changes-summary.md) §ID 传递链路）。

---

### ⑭ POST /api/goals/confirm-save

**用途：** 前端确认保存 Goal，Perplexica 包装后调 OpenSocial `/goals`。

```typescript
// Request（统一请求体）
{
    goalId?: string,              // 存在时 → PUT /goals/{id} 激活；不存在时 → POST /goals 直建 ACTIVE
    title: string,
    summary: string,              // 用于更新 diagnosis_content 中的 summary 字段，riskItems 保留
    metrics: GoalMetricDraftInput[],
    trackerSpecs: TrackerSpec[],
    category?: GoalCategory,      // 可选
    dimension?: DimensionCode,    // 可选，Agent 层字符串枚举，中间件转 int code
    accountIds?: string[],
    deadline?: number,            // epoch ms（对应 opensocial deadline）
    valueUnit?: string,
    progressType?: string,        // PROGRESS_BAR | PROGRESS_RATE
    currentValue?: number,        // 默认 0
    targetValue?: number,         // 激活时必填
    hasBoundPortfolio?: boolean,  // Perplexica 内部标记，不传 opensocial
    goalSuggestionRef?: string,   // Perplexica 内部标记，不传 opensocial
}

// Response (success)
{
    confirmed: true,
    goalId: string,
    goalDetail: GoalDetailResponse,
}

// Response (failure)
{
    confirmed: true,
    saveError: {
        errorCode: 'GOAL_COUNT_LIMIT_EXCEEDED' | 'NETWORK_ERROR',
        errorMessage: string,
    },
}
```

---

### ⑮ save_goal 返回成功 → ⑯ 同时发 onboarding_after

> **⑯ 有两个入口，tool_message 引导文案不同：**
> - **⑮→⑯（本段）：** `Goal 创建成功`
> - **⑪→⑯（见上文）：** `用户拒绝了这个建议，请结束 Onboarding。引导用户可以进入Plan页面继续进行当前goal创建。`

前端一次 `POST /api/stream` 提交 **两条消息**：

```json
POST /api/stream {
    "messages": [
        {
            "chatId": "chat_xxx",
            "messageId": "msg_new",
            "role": "tool",
            "toolCallId": "tc_save_goal",
            "content": "Goal 创建成功",
            "searchMode": 1
        },
        {
            "chatId": "chat_xxx",
            "messageId": "msg_after",
            "role": "user",
            "content": "[onboarding_after](referenceType=onboarding_after)",
            "searchMode": 1
        }
    ]
}
```

**后端处理顺序：**

```
① tool_message → 更新 interactiveToolCall.result → Agent 收到 Goal 保存成功
② 继续执行 Agent → Agent 可能输出总结
③ 检测到下一条是 user(role) + referenceType=onboarding_after
④ 切换分支 → 注入 welcome guide system prompt
⑤ Agent 生成总结卡片 + 推荐 + 欢迎引导
```

一次性请求，Agent 先处理 save_goal 结果，再自动接 welcome guide，中间不额外中断。

---

## 4. 草稿 → 完成的 ID 传递链路（前端持有）

```
┌─────────────────────────────────┐
│  ⑩ present_risk_and_goals       │
│  后端中间件前置处理               │
│  → 调用 opensocial POST /goals   │
│  → 保存 INACTIVE Goal 草稿       │
│  → goalId 注入 goalDraft         │
└──────────────┬──────────────────┘
               │ SSE interactive-tool
               ▼
┌─────────────────────────────────────┐
│  前端本地记住 goalId                  │
│  accept 的 tool_message 恢复 Chat      │
└──────────────┬──────────────────────┘
               │
               ▼
┌─────────────────────────────────────┐
│  ⑬ manage_goal(action=save)          │
│  Agent 不传 goal_id                  │
│  → ⑭ save_goal 交互卡片              │
└──────────────┬──────────────────────┘
               │
               ▼
┌───────────────────────────────────────┐
│  ⑭ POST /api/goals/confirm-save       │
│  前端请求体携带本地 goalId            │
│  → INACTIVE → ACTIVE                 │
└───────────────────────────────────────┘
```

**规则（D-9）：** `goalId` 由前端从 SSE 取得并本地持有，仅在 `confirm-save` 时用于激活；不通过 tool_message 回传 Agent。

> **命名约定：** Perplexica 层使用 `goalId`；opensocial API 主键为 `id`（如 `PUT /goals/{id}`）。两者指向同一值（D-3）。

---

## 5. 接口总表

| 步骤 | 接口 | 服务 | 方法 | 调用方 | 用途 |
|------|------|------|------|--------|------|
| ③ | `GET /api/user/onboarding-status` | perplexica | GET | 前端 | 检查 onboarding 状态 |
| ③ | `POST /v2/user` | ksocial | POST | 前端直调 | 设置昵称 |
| ④ | `POST /api/stream` (referenceType=onboarding_guide) | perplexica | POST | 前端 | 创建/打开 onboarding chat |
| ⑤ | `ask_user_question` (interactive-tool) | perplexica Agent | — | Agent | 多轮问答 |
| ⑥ | `request_portfolio` (interactive-tool) | perplexica Agent | — | Agent | 请求绑定持仓，Chat 挂起 |
| ⑩ | `present_risk_and_goals` (interactive-tool) | perplexica Agent | — | Agent | **新增**：展示诊断结果 + Goal 草稿（前端不调接口） |
| ⑩ 内部 | `POST /goals` | opensocial | POST | perplexica → opensocial | 后端中间件前置保存 INACTIVE Goal 草稿 |
| ⑬ | `manage_goal(action=save)` | perplexica Agent | — | Agent | 收集齐字段后保存 Goal |
| ⑭ | `POST /api/goals/confirm-save` | perplexica | POST | 前端 | 确认保存 Goal（包装后调 opensocial） |
| ⑮ | `save_goal` 返回成功（同时发 onboarding_after） | perplexica | — | 前端 | 一次性提交 tool_message + user message，触发欢迎引导 |
| ⑯ | `POST /api/stream` (referenceType=onboarding_after) | perplexica | POST | 前端 | 激活欢迎引导 |

> **注意：** `POST /api/onboarding/diagnose` 在 V2 中**不再使用**。诊断由 Agent 在 Chat 中推理完成（Onboarding 和 Plan 均一致）。
