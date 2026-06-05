# language: zh-CN
功能: V2.7.1 Tracker TAB（Desk）融合规格
  为了让前端可直接按规格开发并完成自检
  作为 Desk Tab 用户
  我希望在主屏、列表和详情页完成查看、跳转、已读、管理与返回

  # ========== 产物作用说明 ==========
  # contract_ref: tracker_tab_bdd_01_fused_2026_05_28.contract.json
  # feature_role: 面向前端与测试的人类可读执行规格，承载业务流程与可执行步骤
  # contract_role: 面向程序的结构化契约，承载 scene/testid/node/route/open_issues
  # parser_hint: 前端只读 feature 时，解析 @sceneId + 步骤中的 testid + #| 映射表即可驱动开发与自检
  # source_of_truth: testid 与 node 的单一事实源为 contract.testid_catalog
  # mapping_table_policy: #| 映射表为可读镜像，默认由 contract 同步生成，避免双维护漂移

  # ========== 元素映射表 ==========
  #| desk-main-eyebrow-title-view | 87715:35623 / 87676:36481 | 主屏 Eyebrow 标题
  #| desk-main-summary-stream-view | 87676:36482 | 主屏 Summary 流式文案
  #| desk-main-found-title-view | 87715:35629 / 87676:36487 | What Ed Found 区块标题
  #| desk-main-found-item-open-click | 87676:36489 | What Ed Found 任务卡入口
  #| desk-main-quiet-copy-view | 87676:36528 | Quiet row 文案
  #| desk-main-quiet-view-all-click | 87715:35671 / 87676:36529 | Quiet row View all 按钮
  #| desk-main-all-notes-click | 87676:36471 / 87922:37565 | 主屏右上 All Notes
  #| desk-main-tell-ed-cta-click | 87715:35674 / 87676:36532 | 主屏底部 Tell Ed CTA
  #| desk-empty-no-trackers-view | 87995:38255 | No Trackers 空态容器
  #| desk-empty-no-trackers-eyebrow-view | 87995:38276 | No Trackers Eyebrow
  #| desk-empty-no-trackers-subtitle-view | 87995:38277 | No Trackers 副文案
  #| desk-empty-rec-nvda-click | 87995:38408 / 87995:38409 | 推荐入口 Help me track NVDA
  #| desk-empty-rec-ai-sector-click | 87995:38412 / 87995:38413 | 推荐入口 Help me track AI sector
  #| desk-empty-tell-ed-click | 87995:38416 / 87995:38417 | 推荐入口 Tell Ed what to watch
  #| desk-signin-wall-view | - | 未登录 Sign-in wall 容器
  #| desk-signin-btn-click | - | 未登录 Sign-in 按钮
  #| desk-empty-no-signal-view | 87922:37554 | No Signal 空态容器
  #| desk-empty-no-signal-eyebrow-view | 87987:38249 | No Signal Eyebrow
  #| desk-empty-no-signal-subtitle-view | 87987:38250 | No Signal 副文案
  #| desk-empty-all-notes-click | 87922:37565 | No Signal 右上 All Notes
  #| desk-empty-see-moving-click | 87959:37817 | No Signal 入口 See what's moving
  #| desk-empty-explore-opportunities-click | 88006:38430 | No Signal 入口 Explore opportunities
  #| desk-empty-ask-ed-anything-click | 88006:38439 | No Signal 入口 Ask Ed anything
  #| desk-list-page-view | 87676:36618 | 列表页容器
  #| desk-list-title-view | 87676:36625 | 列表页标题
  #| desk-list-back-click | 87676:36623 | 列表页返回按钮
  #| desk-list-active-chip-view | 88035:37670 | 列表 Active 状态 chip
  #| desk-list-paused-chip-view | 87676:36687 | 列表 Paused 状态 chip
  #| desk-list-item-open-click | 87676:36633 | 列表任务卡入口
  #| desk-detail-title-view | 87676:36706 / 87765:40788 | 详情页任务标题
  #| desk-detail-status-line-view | 87676:36708 | 详情页状态行
  #| desk-detail-support-goal-view | 87676:36714 / 87676:36715 | 详情页 Support Goal 区域
  #| desk-detail-latest-title-view | 87676:36718 / 87765:40800 | 详情页 Latest signals 标题
  #| desk-detail-history-title-view | 87676:36854 / 88328:6452 | 详情页 History 标题
  #| desk-detail-signal-card-view | 87676:36720 | Latest signal 卡片
  #| desk-detail-signal-ask-ed-click | 88252:37141 / 88252:37152 | Signal 卡片 Ask Ed 按钮
  #| desk-detail-signal-dislike-click | 88006:38494 / 88006:38513 | Signal 卡片 Dislike 按钮
  #| desk-detail-history-item-click | 87676:36856 / 87676:36860 | History 条目入口
  #| desk-detail-history-drawer-view | - | History 详情 drawer
  #| desk-detail-manage-open-click | 88125:5398 / 87676:36697 | 详情页 Manage Note 按钮
  #| desk-manage-drawer-view | 88109:39015 / 87676:38021 | Manage drawer 容器
  #| desk-manage-task-desc-view | 88109:39030 | Manage drawer 任务描述
  #| desk-manage-drawer-close-click | 88109:39024 | Manage drawer 关闭按钮
  #| desk-manage-pause-click | 88109:39045 | Pause this desk 按钮
  #| desk-manage-restart-click | 88125:5347 | Restart this desk 按钮
  #| desk-manage-delete-click | 88109:39044 / 88125:5348 | Delete 按钮
  #| desk-delete-confirm-dialog-view | 87676:38564 | Delete 确认弹窗
  #| desk-delete-confirm-cancel-click | I87676:38564;125:7269 | Delete 弹窗 Cancel 按钮
  #| desk-delete-confirm-confirm-click | I87676:38564;125:7278 | Delete 弹窗 Confirm 按钮
  #| desk-detail-back-click | 87676:36695 / 87765:40773 | 详情页返回按钮
  #| desk-detail-latest-signals-view | - | Latest signals 区块容器

  背景:
    假如 用户已登录
    而且 用户进入 "/desk"

  @ui @function @smoke @sceneId(DESK-001)
  场景: DESK-001 - 进入 Desk 主屏看到 Eyebrow 与 Summary
    # 测试数据: active_task_count>=1
    当 页面加载完成
    那么 用户应进入包含总结信息的 Desk 主屏
    而且 Eyebrow 标题 testid "desk-main-eyebrow-title-view" 应显示文本 "What I've Watched for You"
    而且 Summary 文案 testid "desk-main-summary-stream-view" 应可见
    # PRD 来源: Story E1-1 / AC1

  @ui @function @smoke @sceneId(DESK-002)
  场景: DESK-002 - What Ed Found 任务卡与 Quiet row
    # 测试数据: active_task_count>=2, unread_signal_task>=1, quiet_active_task>=1
    假如 用户有 Active 任务且存在有新信号任务
    当 用户查看主屏内容
    那么 应显示 "What Ed Found" 区块 testid "desk-main-found-title-view"
    而且 任务卡 testid "desk-main-found-item-open-click" 应展示任务名称、信号摘要标题与 "N signals · 相对时间"
    而且 仅展示 Active 任务（Paused/Deleted 不在主屏）
    当 用户点击任一 What Ed Found 任务卡 testid "desk-main-found-item-open-click"
    那么 应跳转到 "/desk/:id"
    而且 存在无新信号 Active 任务时应显示 Quiet row 文案 testid "desk-main-quiet-copy-view"
    当 用户点击 Quiet row 的 "View all" testid "desk-main-quiet-view-all-click"
    那么 应跳转到 "/desk/list"
    # PRD 来源: Story E1-2 / AC1-AC3

  @ui @function @smoke @sceneId(DESK-003)
  场景: DESK-003 - 主屏右上 All Notes 进入列表
    # 测试数据: active_task_count>=1
    当 用户点击 All Notes 入口 testid "desk-main-all-notes-click"
    那么 用户应进入任务列表页
    而且 当前路由应为 "/desk/list"
    # PRD 来源: Story E1-3 / AC-TBD
    # 业务说明: Figma 文案为 All Notes；PRD 目标文案为 My Trackers

  @ui @function @smoke @sceneId(DESK-004)
  场景: DESK-004 - 主屏底部 Tell Ed to watch something
    # 测试数据: active_task_count>=1, not_empty_state=true
    假如 用户有任务且主屏非 No Trackers/No Signal 空态
    当 用户查看底部 CTA testid "desk-main-tell-ed-cta-click"
    那么 用户应看到创建新追踪任务的主行动入口
    而且 底部 CTA testid "desk-main-tell-ed-cta-click" 应显示文本 "Tell Ed to watch something"
    当 用户点击底部 CTA testid "desk-main-tell-ed-cta-click"
    那么 应拉起 chat 并进入主动 Offer 流程
    # PRD 来源: Story E1-4 / AC2

  @ui @function @edge-case @sceneId(DESK-005)
  场景: DESK-005 - No Trackers 空态(无任务)
    # 测试数据: active_task_count=0, paused_task_count=0, deleted_task_count=0
    假如 用户已登录且没有任何任务
    当 用户进入空态容器 testid "desk-empty-no-trackers-view"
    那么 用户应进入无任务引导态
    而且 No Trackers Eyebrow testid "desk-empty-no-trackers-eyebrow-view" 应显示文本 "Give me something to watch"
    而且 推荐入口 Tell Ed testid "desk-empty-tell-ed-click" 应可见
    而且 Quiet row 文案 testid "desk-main-quiet-copy-view" 不应出现
    当 用户点击推荐入口 Tell Ed testid "desk-empty-tell-ed-click"
    那么 应拉起 chat
    # PRD 来源: Story E1-4 / AC3-AC4

  @ui @function @edge-case @sceneId(DESK-006)
  场景: DESK-006 - 未登录 Sign-in wall
    # 测试数据: auth_state=logged_out
    假如 用户未登录
    当 用户进入 Sign-in wall 容器 testid "desk-signin-wall-view"
    那么 用户应先被拦截到登录引导页
    而且 Sign-in wall 容器 testid "desk-signin-wall-view" 应可见
    而且 Sign-in wall 容器 testid "desk-signin-wall-view" 应显示文本 "Sign in to see what Ed's tracking for you"
    而且 Sign-in 按钮 testid "desk-signin-btn-click" 应可见
    当 用户点击 Sign-in 按钮 testid "desk-signin-btn-click"
    那么 应进入登录流程并回到 "/desk"
    # PRD 来源: Story E1-4 / AC1
    # 业务说明: Figma 的 Sign-in wall node 待补

  @ui @function @edge-case @sceneId(DESK-007)
  场景: DESK-007 - No Signal 空态 Eyebrow 与副文案
    # 测试数据: active_task_count>=1, unread_signal_count=0
    假如 用户有任务但当前全部无新信号
    当 用户进入 No Signal 容器 testid "desk-empty-no-signal-view"
    那么 用户应进入无新信号空态
    而且 No Signal Eyebrow testid "desk-empty-no-signal-eyebrow-view" 应显示文本 "Nothing worth pulling you away"
    而且 No Signal 副文案 testid "desk-empty-no-signal-subtitle-view" 应显示文本 "I looked through your watches. Nothing deserved your attention this time, so I kept the noise outside."
    而且 All Notes 入口 testid "desk-empty-all-notes-click" 应可见
    而且 Quiet row 文案 testid "desk-main-quiet-copy-view" 不应出现
    # PRD 来源: Story E1-3 / AC-TBD

  @ui @function @edge-case @sceneId(DESK-008)
  场景: DESK-008 - No Signal 入口 See what's moving 跳转 Invest
    # 测试数据: no_signal_state=true
    假如 用户位于 No Signal 空态
    当 用户点击入口卡片 testid "desk-empty-see-moving-click"
    那么 用户应跳转到 Invest Tab
    # PRD 来源: Story E1-3 / AC-TBD

  @ui @function @edge-case @sceneId(DESK-009)
  场景: DESK-009 - No Signal 入口 Explore opportunities 跳转 Brief
    # 测试数据: no_signal_state=true
    假如 用户位于 No Signal 空态
    当 用户点击入口卡片 testid "desk-empty-explore-opportunities-click"
    那么 用户应跳转到 Brief Tab
    而且 页面应显示文本 "Browse new ideas and signals worth a closer look."
    # PRD 来源: Story E1-3 / AC-TBD

  @ui @function @edge-case @sceneId(DESK-010)
  场景: DESK-010 - No Signal 入口 Ask Ed anything 拉起 chat
    # 测试数据: no_signal_state=true
    假如 用户位于 No Signal 空态
    当 用户点击入口卡片 testid "desk-empty-ask-ed-anything-click"
    那么 用户应拉起 chat
    而且 页面应显示文本 "Talk market, give instructions, or tell Ed what to track."
    # PRD 来源: Story E1-3 / AC-TBD

  @ui @function @smoke @sceneId(DESK-011)
  场景: DESK-011 - All Notes 列表页展示与排序
    # 测试数据: active_task_count>=1, paused_task_count>=1
    当 用户进入列表页容器 testid "desk-list-page-view"
    那么 用户应进入可管理的任务列表页
    而且 列表标题 testid "desk-list-title-view" 应显示文本 "All Notes"
    而且 列表返回按钮 testid "desk-list-back-click" 应可见
    而且 列表中 Active 任务应排在 Paused 任务之前
    而且 Paused 状态 chip testid "desk-list-paused-chip-view" 应可见
    而且 Active 状态 chip testid "desk-list-active-chip-view" 应可见
    # PRD 来源: Story E2-1 / AC1-AC3
    # 业务说明: 本期不包含 Search 与 Sort 交互

  @ui @function @smoke @sceneId(DESK-012)
  场景: DESK-012 - 列表任务卡进入详情页
    # 测试数据: list_page_has_items=true
    假如 用户位于 "/desk/list"
    当 用户点击列表任务卡 testid "desk-list-item-open-click"
    那么 用户应从列表进入对应任务详情页
    而且 当前路由应为 "/desk/:id"
    而且 详情标题 testid "desk-detail-title-view" 应可见
    而且 详情状态行 testid "desk-detail-status-line-view" 应显示文本 "Active · Total N signals · 相对时间"
    # PRD 来源: Story E3-1 / AC1

  @ui @function @smoke @sceneId(DESK-013)
  场景: DESK-013 - 详情页 Support Goal 与 Latest signals / History
    # 测试数据: detail_has_support_goal=true
    假如 用户位于 "/desk/:id"
    那么 用户应在详情页同时看到目标关联与信号分区
    而且 Support Goal 区域 testid "desk-detail-support-goal-view" 应可见
    而且 Latest signals 标题 testid "desk-detail-latest-title-view" 应可见
    而且 History 标题 testid "desk-detail-history-title-view" 应可见
    而且 "What Ed Tracks" 入口不应出现
    # PRD 来源: Story E3-1 / AC1-AC3

  @ui @function @smoke @sceneId(DESK-014)
  场景: DESK-014 - Latest signals 卡片 Ask Ed 与 Dislike
    # 测试数据: unread_signal_count>=1
    假如 用户位于 Latest signals 区块 testid "desk-detail-latest-signals-view"
    当 用户查看 signal 卡片 testid "desk-detail-signal-card-view"
    那么 用户应可直接消费并反馈最新信号
    而且 signal 卡片 testid "desk-detail-signal-card-view" 应可见
    而且 signal 卡片 testid "desk-detail-signal-card-view" 应展示标题、正文、资产与表格信息
    当 用户点击 Ask Ed 按钮 testid "desk-detail-signal-ask-ed-click"
    那么 应拉起 chat 并带任务上下文
    当 用户点击 Dislike 按钮 testid "desk-detail-signal-dislike-click"
    那么 应触发负反馈流程并停留详情页
    而且 Signal 卡片 testid "desk-detail-signal-card-view" 暴光达到 2 秒后应更新为已读状态
    # PRD 来源: Story E3-2 / AC1-AC4

  @ui @function @smoke @sceneId(DESK-015)
  场景: DESK-015 - History 折叠项打开 Signal 详情 drawer
    # 测试数据: history_signal_count>=1
    假如 用户位于 "/desk/:id"
    当 用户点击 History 条目 testid "desk-detail-history-item-click"
    那么 用户应可查看历史信号的完整内容
    而且 History drawer testid "desk-detail-history-drawer-view" 应可见
    # PRD 来源: Story E3-3 / AC1-AC2
    # 业务说明: drawer node 仍为待补状态

  @ui @function @smoke @sceneId(DESK-016)
  场景: DESK-016 - 打开 Manage Note drawer
    # 测试数据: detail_state in [active, paused]
    假如 用户位于任务详情页
    当 用户点击 Manage 按钮 testid "desk-detail-manage-open-click"
    那么 用户应进入任务管理抽屉
    而且 Manage drawer 容器 testid "desk-manage-drawer-view" 应可见
    而且 任务描述区域 testid "desk-manage-task-desc-view" 应可见
    而且 Manage drawer 应显示任务标题与任务描述
    当 用户点击关闭按钮 testid "desk-manage-drawer-close-click"
    那么 Manage drawer 容器 testid "desk-manage-drawer-view" 不应出现
    而且 当前路由应保持 "/desk/:id"
    # PRD 来源: Story E4-1 / AC-TBD
    # 业务说明: Figma 文案为 Manage Note，PRD 文案为 Manage Trackers

  @ui @function @smoke @sceneId(DESK-017)
  场景: DESK-017 - Active 任务执行 Pause this desk
    # 测试数据: detail_state=active
    假如 用户已打开 Manage drawer 容器 testid "desk-manage-drawer-view"
    当 用户点击 Pause 按钮 testid "desk-manage-pause-click"
    那么 任务应由 Active 切换为 Paused
    而且 详情状态行 testid "desk-detail-status-line-view" 应显示文本 "Paused"
    而且 What Ed Found 入口 testid "desk-main-found-item-open-click" 不应出现该任务
    # PRD 来源: Story E4-1 / AC1-AC2

  @ui @function @smoke @sceneId(DESK-018)
  场景: DESK-018 - Paused 任务执行 Restart this desk
    # 测试数据: detail_state=paused
    假如 用户已打开 Manage drawer 容器 testid "desk-manage-drawer-view"
    当 用户点击 Restart 按钮 testid "desk-manage-restart-click"
    那么 任务应由 Paused 恢复为 Active
    而且 详情状态行 testid "desk-detail-status-line-view" 应显示文本 "Active"
    而且 从 Restart 时刻起恢复扫描且不补扫 Pause 期间
    # PRD 来源: Story E4-2 / AC1-AC2

  @ui @function @edge-case @sceneId(DESK-019)
  场景: DESK-019 - Delete 确认弹窗与 Confirm
    # 测试数据: detail_state in [active, paused]
    假如 用户已打开 Manage drawer 容器 testid "desk-manage-drawer-view"
    当 用户点击 Delete 按钮 testid "desk-manage-delete-click"
    那么 用户应先看到删除二次确认
    而且 Delete 确认弹窗 testid "desk-delete-confirm-dialog-view" 应可见
    而且 Delete 确认弹窗 testid "desk-delete-confirm-dialog-view" 应显示文本 "Delete this note?"
    而且 Cancel 按钮 testid "desk-delete-confirm-cancel-click" 应可见
    而且 Confirm 按钮 testid "desk-delete-confirm-confirm-click" 应可见
    当 用户点击 Confirm 按钮 testid "desk-delete-confirm-confirm-click"
    那么 任务应进入 Deleted 且不可继续管理
    而且 详情状态行 testid "desk-detail-status-line-view" 应显示文本 "Deleted"
    而且 Manage 按钮 testid "desk-detail-manage-open-click" 不应出现
    # PRD 来源: Story E4-3 / AC1-AC4
    # 业务说明: PRD 与 Figma 对弹窗文案存在差异，以实现稿为准

  @ui @function @edge-case @sceneId(DESK-020)
  场景: DESK-020 - Delete 确认弹窗点击 Cancel
    # 测试数据: delete_dialog_open=true
    假如 Delete 确认弹窗 testid "desk-delete-confirm-dialog-view" 已打开
    当 用户点击 Cancel 按钮 testid "desk-delete-confirm-cancel-click"
    那么 删除操作应被取消并保持原状态
    而且 Delete 确认弹窗 testid "desk-delete-confirm-dialog-view" 不应出现
    而且 详情状态行 testid "desk-detail-status-line-view" 不应显示文本 "Deleted"
    # PRD 来源: Story E4-3 / AC1-AC2

  @ui @function @edge-case @sceneId(DESK-021)
  场景: DESK-021 - Deleted 任务 archived 只读详情
    # 测试数据: detail_state=deleted
    假如 任务已为 Deleted
    当 用户进入详情页
    那么 任务应以归档只读状态呈现
    而且 详情状态行 testid "desk-detail-status-line-view" 应显示文本 "Deleted"
    而且 Latest signals 区块 testid "desk-detail-latest-signals-view" 不应出现
    而且 History 标题 testid "desk-detail-history-title-view" 应可见
    而且 History 条目 testid "desk-detail-history-item-click" 仍可点击查看详情
    而且 Manage 按钮 testid "desk-detail-manage-open-click" 不应出现
    # PRD 来源: Story E4-3 / AC5-AC7

  @ui @function @edge-case @sceneId(DESK-022)
  场景大纲: DESK-022 - 详情页返回行为
    假如 用户从 "<entrySource>" 进入详情页并可见返回按钮 testid "desk-detail-back-click"
    当 用户点击返回按钮 testid "desk-detail-back-click"
    那么 用户应返回正确来源页面
    而且 当前路由应为 "<expectedPath>"
    例子:
      | entrySource | expectedPath | testid |
      | main | /desk | desk-detail-back-click |
      | list | /desk/list | desk-detail-back-click |
      | push-no-stack | /desk | desk-detail-back-click |
    # PRD 来源: Story E3-5 / AC1-AC3

  @ui @function @edge-case @sceneId(DESK-023)
  场景: DESK-023 - 详情页任务不存在时 fallback
    # 测试数据: task_id_exists=false
    假如 用户进入不存在任务详情页 "/desk/:id"
    当 页面加载完成
    那么 用户应被安全回退到主屏
    而且 当前路由应为 "/desk"
    而且 页面应提示文本 "找不到这个任务"
    # PRD 来源: Story E3-5 / AC4
