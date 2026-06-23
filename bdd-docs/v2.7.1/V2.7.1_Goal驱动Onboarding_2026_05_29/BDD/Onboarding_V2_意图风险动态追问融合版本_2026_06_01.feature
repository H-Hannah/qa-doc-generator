# language: zh-CN
# agent_profile: frontend-implementation
# contract_mode: embedded
# source_feature: Onboarding_V2_意图风险动态追问_2026_05_29_fused.feature
# source_contract: Onboarding_V2_意图风险动态追问_2026_05_29_fused.contract.json
# figma_file_key: 5u9TvHh6FzxydDBW6ncDja
# figma_entry_node: 87763:40564
#
# @agent.routes
# - step1: /onboarding/intent
# - step2: /onboarding/profile
# - step3: /onboarding/dynamic
# - step4: /onboarding/loading
# - step5: /onboarding/result
# - paywall: /onboarding/paywall
# - chat: /chat
#
# @agent.state
# - v2_onboarding_completed: boolean
# - onboarding_stage: step1|step2|step3|step4|step5|paywall|chat
# - onboarding_page_flow_pending: boolean(localStorage)
# - selected_intent: preset|string(custom)
# - selected_market: enum
# - selected_risk: enum(5-level)
# - portfolio_status: none|connected|uploaded|skipped
#
# @agent.api_contract
# - POST /goals:
#     success -> tool_message.type=confirmed -> set onboarding_page_flow_pending=true -> route step4
#     error GOAL_COUNT_LIMIT_EXCEEDED -> tool_message.type=save_failed -> stay current context
# - POST /api/onboarding/generate:
#     success -> trackers[] + diagnosticCards[] + trackerSource
#     timeout/fail -> show fallback copy, allow continue
# - POST /api/onboarding/complete:
#     set v2_onboarding_completed=true, finalize onboarding
#
# @agent.interactive_tool_contract
# - stream event: interactive-tool -> finish(reason=interactive-tool)
# - submit tool result with role=tool (no user bubble)
# - tools: ask_user_question, request_portfolio, save_goal
# @agent.scenario_layers
# - @api_contract: 后端/交互协议文档有明确接口或字段契约
# - @flow_rule: 产品流程与前端行为规则, 用于实现与验收
#
# @agent.figma_leaf_todo
# - refreshed: p5 portfolio question/options + chat report expand button leaf node resolved
# - partial: step2/step3 dynamic option sets still reuse shared component nodes (figma view-seat rate limit)
#
# @agent.testid_catalog
# - onboarding-step1-intent-question-title: 87676:35108
# - onboarding-step1-intent-option-loss: 87676:35111
# - onboarding-step1-intent-option-profit: 87676:35114
# - onboarding-step1-intent-option-opportunity: 87676:35117
# - onboarding-step1-intent-option-review: 87676:35120
# - onboarding-step1-intent-custom-input: 87676:35122
# - onboarding-step2-market-question-container: 87676:35082
# - onboarding-step2-market-question-container: 88993:38453
# - onboarding-step2-market-option-item: 88993:38460 (shared component leaf)
# - onboarding-step2-risk-question-container: 88993:38453
# - onboarding-step2-risk-option-item: 88993:38463 (shared component leaf)
# - onboarding-step2-p5-portfolio-question: 89113:38501
# - onboarding-step2-p5-portfolio-option-no: 89113:38510
# - onboarding-step2-p5-portfolio-option-has: 89113:38504
# - onboarding-step3-dynamic-question-container: 88993:38453
# - onboarding-step3-budget-option-item: 88771:38164 (shared component leaf)
# - onboarding-step3-sector-multiselect-item: 88993:38460 (shared component leaf)
# - onboarding-step3-benchmark-option-item: 88771:38296 (shared component leaf)
# - onboarding-step3-outperform-option-item: 88771:38299 (shared component leaf)
# - onboarding-step4-loading-screen: 87676:35281
# - onboarding-step4-loading-text: 87676:39056
# - onboarding-step5-goal-card: 87676:37063
# - onboarding-step5-tracker-list: 87676:37315
# - onboarding-step5-main-cta: 87676:37287
# - onboarding-step5-feedback-input: 87676:35224
# - onboarding-paywall-sheet: 87676:38462
# - onboarding-paywall-cta-upgrade: 87676:38463
# - onboarding-paywall-cta-free: 87676:38463
# - onboarding-chat-entry: 87676:38965
# - onboarding-chat-first-report-card: 87676:38965
# - onboarding-chat-report-expand-btn: 87676:39012
# - onboarding-chat-ed-opening-text: 87676:38969

功能: V2.7.1 Goal驱动Onboarding 前端可编码融合规范
  为了让前端 agent 可直接按用户链路 + 交互细节完成页面开发
  作为负责 Onboarding V2 的前端实现者
  我希望在一份 feature 中同时拿到行为场景和实现契约

  背景:
    假如 用户已登录
    而且 用户档案字段 "v2_onboarding_completed" 为 false
    而且 当前会话是冷启动进入 onboarding

  规则: Step1 意图采集规则
    @ui @function @sceneId(ONBV2-AGENT-001)
    场景: Step1 展示 4 个预设意图并允许自定义输入
      当 用户进入 Step1
      那么 意图问题标题 testid "onboarding-step1-intent-question-title" 应可见
      而且 意图问题标题 testid "onboarding-step1-intent-question-title" 应显示文本 "If I could help you handle one thing first, which one would you want it to be most?"
      而且 应显示以下目标选项:
        | 选项文案 | testid |
        | Just don't lose money | onboarding-step1-intent-option-loss |
        | Want to make more profit from current holdings | onboarding-step1-intent-option-profit |
        | Want to catch the next growth opportunity | onboarding-step1-intent-option-opportunity |
        | Help me continuously optimize and review my portfolio | onboarding-step1-intent-option-review |
      而且 自定义输入 testid "onboarding-step1-intent-custom-input" 应可见
      而且 页面不应出现 "undecided" 预设选项

    @ui @function @sceneId(ONBV2-AGENT-002)
    场景: Step1 预设单选覆盖与自定义提交并存
      当 用户点击任一预设意图
      那么 仅该项保持选中状态
      当 用户不选预设而提交自定义输入
      那么 系统应接受输入并进入 Step2

  规则: Step2 市场与风险分流规则
    @ui @function @sceneId(ONBV2-AGENT-003)
    场景: Step2 必须先市场后风险
      当 用户进入 Step2
      那么 市场问题容器 testid "onboarding-step2-market-question-container" 应可见
      而且 应显示市场问题标题和单选选项区域
      而且 应显示以下市场选项:
        | 选项标识 | testid |
        | market-option-1 | onboarding-step2-market-option-item |
        | market-option-2 | onboarding-step2-market-option-item |
        | market-option-3 | onboarding-step2-market-option-item |
      当 用户完成市场选择
      那么 风险问题容器 testid "onboarding-step2-risk-question-container" 应可见
      而且 应显示风险问题标题和 5 档风险选项
      而且 应显示以下风险选项:
        | 风险档位文案 | testid |
        | 保守 | onboarding-step2-risk-option-item |
        | 稳健 | onboarding-step2-risk-option-item |
        | 平衡 | onboarding-step2-risk-option-item |
        | 进取 | onboarding-step2-risk-option-item |
        | 激进 | onboarding-step2-risk-option-item |

    @ui @function @sceneId(ONBV2-AGENT-004)
    场景: 风险选择后按 Persona 分流
      假如 用户已完成 market + risk 选择
      那么 P1-P4 用户应进入 Step3 动态追问
      而且 P5 用户应进入组合问题 testid "onboarding-step2-p5-portfolio-question"
      而且 P5 组合问题应展示以下选项:
        | 选项文案 | testid |
        | 还没有 | onboarding-step2-p5-portfolio-option-no |
        | 有组合 | onboarding-step2-p5-portfolio-option-has |

    @ui @function @edge-case @sceneId(ONBV2-AGENT-005)
    场景: P5 选择无组合时直接进 chat 且不弹 paywall
      假如 用户位于 P5 组合问题
      当 用户点击 testid "onboarding-step2-p5-portfolio-option-no"
      那么 路由应进入 chat
      而且 testid "onboarding-chat-entry" 应可见
      而且 testid "onboarding-paywall-sheet" 不应出现

    @ui @function @flow_rule @sceneId(ONBV2-AGENT-005A)
    场景: P5 选择有组合时进入 loading 并继续主链路
      假如 用户位于 P5 组合问题
      当 用户点击 testid "onboarding-step2-p5-portfolio-option-has"
      那么 路由应进入 Step4
      而且 testid "onboarding-step4-loading-screen" 应可见
      而且 页面不应直接进入 chat

    @ui @function @flow_rule @sceneId(ONBV2-AGENT-018)
    场景: Memory 命中 risk_preference 时跳过 Step2
      假如 后端返回已命中的 risk_preference 记忆字段
      当 用户完成 Step1 并进入主链路
      那么 前端应跳过 Step2 并进入下一步骤
      而且 页面不应渲染风险问题容器 testid "onboarding-step2-risk-question-container"

  规则: Step3 动态追问规则
    @ui @function @sceneId(ONBV2-AGENT-006)
    场景: 路径 N 仅问基准与超额目标
      假如 用户进入路径 N 的 Step3
      那么 动态追问容器 testid "onboarding-step3-dynamic-question-container" 应可见
      而且 testid "onboarding-step3-benchmark-option-item" 应可见
      而且 基准问题应显示可选基准列表
      而且 基准问题至少包含以下候选:
        | 基准候选 | testid |
        | SPY | onboarding-step3-benchmark-option-item |
        | QQQ | onboarding-step3-benchmark-option-item |
      而且 testid "onboarding-step3-outperform-option-item" 应可见
      而且 超额目标问题应显示目标幅度选项
      而且 超额目标至少包含以下候选:
        | 目标候选 | testid |
        | outperform-target-1 | onboarding-step3-outperform-option-item |
        | outperform-target-2 | onboarding-step3-outperform-option-item |
      而且 页面不应出现组合上传问题

    @ui @function @sceneId(ONBV2-AGENT-007)
    场景: 路径 F 收集预算与板块偏好
      假如 用户进入路径 F 的 Step3
      那么 动态追问容器 testid "onboarding-step3-dynamic-question-container" 应可见
      而且 testid "onboarding-step3-budget-option-item" 应可见
      而且 预算问题应显示预算档位选项
      而且 预算问题至少包含以下候选:
        | 预算候选 | testid |
        | budget-option-1 | onboarding-step3-budget-option-item |
        | budget-option-2 | onboarding-step3-budget-option-item |
      而且 testid "onboarding-step3-sector-multiselect-item" 应可见
      而且 板块偏好应支持多选
      而且 板块偏好至少包含以下候选:
        | 板块候选 | testid |
        | sector-option-1 | onboarding-step3-sector-multiselect-item |
        | sector-option-2 | onboarding-step3-sector-multiselect-item |
        | sector-option-3 | onboarding-step3-sector-multiselect-item |

  规则: Step4 Loading 与生成规则
    @ui @function @api_contract @sceneId(ONBV2-AGENT-008)
    场景: 进入 Loading 后调用 generate 接口
      假如 用户通过 save_goal 确认或有组合路径进入 Loading
      当 页面进入 Step4
      那么 testid "onboarding-step4-loading-screen" 应可见
      而且 应调用 POST "/api/onboarding/generate"
      而且 成功时返回 trackers 和 diagnosticCards

    @ui @function @edge-case @api_contract @sceneId(ONBV2-AGENT-009)
    场景: generate 超时或失败走降级
      假如 用户位于 Step4
      当 generate 超时或返回失败
      那么 页面应展示降级文案 testid "onboarding-step4-loading-text"
      而且 用户可继续进入结果承接页面

  规则: Step5 结果与回退规则
    @ui @function @sceneId(ONBV2-AGENT-010)
    场景: 结果页展示 goal 与 tracker 并可确认
      假如 用户完成 Loading
      当 用户进入 Step5
      那么 testid "onboarding-step5-goal-card" 应可见
      而且 goal 卡片应包含标题、核心指标和目标值
      而且 testid "onboarding-step5-tracker-list" 应可见
      而且 tracker 列表应至少展示 1 条 tracker
      而且 testid "onboarding-step5-main-cta" 应可见
      而且 主 CTA 应显示文本 "确认，开始 ->"

    @ui @function @api_contract @sceneId(ONBV2-AGENT-011A)
    场景: Step5 不太对反馈被解析为 change_goal 时回退 Step1
      假如 用户在 Step5 点击 "不太对"
      当 用户提交的反馈被解析为 "change_goal"
      那么 系统应回退到 Step1
      而且 已采集且未修改的 risk/portfolio 字段应复用

    @ui @function @api_contract @sceneId(ONBV2-AGENT-011B)
    场景: Step5 不太对反馈被解析为 change_risk 时回退 Step2
      假如 用户在 Step5 点击 "不太对"
      当 用户提交的反馈被解析为 "change_risk"
      那么 系统应回退到 Step2
      而且 风险问题容器 testid "onboarding-step2-risk-question-container" 应可见

    @ui @function @api_contract @sceneId(ONBV2-AGENT-011C)
    场景: Step5 不太对反馈被解析为 change_field 时回退 Step3
      假如 用户在 Step5 点击 "不太对"
      当 用户提交的反馈被解析为 "change_field"
      那么 系统应回退到 Step3
      而且 动态追问容器 testid "onboarding-step3-dynamic-question-container" 应可见

  规则: Paywall 与 Chat 承接规则
    @ui @function @sceneId(ONBV2-AGENT-012)
    场景: 点击确认后弹出 paywall
      假如 用户位于 Step5
      当 用户点击主 CTA
      那么 testid "onboarding-paywall-sheet" 应可见
      而且 testid "onboarding-paywall-cta-upgrade" 应可见
      而且 升级按钮应显示文本 "立即升级"
      而且 testid "onboarding-paywall-cta-free" 应可见
      而且 免费按钮应显示文本 "先体验免费"

    @ui @function @sceneId(ONBV2-AGENT-013)
    场景: 关闭 paywall 后进入 chat 并出现首份报告卡
      假如 用户关闭 paywall 或选择免费体验
      当 用户进入 chat
      那么 testid "onboarding-chat-entry" 应可见
      而且 testid "onboarding-chat-first-report-card" 应可见
      而且 testid "onboarding-chat-report-expand-btn" 应可见
      而且 testid "onboarding-chat-ed-opening-text" 应可见
      当 用户点击 testid "onboarding-chat-report-expand-btn"
      那么 首份报告卡详情区应展开并展示评分维度
      而且 首份报告卡应至少包含以下信息区块:
        | 信息区块 | testid |
        | 报告标题区 | onboarding-chat-first-report-card |
        | 报告摘要区 | onboarding-chat-first-report-card |
        | 报告展开按钮 | onboarding-chat-report-expand-btn |

    @ui @function @flow_rule @edge-case @sceneId(ONBV2-AGENT-024)
    场景: 不升级且 credit 不足时报告仅展示前几行并遮挡
      假如 用户在 paywall 选择免费体验且账户 credit 不足
      当 用户进入 chat 首份报告卡
      那么 报告正文应仅展示前几行
      而且 其余内容应以遮挡层或渐变方式隐藏

  规则: 交互式工具与接口编排规则
    @api @function @api_contract @sceneId(ONBV2-AGENT-014)
    场景: save_goal 确认后前端先调 POST_goals 再进入 loading
      假如 用户在 save_goal 卡片点击确认
      当 前端调用 POST "/goals"
      那么 成功时应提交 role=tool 的 confirmed 消息
      而且 设置 "onboarding_page_flow_pending=true"
      而且 路由进入 Step4

    @api @function @api_contract @sceneId(ONBV2-AGENT-015)
    场景: interactive-tool 流程与 role_tool 提交契约
      当 SSE 输出 "interactive-tool"
      那么 本轮流应以 "finish(reason=interactive-tool)" 结束
      当 用户完成交互卡片后提交结果
      那么 消息 role 必须为 "tool"
      而且 不生成新的用户气泡

    @api @function @api_contract @sceneId(ONBV2-AGENT-026)
    场景: request_portfolio 返回 connected 或 uploaded 或 skipped 三态
      当 前端提交 request_portfolio 结果
      那么 tool_message.type 应为以下之一:
        | 返回类型 |
        | connected |
        | uploaded |
        | skipped |
      而且 connected 场景应携带资产列表
      而且 uploaded 场景应携带 imageUrl

    @ui @function @flow_rule @sceneId(ONBV2-AGENT-027)
    场景: 点击查看更多计划后应跳转 Tracker Tab
      假如 用户位于 chat 首份报告卡
      当 用户点击 "查看更多计划"
      那么 路由应跳转到 Tracker Tab
      而且 Tracker Tab 应保持与 Step5 tracker 数据一致

  规则: 中断恢复与完成收尾规则
    @api @function @api_contract @sceneId(ONBV2-AGENT-016)
    场景: pending 标记存在时冷启动直达 loading
      假如 localStorage 中 "onboarding_page_flow_pending" 为 true
      当 用户冷启动进入应用
      那么 路由应优先进入 Step4
      而且 不应回到 Step1

    @api @function @api_contract @sceneId(ONBV2-AGENT-017)
    场景: 结果确认调用 complete 收尾
      假如 用户在 Step5 点击确认开始
      当 前端调用 POST "/api/onboarding/complete"
      那么 用户字段 "v2_onboarding_completed" 应更新为 true
      而且 后续冷启动不应再次进入 onboarding 主链路
