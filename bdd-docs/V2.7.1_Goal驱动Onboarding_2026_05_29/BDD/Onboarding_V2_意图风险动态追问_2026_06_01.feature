# language: zh-CN
功能: V2.7.1 Goal 驱动 Onboarding V2（意图识别到结果承接）
  为了让用户用最少负担完成意图识别并获得可执行 goal 与 tracker
  作为首次进入或需重走 V2 onboarding 的用户
  我希望在动态追问中被准确理解，并在 chat 收到首份可读报告

  # ========== 产物作用说明 ==========
  # contract_ref: Onboarding_V2_意图风险动态追问_2026_05_29_fused.contract.json
  # feature_role: 人类可读执行规格（前端实现、自检、评审）
  # contract_role: 机器可读契约（scene/testid/node/route/open_issues）
  # source_of_truth: testid/node 以 contract.testid_catalog 为单一事实源

  # ========== 元素映射表 ==========
  #| onboarding-step1-intent-question-title | 87676:35108 | Step1 意图问题标题
  #| onboarding-step1-intent-option-item | 87676:35111 / 87676:35114 / 87676:35117 / 87676:35120 | Step1 意图选项项
  #| onboarding-step1-intent-option-loss | 87676:35111 | Step1 选项1（保本）
  #| onboarding-step1-intent-option-profit | 87676:35114 | Step1 选项2（当前持仓增益）
  #| onboarding-step1-intent-option-opportunity | 87676:35117 | Step1 选项3（追逐机会）
  #| onboarding-step1-intent-option-review | 87676:35120 | Step1 选项4（组合复盘优化）
  #| onboarding-step1-intent-custom-input | 87676:35122 | Step1 自定义输入框（不选预设可直接提交）
  #| onboarding-step2-market-question-container | 87676:35082 | Step2 市场问题容器（onboarding 問題 Frame）
  #| onboarding-step2-market-option-item | 87676:35082 | Step2 市场选项（Frame 级，叶子待补）
  #| onboarding-step2-risk-question-container | 87676:35082 | Step2 风险偏好问题容器（onboarding 問題 Frame）
  #| onboarding-step2-risk-option-item | 87676:35082 | Step2 风险偏好选项（Frame 级，叶子待补）
  #| onboarding-step2-p5-portfolio-question | 87676:35082 | P5 是否有组合问题
  #| onboarding-step2-p5-portfolio-option-no | 87676:35082 | P5 还没有选项
  #| onboarding-step2-p5-portfolio-option-has | 87676:35378 | P5 有组合（上传截图/外部账号）选项
  #| onboarding-step3-dynamic-question-container | 87676:35082 | Step3 AI 动态追问容器（onboarding 問題 Frame）
  #| onboarding-step3-budget-option-item | 87676:35082 | 路径 F 预算选项（Frame 级，叶子待补）
  #| onboarding-step3-sector-multiselect-item | 87676:35082 | 路径 F 板块多选项（Frame 级，叶子待补）
  #| onboarding-step3-benchmark-option-item | 87676:35082 | 路径 A/N 基准选项（Frame 级，叶子待补）
  #| onboarding-step3-outperform-option-item | 87676:35082 | 路径 A/N 超额目标选项（Frame 级，叶子待补）
  #| onboarding-step4-loading-screen | 87676:35281 | Step4 Loading 页面
  #| onboarding-step4-loading-text | 87676:39056 | Loading 文案
  #| onboarding-step5-goal-card | 87676:37063 | Step5 goal 卡片
  #| onboarding-step5-tracker-list | 87676:37315 | Step5 tracker 列表
  #| onboarding-step5-main-cta | 87676:37287 | Step5 主 CTA「确认，开始 ->」
  #| onboarding-step5-feedback-input | 87676:35224 | Step5 不太对反馈输入框（onboarding-输入答案 Frame）
  #| onboarding-paywall-sheet | 87676:38462 | Paywall 底部弹窗
  #| onboarding-paywall-cta-upgrade | 87676:38463 | Paywall 立即升级按钮
  #| onboarding-paywall-cta-free | 87676:38463 | Paywall 先体验免费按钮
  #| onboarding-chat-entry | 87676:38965 | Chat 页面入口
  #| onboarding-chat-first-report-card | 87676:38965 | Chat 首份 tracker 报告卡片
  #| onboarding-chat-report-expand-btn | 87676:38965 | 首份报告展开按钮（报告卡片级）
  #| onboarding-chat-ed-opening-text | 87676:38969 | Ed 开场文案

  背景:
    假如 用户已登录且 v2_onboarding_completed 为 false
    而且 用户从冷启动进入 V2 onboarding

  @ui @function @smoke @sceneId(ONBV2-001)
  场景: ONBV2-001 - Step1 展示 4 个预设意图并支持自定义输入提交
    当 用户进入 Step1
    那么 用户应看到任务化入口问题
    而且 意图问题标题 testid "onboarding-step1-intent-question-title" 应可见
    而且 意图选项 testid "onboarding-step1-intent-option-item" 应可见
    而且 自定义输入 testid "onboarding-step1-intent-custom-input" 应可见
    # PRD 来源: Story E1-1 / AC1-AC6

  @ui @function @smoke @sceneId(ONBV2-002)
  场景: ONBV2-002 - Step1 任一选项点击后直接进入 Step2 市场问题
    当 用户点击意图选项 testid "onboarding-step1-intent-option-item"
    那么 用户应直接进入 Step2 市场问题
    而且 市场问题容器 testid "onboarding-step2-market-question-container" 应可见
    # PRD 来源: Story E1-1 / AC3-AC4

  @ui @function @smoke @sceneId(ONBV2-003)
  场景: ONBV2-003 - Step2 先问市场再问风险并按 Persona 分流
    假如 用户已完成 Step1 选择
    当 用户点击市场选项 testid "onboarding-step2-market-option-item"
    那么 风险问题容器 testid "onboarding-step2-risk-question-container" 应可见
    当 用户点击风险选项 testid "onboarding-step2-risk-option-item"
    那么 P1-P4 用户应进入 Step3 动态追问
    而且 P5 用户应进入是否有组合问题 testid "onboarding-step2-p5-portfolio-question"
    # PRD 来源: Story E2-1 / AC1-AC3; Story E2-2 / AC1-AC3

  @ui @function @edge-case @sceneId(ONBV2-004)
  场景: ONBV2-004 - P5 选择还没有时直接进 chat 且不弹 paywall
    假如 用户位于 P5 组合问题 testid "onboarding-step2-p5-portfolio-question"
    当 用户点击还没有选项 testid "onboarding-step2-p5-portfolio-option-no"
    那么 用户应跳过 Step3/Step4/Step5 直接进入 chat
    而且 Chat 入口 testid "onboarding-chat-entry" 应可见
    而且 Paywall 弹窗 testid "onboarding-paywall-sheet" 不应出现
    # PRD 来源: Story E2-3 / AC3; Story E6-1 / AC1-AC6

  @ui @function @smoke @sceneId(ONBV2-005)
  场景: ONBV2-005 - P5 选择有组合时走 G 路径进入 Loading
    假如 用户位于 P5 组合问题 testid "onboarding-step2-p5-portfolio-question"
    当 用户点击有组合选项 testid "onboarding-step2-p5-portfolio-option-has"
    那么 用户应进入 Step4 Loading
    而且 Loading 页面 testid "onboarding-step4-loading-screen" 应可见
    # PRD 来源: Story E2-3 / AC4; Story E3-U / AC3-AC4

  @ui @function @smoke @sceneId(ONBV2-006)
  场景: ONBV2-006 - 路径 N 使用最少问题并跳过组合与启动资金
    假如 用户在 Step1 选择了新手入门路径
    当 用户进入 Step3
    那么 用户应只被问对标与超额目标
    而且 基准选项 testid "onboarding-step3-benchmark-option-item" 应可见
    而且 超额目标选项 testid "onboarding-step3-outperform-option-item" 应可见
    而且 Step3 不应出现组合上传问题 testid "onboarding-step2-p5-portfolio-question"
    # PRD 来源: Story E3-N / AC1-AC8

  @ui @function @smoke @sceneId(ONBV2-007)
  场景: ONBV2-007 - 路径 A 有组合时自动推荐基准并可更换
    假如 用户在路径 A 上传了组合
    当 系统完成组合解析
    那么 用户应收到自动推荐的基准建议
    而且 基准选项 testid "onboarding-step3-benchmark-option-item" 应可见
    而且 超额目标选项 testid "onboarding-step3-outperform-option-item" 应可见
    # PRD 来源: Story E3-A / AC1-AC8

  @ui @function @smoke @sceneId(ONBV2-008)
  场景: ONBV2-008 - 路径 F 收集预算和板块多选
    假如 用户在 Step1 选择了机会追逐路径
    当 用户进入 Step3 动态追问容器 testid "onboarding-step3-dynamic-question-container"
    那么 用户应被收集预算与板块偏好
    而且 预算选项 testid "onboarding-step3-budget-option-item" 应可见
    而且 板块多选项 testid "onboarding-step3-sector-multiselect-item" 应可见
    # PRD 来源: Story E3-F / AC1-AC6

  @ui @function @smoke @sceneId(ONBV2-009)
  场景: ONBV2-009 - 路径 G 强制上传组合且不问额外参数
    假如 用户在 Step1 选择了组合体检路径
    当 用户进入组合采集步骤
    那么 用户应只能上传组合继续
    而且 有组合选项 testid "onboarding-step2-p5-portfolio-option-has" 应可见
    而且 还没有选项 testid "onboarding-step2-p5-portfolio-option-no" 不应出现
    # PRD 来源: Story E3-G / AC1-AC5

  @ui @function @smoke @sceneId(ONBV2-010)
  场景: ONBV2-010 - Loading 完成 goal/tracker 生成并支持超时降级
    假如 用户已在 Step5 前进入 Loading
    当 系统执行 goal 与 tracker 生成
    那么 用户应看到生成中过渡状态
    而且 Loading 页面 testid "onboarding-step4-loading-screen" 应可见
    而且 Loading 文案 testid "onboarding-step4-loading-text" 应可见
    而且 超时时应进入降级结果页
    # PRD 来源: Story E4-1 / AC1-AC6

  @ui @function @smoke @sceneId(ONBV2-011)
  场景: ONBV2-011 - 结果页展示 goal 与 tracker 并提供确认 CTA
    假如 用户完成 Loading
    当 用户查看结果页
    那么 用户应看到可执行的 goal 与 tracker
    而且 goal 卡片 testid "onboarding-step5-goal-card" 应可见
    而且 tracker 列表 testid "onboarding-step5-tracker-list" 应可见
    而且 主 CTA testid "onboarding-step5-main-cta" 应显示文本 "确认，开始 ->"
    # PRD 来源: Story E4-2 / AC1-AC8

  @ui @function @edge-case @sceneId(ONBV2-012)
  场景: ONBV2-012 - 结果页点不太对可回退重问
    假如 用户位于结果页并认为目标不准确
    当 用户选择不太对并输入反馈 testid "onboarding-step5-feedback-input"
    那么 系统应按解析意图回退到 Step1 或 Step2 或 Step3
    而且 回退后应保留未变更字段
    # PRD 来源: V2 PRD 4.5.3 / 不太对分支

  @ui @function @smoke @sceneId(ONBV2-013)
  场景: ONBV2-013 - 点击确认后弹出可关闭的 Paywall
    假如 用户位于结果页
    当 用户点击主 CTA testid "onboarding-step5-main-cta"
    那么 Paywall 弹窗 testid "onboarding-paywall-sheet" 应可见
    而且 升级按钮 testid "onboarding-paywall-cta-upgrade" 应可见
    而且 免费体验按钮 testid "onboarding-paywall-cta-free" 应可见
    # PRD 来源: Story E5-1 / AC1-AC6

  @ui @function @smoke @sceneId(ONBV2-014)
  场景: ONBV2-014 - 关闭 Paywall 后进入 chat 并收到首份报告卡片
    假如 用户已关闭 Paywall 或选择免费体验
    当 用户进入 chat
    那么 用户应收到首份 tracker 报告承接
    而且 Chat 入口 testid "onboarding-chat-entry" 应可见
    而且 首份报告卡片 testid "onboarding-chat-first-report-card" 应可见
    而且 展开按钮 testid "onboarding-chat-report-expand-btn" 应可见
    而且 Ed 开场文案 testid "onboarding-chat-ed-opening-text" 应可见
    # PRD 来源: Story E5-2 / AC1-AC6
