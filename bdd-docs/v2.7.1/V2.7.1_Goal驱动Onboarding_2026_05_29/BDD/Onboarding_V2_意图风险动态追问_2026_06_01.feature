# language: zh-CN
功能: V2.7.1 Goal 驱动 Onboarding V2（意图识别到结果承接）
  为了让用户用最少负担完成意图识别并获得可执行 goal 与 tracker
  作为首次进入或需重走 V2 onboarding 的用户
  我希望在动态追问中被准确理解，并在 chat 收到首份可读报告

  # ========== 产物作用说明 ==========
  # contract_ref: Onboarding_V2_意图风险动态追问_2026_06_01.contract.json
  # feature_role: 人类可读执行规格（前端实现、自检、评审）
  # contract_role: 机器可读契约（scene/node/route/open_issues）
  # source_of_truth: node 以 contract.node_catalog 为单一事实源

  # ========== 元素映射表（Figma Node） ==========
  #| onboarding-step1-intent-question-title | 87676:35108 | Step1 意图问题标题
  #| onboarding-step1-intent-option-item | 87676:35111 / 87676:35114 / 87676:35117 / 87676:35120 | Step1 意图选项项
  #| onboarding-step1-intent-custom-input | 87676:35122 | Step1 自定义输入框
  #| onboarding-step2-market-question-container | 88993:38453 | Step2 市场问题容器
  #| onboarding-step2-risk-question-container | 88993:38453 | Step2 风险偏好问题容器
  #| onboarding-step2-p5-portfolio-question | 89113:38501 | P5 是否有组合问题
  #| onboarding-step3-dynamic-question-container | 88993:38453 | Step3 动态追问容器
  #| onboarding-step4-loading-screen | 87676:35281 | Step4 Loading 页面
  #| onboarding-step4-loading-text | 87676:39056 | Loading 文案
  #| onboarding-step5-goal-card | 87676:37063 | Step5 goal 卡片
  #| onboarding-step5-tracker-list | 87676:37315 | Step5 tracker 列表
  #| onboarding-step5-main-cta | 87676:37287 | Step5 主 CTA
  #| onboarding-paywall-sheet | 87676:38462 | Paywall 弹窗
  #| onboarding-chat-first-report-card | 87676:38965 | Chat 首份报告卡片
  #| onboarding-chat-report-expand-btn | 87676:39012 | 报告展开按钮

  背景:
    假如 用户已登录且 v2_onboarding_completed 为 false
    而且 用户从冷启动进入 V2 onboarding

  @ui @function @smoke @sceneId(ONBV2-001)
  场景: ONBV2-001 - Step1 展示 4 个预设意图并支持自定义输入提交
    当 用户进入 Step1
    那么 用户应看到任务化入口问题
    而且 意图选项应可见
    而且 自定义输入区应可见
    # PRD 来源: Story E1-1 / AC1-AC6

  @ui @function @smoke @sceneId(ONBV2-002)
  场景: ONBV2-002 - Step1 任一选项点击后直接进入 Step2 市场问题
    当 用户点击任一意图选项
    那么 用户应直接进入 Step2 市场问题
    而且 市场问题容器应可见
    # PRD 来源: Story E1-1 / AC3-AC4

  @ui @function @smoke @sceneId(ONBV2-003)
  场景: ONBV2-003 - Step2 先问市场再问风险并按 Persona 分流
    假如 用户已完成 Step1 选择
    当 用户完成市场选择
    那么 风险问题容器应可见
    当 用户完成风险选择
    那么 P1-P4 用户应进入 Step3 动态追问
    而且 P5 用户应进入是否有组合问题
    # PRD 来源: Story E2-1 / AC1-AC3; Story E2-2 / AC1-AC3

  @ui @function @edge-case @sceneId(ONBV2-004)
  场景: ONBV2-004 - P5 选择还没有时直接进 chat 且不弹 paywall
    假如 用户位于 P5 组合问题
    当 用户点击还没有选项
    那么 用户应跳过 Step3/Step4/Step5 直接进入 chat
    而且 Chat 入口应可见
    而且 Paywall 弹窗不应出现
    # PRD 来源: Story E2-3 / AC3; Story E6-1 / AC1-AC6

  @ui @function @smoke @sceneId(ONBV2-005)
  场景: ONBV2-005 - P5 选择有组合时进入 Loading
    假如 用户位于 P5 组合问题
    当 用户点击有组合选项
    那么 用户应进入 Step4 Loading
    而且 Loading 页面应可见
    # PRD 来源: Story E2-3 / AC4; Story E3-U / AC3-AC4

  @ui @function @flow_rule @sceneId(ONBV2-005A)
  场景: ONBV2-005A - P5 有组合后继续走主链路而非直达 chat
    假如 用户位于 P5 组合问题
    当 用户确认有组合并继续
    那么 系统应进入 Loading 并继续主链路
    而且 页面不应直接进入 chat
    # PRD 来源: Story E2-3 / AC4

  @ui @function @smoke @sceneId(ONBV2-006)
  场景: ONBV2-006 - 路径 N 使用最少问题并跳过组合与启动资金
    假如 用户在 Step1 选择了新手入门路径
    当 用户进入 Step3
    那么 用户应只被问对标与超额目标
    而且 Step3 不应出现组合上传问题
    # PRD 来源: Story E3-N / AC1-AC8

  @ui @function @smoke @sceneId(ONBV2-007)
  场景: ONBV2-007 - 路径 A 有组合时自动推荐基准并可更换
    假如 用户在路径 A 上传了组合
    当 系统完成组合解析
    那么 用户应收到自动推荐的基准建议
    而且 用户仍可主动更换基准与目标
    # PRD 来源: Story E3-A / AC1-AC8

  @ui @function @smoke @sceneId(ONBV2-008)
  场景: ONBV2-008 - 路径 F 收集预算和板块多选
    假如 用户在 Step1 选择了机会追逐路径
    当 用户进入 Step3 动态追问
    那么 用户应被收集预算与板块偏好
    而且 板块偏好应支持多选
    # PRD 来源: Story E3-F / AC1-AC6

  @ui @function @smoke @sceneId(ONBV2-009)
  场景: ONBV2-009 - 路径 G 强制上传组合且不问额外参数
    假如 用户在 Step1 选择了组合体检路径
    当 用户进入组合采集步骤
    那么 用户应只能上传组合继续
    而且 不应出现还没有组合的分支入口
    # PRD 来源: Story E3-G / AC1-AC5

  @ui @function @smoke @sceneId(ONBV2-010)
  场景: ONBV2-010 - Loading 完成 goal/tracker 生成并支持超时降级
    假如 用户已进入 Loading
    当 系统执行 goal 与 tracker 生成
    那么 用户应看到生成中过渡状态
    而且 超时或失败时应进入降级结果承接
    # PRD 来源: Story E4-1 / AC1-AC6

  @ui @function @smoke @sceneId(ONBV2-011)
  场景: ONBV2-011 - 结果页展示 goal 与 tracker 并提供确认 CTA
    假如 用户完成 Loading
    当 用户查看结果页
    那么 用户应看到可执行的 goal 与 tracker
    而且 主 CTA 应显示文本 "确认，开始 ->"
    # PRD 来源: Story E4-2 / AC1-AC8

  @ui @function @edge-case @sceneId(ONBV2-012)
  场景: ONBV2-012 - 结果页点不太对可回退重问
    假如 用户位于结果页并认为目标不准确
    当 用户选择不太对并输入反馈
    那么 系统应按解析意图回退到 Step1 或 Step2 或 Step3
    而且 回退后应保留未变更字段
    # PRD 来源: V2 PRD 4.5.3 / 不太对分支

  @ui @function @smoke @sceneId(ONBV2-013)
  场景: ONBV2-013 - 点击确认后弹出可关闭的 Paywall
    假如 用户位于结果页
    当 用户点击主 CTA
    那么 Paywall 弹窗应可见
    而且 用户可选择升级或先体验免费
    # PRD 来源: Story E5-1 / AC1-AC6

  @ui @function @smoke @sceneId(ONBV2-014)
  场景: ONBV2-014 - 关闭 Paywall 后进入 chat 并收到首份报告卡片
    假如 用户已关闭 Paywall 或选择免费体验
    当 用户进入 chat
    那么 用户应收到首份 tracker 报告承接
    而且 报告卡片应支持展开查看详情
    # PRD 来源: Story E5-2 / AC1-AC6

  @ui @function @sceneId(ONBV2-015)
  场景: ONBV2-015 - Step5 点不太对且反馈目标方向时回退 Step1
    假如 用户位于结果页并认为目标方向不准确
    当 用户选择不太对并输入反馈
    而且 反馈语义被解析为目标方向调整
    那么 系统应回退到 Step1
    而且 已确认且未变更字段应被保留
    # PRD 来源: V2 PRD 4.5.3 / 不太对分支

  @ui @function @sceneId(ONBV2-016)
  场景: ONBV2-016 - Step5 点不太对且反馈风险偏好时回退 Step2
    假如 用户位于结果页并认为风险设定不准确
    当 用户选择不太对并输入反馈
    而且 反馈语义被解析为风险偏好调整
    那么 系统应回退到 Step2 风险问题
    而且 风险问题应可见
    # PRD 来源: V2 PRD 4.5.3 / 不太对分支

  @ui @function @sceneId(ONBV2-017)
  场景: ONBV2-017 - Step5 点不太对且反馈策略细节时回退 Step3
    假如 用户位于结果页并认为策略细节不准确
    当 用户选择不太对并输入反馈
    而且 反馈语义被解析为动态追问字段调整
    那么 系统应回退到 Step3 动态追问
    而且 动态追问容器应可见
    # PRD 来源: V2 PRD 4.5.3 / 不太对分支

  @ui @function @flow_rule @edge-case @sceneId(ONBV2-018)
  场景: ONBV2-018 - Memory 命中 risk_preference 时跳过 Step2
    假如 用户已完成 Step1
    而且 后端返回已命中的 risk_preference 记忆字段
    当 系统继续推进 onboarding
    那么 用户应跳过 Step2 并进入下一步
    而且 页面不应再次展示风险问题
    # PRD 来源: V2 PRD Memory 复用策略

  @ui @function @flow_rule @edge-case @sceneId(ONBV2-019)
  场景: ONBV2-019 - 不升级且 credit 不足时报告仅展示前几行并遮挡
    假如 用户在 paywall 选择免费体验
    而且 用户账户 credit 不足
    当 用户进入 chat 首份报告卡
    那么 报告正文应仅展示前几行
    而且 其余内容应以遮挡层或渐变形式隐藏
    # PRD 来源: Story E5-2 / AC 承接策略

  @ui @function @flow_rule @sceneId(ONBV2-020)
  场景: ONBV2-020 - 点击查看更多计划后跳转 Tracker Tab
    假如 用户位于 chat 首份报告卡
    当 用户点击 "查看更多计划"
    那么 页面应跳转到 Tracker Tab
    而且 Tracker 列表内容应与 Step5 生成结果保持一致
    # PRD 来源: Story E5-2 / 结果承接延展
