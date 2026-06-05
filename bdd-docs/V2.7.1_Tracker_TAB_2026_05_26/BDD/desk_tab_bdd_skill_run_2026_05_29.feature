# language: zh-CN
# 生成说明: 按 qa_bdd_generation SKILL 三步流程 (Step1 质量报告 + Step2 元素清单 -> Step3 BDD)
# 输入: 01.Desk_TAB_需求质量检测报告.md + 02.Desk_TAB_UI元素清单.md
# 未修改: tracker_tab_bdd_01.feature (基线保留)
# Figma 区段: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja?node-id=87763-40559
# node_id 补全: desk_tab_figma_nodeid_supplement_2026_05_29.md
# Figma 刷新: desk_tab_figma_refresh_2026_05_29.md (MCP+API 2026-05-29)
#
# --- 本期不做 (V2.7.1 / 這一期不做) ---
# 依据: Figma 图层备注 data-annotations + 列表帧 87676:36618 设计确认 (2026-05-29)
#
# | 能力 | Figma node | 关联场景 | 本期实现要求 |
# |------|------------|----------|----------------|
# | Search Tracker 搜索栏 | 87676:36630 (父层 87676:36629) | DESK-075 | 生产环境隐藏, 不可交互 |
# | Sort 按钮 | 87676:36631 (父层 87676:36629) | DESK-075 | 同上; 备注「這一期不做」|
# | Sort by drawer 整页 | 87676:38043 (Backdrop 87676:38044) | DESK-076 | 不实现、不弹出 |
#
# 本期必测(负向): DESK-011 — 进入 /desk/list 不应出现 Search Tracker 与 Sort 控件
# 下版预留(勿作 V2.7.1 smoke): DESK-075, DESK-076 (标签 @next-release)
#
# 设计稿有节点但区段无 Frame / 仅后端 — 非上表「本期不做」, 见各场景 note=TBD:
# Sign-in wall, Push 教育/通知 UI, Summary/Catch-up 错误 Retry, Tab/App 角标,
# Deleted archived 详情页, History drawer Ask Ed, 跨端已读同步(无独立 UI)
#
功能: V2.7.1_Desk_TAB_技能试跑_2026_05_29
  为了让用户能在 Desk 中快速了解任务动态并完成任务管理
  作为 Desk Tab 用户
  我希望能在主屏查看 Summary 与任务状态, 并在详情页执行 Pause/Restart/Delete

  背景:
    假如 用户已登录
    而且 用户进入 "/desk"

@ui @function @smoke
场景: DESK-001 - 进入 Desk 主屏看到 Eyebrow 与 Summary
  当 页面 "/desk" 加载完成
  那么 顶部应显示 "What I've Watched for You"
  而且 Eyebrow 下应展示 Summary 多句话内容(LLM 流式)
  # 元素定位:
  # - eyebrow title: node_id=87715:35623(desktop "What Ed Watched for You")/87676:36481(mobile "What I've Watched for You"), data-testid=desk-main-eyebrow-title-view
  # - summary text: node_id=87715:35624(desktop)/87676:36482(mobile), data-testid=desk-main-summary-stream-view
  # PRD 来源: E1-1 AC1, AC2

@ui @function @smoke
场景: DESK-002 - What Ed Found 任务卡与 Quiet row
  假如 用户有 Active 任务且存在有新信号的任务
  当 用户查看主屏内容
  那么 应显示 "What Ed Found" 区块
  而且 任务卡应展示任务名称、信号摘要标题与 "N signals · 相对时间"
  而且 仅展示 Active 任务(Paused/Deleted 不在主屏)
  当 用户点击任一 What Ed Found 任务卡
  那么 应跳转到 "/desk/:id"
  而且 存在无新信号 Active 任务时应显示 Quiet row 文案 "Ed is keeping N other watches quietly running."
  当 用户点击 Quiet row 的 "View all"
  那么 应跳转到 "/desk/list"
  # 元素定位:
  # - found title: node_id=87715:35629(desktop)/87676:36487(mobile), data-testid=desk-main-found-title-view
  # - found item sample: node_id=87676:36489(mobile)/87715:35631(desktop), data-testid=desk-main-found-item-open-click
  # - quiet copy: node_id=87676:36528, data-testid=desk-main-quiet-copy-view
  # - quiet view all: node_id=87715:35671(desktop)/87676:36529(mobile), data-testid=desk-main-quiet-view-all-click
  # PRD 来源: E1-2 AC1-AC6, E1-3 AC1-AC3

@ui @function @smoke
场景: DESK-003 - 主屏右上 All Notes 进入列表
  假如 用户位于有内容的主屏 "/desk"
  当 用户点击右上 "All Notes"
  那么 应跳转到 "/desk/list"
  # 元素定位:
  # - header link: node_id=87676:36471(desktop)/87922:37565(no-signal), data-testid=desk-main-all-notes-click
  # 文案说明: Figma 当前为 "All Notes"; PRD E2 目标文案为 "My Trackers"
  # PRD 来源: E2-1 AC1

@ui @function @smoke
场景: DESK-004 - 主屏底部 Tell Ed to watch something
  假如 用户有任务且主屏非 No Trackers/No Signal 空态
  当 用户查看主屏底部
  那么 应显示 "Tell Ed to watch something"
  当 用户点击该 CTA
  那么 应拉起 chat 并进入主动 Offer 流程
  # 元素定位:
  # - cta: node_id=87715:35674(desktop)/87676:36532(mobile), data-testid=desk-main-tell-ed-cta-click
  # PRD 来源: E1-4 AC5(有任务主屏 CTA 规则)

@ui @function @edge-case
场景: DESK-005 - No Trackers 空态(无任务)
  假如 用户已登录且没有任何任务
  当 用户进入 "/desk"
  那么 应显示 Eyebrow "Give me something to watch"
  而且 应显示副文案 "Give me one thing to keep an eye on. I'll do the watching, filter the noise, and come back when something actually changes."
  而且 应展示推荐入口 "Help me track NVDA"、"Help me track AI sector" 与 "Tell Ed what to watch"
  而且 不应显示 Quiet row 与底部 "Tell Ed to watch something" CTA
  当 用户点击 "Tell Ed what to watch"
  那么 应拉起 chat
  # 元素定位:
  # - root: node_id=87995:38255, data-testid=desk-empty-no-trackers-view
  # - eyebrow: node_id=87995:38276, data-testid=desk-empty-no-trackers-eyebrow-view
  # - subtitle: node_id=87995:38277, data-testid=desk-empty-no-trackers-subtitle-view
  # - rec nvda: node_id=87995:38408/87995:38409, data-testid=desk-empty-rec-nvda-click
  # - rec ai sector: node_id=87995:38412/87995:38413, data-testid=desk-empty-rec-ai-sector-click
  # - tell ed: node_id=87995:38416/87995:38417, data-testid=desk-empty-tell-ed-click
  # PRD 来源: E1-4 AC2-AC5

@ui @function @edge-case
场景: DESK-006 - 未登录 Sign-in wall
  假如 用户未登录
  当 用户通过 Tab/Push/Deeplink 进入 "/desk"
  那么 应显示 Sign-in wall 含 "Sign in to see what Ed's tracking for you" 与 Sign-in 按钮
  当 用户完成登录
  那么 应回到 "/desk"
  # 元素定位:
  # - sign-in wall: node_id=TBD, data-testid=desk-empty-sign-in-wall-view, note=Figma 刷新 2026-05-29 区段 87763:40559 仍无 Sign-in Frame
  # PRD 来源: E1-4 AC1

@ui @function @edge-case
场景: DESK-007 - No Signal 空态 Eyebrow 与副文案
  假如 用户有任务但当前全部无新信号
  当 用户进入 "/desk"
  那么 应显示 Eyebrow "Nothing worth pulling you away"
  而且 应显示副文案 "I looked through your watches. Nothing deserved your attention this time, so I kept the noise outside."
  而且 仍应显示右上 "All Notes" 入口
  而且 不应显示 Quiet row 与底部 "Tell Ed to watch something" CTA
  # 元素定位:
  # - root: node_id=87922:37554, data-testid=desk-empty-no-signal-view
  # - eyebrow: node_id=87987:38249, data-testid=desk-empty-no-signal-eyebrow-view
  # - subtitle: node_id=87987:38250, data-testid=desk-empty-no-signal-subtitle-view
  # - all notes: node_id=87922:37565, data-testid=desk-empty-all-notes-click
  # PRD 来源: E1-5 AC1, AC2, AC4

@ui @function @edge-case
场景: DESK-008 - No Signal 入口 See what's moving 跳转 Invest
  假如 用户处于 No Signal 空态
  当 用户点击 "See what's moving"
  那么 副文案应显示 "Catch up on the latest moves in Invest."
  而且 应跳转到 Invest Tab
  # 元素定位:
  # - card: node_id=87959:37817, title=87959:37821, subtitle=87959:37823, data-testid=desk-empty-see-moving-click
  # 文案说明: Figma 2026-05-29 刷新副文案; PRD 可能仍为旧版引导语
  # PRD 来源: E1-5 AC3

@ui @function @edge-case
场景: DESK-009 - No Signal 入口 Explore opportunities 跳转 Brief
  假如 用户处于 No Signal 空态
  当 用户点击 "Explore opportunities"
  那么 副文案应显示 "Browse new ideas and signals worth a closer look."
  而且 应跳转到 Brief Tab
  # 元素定位:
  # - card: node_id=88006:38430, title=88006:38434, subtitle=88006:38435, data-testid=desk-empty-explore-opportunities-click
  # PRD 来源: E1-5 AC3

@ui @function @edge-case
场景: DESK-010 - No Signal 入口 Ask Ed anything 拉起 chat
  假如 用户处于 No Signal 空态
  当 用户点击 "Ask Ed anything"
  那么 副文案应显示 "Talk market, give instructions, or tell Ed what to track."
  而且 应拉起 chat
  # 元素定位:
  # - card: node_id=88006:38439, title=88006:38443, subtitle=88006:38444, data-testid=desk-empty-ask-ed-anything-click
  # PRD 来源: E1-5 AC3

@ui @function @smoke
场景: DESK-011 - All Notes 列表页展示与排序
  当 用户进入 "/desk/list"
  那么 顶部应显示 "All Notes" 与返回按钮
  而且 列表排序应为 Active 在前、Paused 在后
  而且 Active chip 应为绿色 "Active"
  而且 Paused 行应显示红色 "Paused · Total N signals · 时间"
  而且 每行应含任务名称与最新 Signal 标题摘录副文案(样例 "[latest notification title]Bitcoin's technical setup")
  而且 不应展示 Search Tracker 搜索栏与 Sort 按钮(本期不做, Figma 87676:36629 备注「這一期不做」)
  # 元素定位:
  # - page root: node_id=87676:36618, data-testid=desk-list-page-view
  # - title: node_id=87676:36625, data-testid=desk-list-title-view
  # - back: node_id=87676:36623, data-testid=desk-list-back-click
  # - search sort bar(本期不做, 勿实现): node_id=87676:36629, search=87676:36630, sort=87676:36631
  # - 下版见 DESK-075/076 @next-release
  # - active chip sample: node_id=88035:37670, data-testid=desk-list-active-chip-view
  # - paused row sample: node_id=87676:36687, data-testid=desk-list-paused-chip-view
  # - list item subtitle sample: node_id=88198:37128, title row=87957:37961
  # 文案说明: 列表标题 Figma 为 "All Notes"; PRD E2 目标为 "My Trackers"
  # PRD 来源: E2-1 AC2-AC7, E2-2 AC1-AC4

@ui @function @smoke
场景: DESK-012 - 列表任务卡进入详情页
  假如 用户位于 "/desk/list"
  当 用户点击任一任务卡
  那么 应跳转到 "/desk/:id"
  而且 顶部应显示任务名称与 "Active · Total N signals · 相对时间" 或 Paused 等价文案
  # 元素定位:
  # - list item: node_id=87676:36633, subtitle=88198:37128, data-testid=desk-list-item-open-click
  # - detail title: node_id=87676:36706(mobile)/87765:40788(desktop), data-testid=desk-detail-title-view
  # - status line: node_id=87676:36708, data-testid=desk-detail-status-line-view
  # PRD 来源: E2-1 AC8, E3-1 AC1

@ui @function @smoke
场景: DESK-013 - 详情页 Support Goal 与 Latest signals / History
  假如 用户位于 "/desk/:id"
  那么 若有关联 Goal 应显示 "Support Goal:" 与 Goal 名称
  而且 应显示 "Latest signals" 区默认展开
  而且 应显示 "History · N" 区
  而且 不应显示 "What Ed Tracks ›" 入口(描述已并入 Manage drawer)
  # 元素定位:
  # - support goal label: node_id=87676:36714, goal text=87676:36715, data-testid=desk-detail-support-goal-view
  # - latest title: node_id=87676:36718(mobile)/87765:40800(desktop), data-testid=desk-detail-latest-title-view
  # - history title: node_id=87676:36854(mobile)/88328:6452(desktop), data-testid=desk-detail-history-title-view
  # PRD 来源: E3-1 AC1-AC5

@ui @function @smoke
场景: DESK-014 - Latest signals 卡片 Ask Ed 与 Dislike
  假如 用户位于 "/desk/:id" 且 Latest signals 有未读 Signal
  那么 Signal 卡片应展示标题、正文、资产与 Table 等完整字段
  当 用户点击 "Ask Ed"
  那么 应拉起 chat 并带任务上下文提问
  当 用户点击 Dislike 图标
  那么 应触发负反馈流程且停留详情页
  当 Signal 卡片进入屏幕可见区域
  那么 应标记已读并触发跨端同步
  # 元素定位:
  # - ask ed: node_id=88252:37141(mobile)/88252:37152(desktop), data-testid=desk-detail-signal-ask-ed-click
  # - dislike: node_id=88006:38494(mobile)/88006:38513(desktop), data-testid=desk-detail-signal-dislike-click
  # - signal card sample: node_id=87676:36720, data-testid=desk-detail-signal-card-view
  # PRD 来源: E3-2 AC1-AC4, E7-1 AC1

@ui @function @smoke
场景: DESK-015 - History 折叠项打开 Signal 详情 drawer
  假如 用户位于 "/desk/:id"
  当 用户点击 History 区某条如 "Bitcoin's technical setup strengthens"
  那么 应打开该条 Signal 详情 drawer 展示完整内容
  # 元素定位:
  # - history item: node_id=87676:36856/87676:36860(mobile), data-testid=desk-detail-history-item-click
  # - drawer root: node_id=87676:37793(mobile)/88328:6237(desktop), data-testid=desk-detail-history-drawer-view
  # - drawer close: node_id=88149:5880(mobile)/88328:6254(desktop), data-testid=desk-detail-history-drawer-close-click
  # - drawer title sample: node_id=87676:37805(mobile)/88328:6272(desktop)
  # - drawer body sample: node_id=88328:6273(desktop)
  # - drawer ask ed: node_id=TBD, data-testid=desk-detail-history-drawer-ask-ed-click, note=Figma 88328:6237 仍无 Ask Ed 按钮层, 实现按 E3-3 补 testid
  # PRD 来源: E3-3 AC1-AC2

@ui @function @smoke
场景: DESK-016 - 打开 Manage Note drawer
  假如 用户位于 Active 或 Paused 任务详情页
  当 用户点击右上 "Manage Note"
  那么 应打开 Manage drawer
  而且 抽屉顶部应显示任务名(如 "Rank Movement")与任务描述
  当 用户点击关闭 X 或 backdrop
  那么 应关闭 drawer 并停留 "/desk/:id"
  # 元素定位:
  # - manage trigger: node_id=88125:5398/87676:36697, data-testid=desk-detail-manage-open-click
  # - drawer root active: node_id=88109:39015(mobile), paused: node_id=87676:38021, desktop sheet: node_id=88328:5666, data-testid=desk-manage-drawer-view
  # - task desc: node_id=88109:39030, data-testid=desk-manage-task-desc-view
  # - close: node_id=88109:39024, data-testid=desk-manage-drawer-close-click
  # 文案说明: Figma 为 "Manage Note"; PRD E4 写 "Manage Trackers"
  # PRD 来源: E4-1 AC1-AC2, AC6

@ui @function @smoke
场景: DESK-017 - Active 任务执行 Pause this desk
  假如 当前任务为 Active 且已打开 Manage drawer
  当 用户点击 "Pause this desk"
  那么 任务状态应切换为 Paused
  而且 主屏 What Ed Found 中不应再显示该任务
  # 元素定位:
  # - pause: node_id=88109:39045, data-testid=desk-manage-pause-click
  # PRD 来源: E4-1 AC3, AC5

@ui @function @smoke
场景: DESK-018 - Paused 任务执行 Restart this desk
  假如 当前任务为 Paused 且已打开 Manage drawer
  当 用户点击 "Restart this desk"
  那么 任务状态应切换为 Active
  而且 从 Restart 时刻起恢复扫描(不补扫 Pause 期间)
  # 元素定位:
  # - restart: node_id=88125:5347, data-testid=desk-manage-restart-click
  # PRD 来源: E4-2 AC1-AC2

@ui @function @edge-case
场景: DESK-019 - Delete 确认弹窗(Figma 文案)与 Confirm
  假如 用户已打开 Manage drawer
  当 用户点击 Delete(trash icon)
  那么 应出现确认弹窗标题 "Delete this note?"
  而且 正文应包含 "If you delete it, Ed will stop watching" 相关说明
  而且 弹窗应包含 "Cancel" 与 "Confirm"
  当 用户点击 "Confirm"
  那么 任务应进入 Deleted(archived) 且不可恢复
  # 元素定位:
  # - delete trigger: node_id=88109:39044/88125:5348, data-testid=desk-manage-delete-click
  # - dialog: node_id=87676:38564, data-testid=desk-delete-confirm-dialog-view
  # - title: node_id=I87676:38564;41:6506, data-testid=desk-delete-confirm-title-view
  # - body: node_id=I87676:38564;41:6507
  # - cancel: node_id=I87676:38564;125:7269, data-testid=desk-delete-confirm-cancel-click
  # - confirm: node_id=I87676:38564;125:7278, data-testid=desk-delete-confirm-confirm-click
  # 文案说明: PRD E4-3 目标 "Confirm to delete this tracker?" — 以实现稿为准
  # PRD 来源: E4-3 AC1-AC4

@ui @function @edge-case
场景: DESK-020 - Delete 确认弹窗点击 Cancel
  假如 Delete 确认弹窗已打开
  当 用户点击 "Cancel"
  那么 弹窗应关闭且任务状态不变
  # 元素定位:
  # - cancel: node_id=I87676:38564;125:7269, data-testid=desk-delete-confirm-cancel-click
  # PRD 来源: E4-3 AC3

@ui @function @edge-case
场景: DESK-021 - Deleted 任务 archived 只读详情
  假如 任务已为 Deleted
  当 用户通过 URL/Push/chat 引用进入 "/desk/:id"
  那么 顶部 chip 应显示 "Deleted" 与删除时间
  而且 不应显示 Latest signals 区
  而且 History 仍只读可见且可点开 drawer
  而且 不应显示 "Manage Note" 按钮
  # 元素定位:
  # - archived page: node_id=TBD, data-testid=desk-detail-archived-view, note=设计稿无 Deleted/archived 占位画板
  # PRD 来源: E4-3 AC5-AC7

@ui @function @smoke
场景: DESK-044 - 从主屏 What Ed Found 进入详情后返回主屏
  假如 用户从主屏 What Ed Found 任务卡进入 "/desk/:id"
  当 用户点击左上返回
  那么 应返回 "/desk"
  # 元素定位:
  # - back: node_id=87676:36695(mobile)/87765:40773(desktop), data-testid=desk-detail-back-click
  # PRD 来源: E3-4 AC1

@ui @function @smoke
场景: DESK-045 - 从任务列表进入详情后返回列表
  假如 用户从 "/desk/list" 点击任务卡进入 "/desk/:id"
  当 用户点击左上返回
  那么 应返回 "/desk/list"
  # 元素定位:
  # - back: node_id=87676:36695(mobile)/87765:40773(desktop), data-testid=desk-detail-back-click
  # - list back: node_id=87676:36623, data-testid=desk-list-back-click
  # PRD 来源: E3-4 AC2

@ui @function @edge-case
场景: DESK-046 - 外部入口无路由栈时返回 fallback 主屏
  假如 用户从 Push/Deeplink/chat 引用无前置栈进入 "/desk/:id"
  当 用户点击左上返回
  那么 应 fallback 跳转到 "/desk"
  # 元素定位:
  # - back: node_id=87676:36695(mobile)/87765:40773(desktop), data-testid=desk-detail-back-click
  # PRD 来源: E3-4 AC3

@ui @function @edge-case
场景: DESK-047 - 任务 ID 不存在时返回主屏并提示
  假如 任务 ID 已删除或不存在
  当 用户进入 "/desk/:invalid_id"
  那么 应跳转 "/desk"
  而且 应 Toast 提示 "找不到这个任务"
  # 元素定位:
  # - back: node_id=87676:36695, data-testid=desk-detail-back-click
  # PRD 来源: E3-4 AC4

@ui @function @smoke
场景: DESK-023 - 累积未读触发全屏汇报(Catch-up)
  假如 用户上次打开 App 后累计未读 Signal 达到 3 条及以上
  而且 这些未读 Signal 涉及任务数达到 2 个及以上
  当 用户在 24 小时内首次启动 App
  那么 应弹出全屏汇报页面 "Onboarding/Welcome"
  当 用户看完全屏汇报
  那么 本轮累计未读计数应重置
  # 元素定位:
  # - catch-up root: node_id=88215:37163, data-testid=desk-catchup-root-view
  # PRD 来源: E5-1 AC1-AC4

@ui @function @smoke
场景: DESK-024 - 全屏汇报展示 3 层结构与动画
  假如 已触发全屏汇报
  当 用户查看 "Onboarding/Welcome"
  那么 顶部应显示 "ed: by edgen" logo 与 "Hi, {name}" 问候
  而且 中间应显示 "Ed handled N items in your absence."
  而且 应显示品牌副段文案(LLM 流式)
  而且 底部应显示全宽按钮 "Click to view"
  # 元素定位:
  # - catch-up hi: node_id=88215:37173, data-testid=desk-catchup-greeting-view
  # - catch-up layer2 title: node_id=88215:37174, data-testid=desk-catchup-title-view
  # - catch-up layer3: node_id=88215:37175, data-testid=desk-catchup-subtitle-view
  # - catch-up cta: node_id=88215:37167, data-testid=desk-catchup-click-to-view-click
  # Figma: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja?node-id=88215-37163
  # PRD 来源: E5-2 AC1-AC6, AC8

@ui @function @smoke
场景: DESK-025 - 点击全屏汇报进入 Desk 主屏
  假如 用户正在查看全屏汇报
  当 用户点击 "Click to view" 或点击屏幕主体
  那么 应进入 Desk 主屏 "/desk"
  当 用户下滑关闭全屏汇报
  那么 应停留在当前 App 默认入口
  # 元素定位:
  # - click to view: node_id=88215:37167, data-testid=desk-catchup-click-to-view-click
  # - screen tap area: node_id=88215:37163, data-testid=desk-catchup-screen-tap-click
  # PRD 来源: E5-4 AC1-AC3

@ui @function @smoke
场景: DESK-026 - 首次进入 Desk 且未授权时展示 Push 前置教育
  假如 用户首次进入 Desk 且 Push 未授权
  当 页面加载完成
  那么 应展示一次 Push 前置教育弹窗
  当 用户点击同意
  那么 应触发系统 Push 授权弹窗
  当 用户点击 "Don't show again"
  那么 后续不应再次展示该前置教育
  # 元素定位:
  # - push pre-permission dialog: node_id=TBD, data-testid=desk-push-pre-permission-dialog-view, note=Push 教育 UI 待补
  # PRD 来源: E6-1 AC1-AC5

@ui @function @smoke
场景: DESK-027 - P0 紧急信号单条 Push 与锚点定位
  假如 用户已授权 Push
  而且 发生 P0 紧急 Signal 事件
  当 系统发送 Push
  那么 应以单条 Push 发送, 不参与聚合
  当 用户点击该 Push
  那么 应跳转到 "/desk/:id" 并滚动定位到对应 Signal Card
  # 元素定位:
  # - signal anchor card: node_id=87676:36720(sample), data-testid=desk-detail-signal-anchor-view
  # PRD 来源: E6-2 AC1-AC2, AC6

@ui @function @smoke
场景: DESK-028 - P1 同任务多条信号聚合为 1 条 Push
  假如 同一任务在 24 小时内产生多条 P1 Signal
  当 系统发送 Push
  那么 应将该任务下多条 P1 信号聚合为 1 条 Push
  当 用户点击聚合 Push
  那么 应跳转 "/desk/:id" 且默认不做锚点滚动
  # 元素定位:
  # - detail page root: node_id=87676:36690, data-testid=desk-detail-page-view
  # PRD 来源: E6-3 AC1-AC3, AC5

@ui @function @edge-case
场景: DESK-029 - 划走 Push 触发弱负反馈与静默时段处理
  假如 用户收到 Push
  当 用户划走 Push 且未进入 App
  那么 后端应记录弱负反馈以降低同类触发权重
  当 当前时间位于用户时区 10pm-9am(22:00-09:00) 静默时段
  那么 不应发送普通 Push
  而且 P0 紧急 Signal 应写入站内铃铛, 醒来后可在 App 内查看
  # 元素定位:
  # - in-app bell entry: node_id=TBD, data-testid=desk-notification-bell-view, note=Push 样式无 Frame
  # PRD 来源: E6-4 AC2, AC5

@ui @function @smoke
场景: DESK-030 - 任一渠道读过后三渠道同步已读
  假如 用户同时使用 App 与 Web
  当 用户在 Desk 详情页看到 Signal Card 可见即触发已读
  或 在 Chat 引用卡读过该 Signal
  或 点击该 Signal 对应 Push
  那么 该 Signal 应在 Desk/Chat/Push 三渠道同步为已读
  而且 主屏与详情未读计数应同步刷新
  # 元素定位:
  # - desk read trigger card: node_id=87676:36720, data-testid=desk-detail-read-trigger-view
  # - cross channel: node_id=TBD, data-testid=desk-cross-channel-read-sync-view, note=跨页面行为
  # PRD 来源: E7-1 AC1-AC5

@ui @function @edge-case
场景: DESK-031 - 多端并发与离线补传采用服务端最后写入
  假如 用户在端 A 与端 B 同时对同一 Signal 执行标读
  当 双端状态同步到服务端
  那么 应以服务端最后写入状态为准
  假如 端 A 离线后本地标读并稍后补传
  当 端 A 恢复网络并提交事件
  那么 服务端应按事件时间排序合并, 最终状态与服务端准实时态一致
  # 元素定位:
  # - read status sync: node_id=TBD, data-testid=desk-read-status-sync-view, note=后端行为
  # PRD 来源: E7-2 AC1-AC3

# --- P0 补全: 信任/编排/全局排除/异常 (2026-05-29 缺口分析) ---

@ui @function @edge-case
场景: DESK-032 - 主屏任务卡曝光不标记 Signal 已读
  假如 用户已登录且主屏 What Ed Found 存在未读 Signal 的任务卡
  当 用户仅在 "/desk" 浏览任务卡摘要且未进入 "/desk/:id"
  那么 该任务下 Signal 仍应保持未读状态
  而且 主屏任务卡仍应出现在 What Ed Found 列表中
  而且 Tab 入口红点或任务未读派生态不应仅因主屏曝光而清除
  # 元素定位:
  # - found item sample: node_id=87676:36489(mobile)/87715:35631(desktop), data-testid=desk-main-found-item-open-click
  # PRD 来源: E7-1 AC2

@ui @function @smoke
场景: DESK-033 - Pause 期间不产新信号且不推 Push
  假如 用户已将某 Active 任务 Pause
  当 后端在 Pause 期间产生本应推送的新 Signal 事件
  那么 该任务不应产出新 Signal 进入 Latest signals
  而且 不应向用户发送该任务的 Push 通知
  而且 已有 History 信号应仍可只读查看
  而且 任务在 "/desk/list" 仍显示且带红色 "Paused" chip
  # 元素定位:
  # - pause: node_id=88109:39045, data-testid=desk-manage-pause-click
  # - paused row: node_id=87676:36687, data-testid=desk-list-paused-chip-view
  # PRD 来源: E4-1 AC5, E2-2 AC1

@ui @function @smoke
场景: DESK-034 - 全屏汇报与 Push 前置教育互斥编排
  假如 用户满足全屏汇报触发条件且 Push 未授权
  而且 用户本次开 App 默认落地 Invest Tab(非 Desk)
  当 用户启动 App
  那么 应先弹出全屏汇报 Catch-up
  而且 同一时刻不应弹出 Push 前置教育弹窗
  当 用户完成全屏汇报并首次主动进入 Desk Tab "/desk"
  那么 才应展示 Push 前置教育弹窗(若仍未授权)
  # 元素定位:
  # - catch-up root: node_id=88215:37163, data-testid=desk-catchup-root-view
  # - push pre-permission: node_id=TBD, data-testid=desk-push-pre-permission-dialog-view
  # PRD 来源: E5-1 AC5, E6-1 AC5

@ui @function @edge-case
场景: DESK-035 - Ed 主动推荐内容不进 Desk 且不推 Push
  假如 系统存在 Ed 主动推送内容(如猜你喜欢 / Ed's Picks)
  当 用户进入 "/desk" 主屏
  那么 What Ed Found 列表不应展示 Ed 主动推荐任务卡
  当 该内容产生 Signal 事件
  那么 不应向用户发送对应 Push 通知
  # 元素定位:
  # - found title: node_id=87676:36487, data-testid=desk-main-found-title-view
  # PRD 来源: E1-2 AC7, E6-2 AC5

@ui @function @edge-case
场景: DESK-036 - Summary 服务 5xx 异常与 Retry
  假如 用户进入 "/desk" 且 Summary 接口返回 5xx
  当 页面加载完成
  那么 应显示 "Ed's having a moment. Try again in a minute."
  而且 应显示 "Retry" 按钮
  当 用户连续 Retry 失败达到 3 次
  那么 应引导用户进入 chat 反馈
  # 元素定位:
  # - summary error: node_id=87676:36482, data-testid=desk-main-summary-error-view
  # - retry button: node_id=TBD, data-testid=desk-main-summary-retry-click
  # PRD 来源: E1-1 AC7

@ui @function @edge-case
场景: DESK-043 - 全屏汇报服务 5xx 异常与 Retry
  假如 用户满足全屏汇报触发条件但 Catch-up 接口 5xx 或 timeout
  当 系统尝试展示全屏汇报
  那么 应显示占位态含 "ed:" 头像与错误提示及 "Retry" 按钮
  当 用户连续 Retry 失败达到 3 次
  那么 应跳转 Desk Tab 主屏 "/desk"
  # 元素定位:
  # - catch-up error: node_id=TBD, data-testid=desk-catchup-error-view
  # - catch-up retry: node_id=TBD, data-testid=desk-catchup-retry-click
  # PRD 来源: E5-4 AC4

# --- P1 补全: 排序/负向/推荐/频控/配额 ---

@ui @function @smoke
场景: DESK-037 - What Ed Found 按 P0 优先再按最新 Signal 时间排序
  假如 用户有多个 Active 任务且均存在新信号
  而且 任务 A 最高紧急等级为 P0, 任务 B 最高紧急等级为 P1
  当 用户查看 What Ed Found 列表
  那么 任务 A 卡片应排在任务 B 之前
  而且 同紧急等级内应按该任务最新 Signal 时间倒序排列
  # 元素定位:
  # - found item first: node_id=87676:36489, data-testid=desk-main-found-item-open-click
  # PRD 来源: E1-2 AC4

@ui @function @edge-case
场景: DESK-038 - 全部 Active 任务均有新信号时不显示 Quiet row
  假如 用户所有 Active 任务均出现在 What Ed Found 列表中
  而且 不存在"Active 但无新信号"的任务
  当 用户查看 "/desk" 主屏
  那么 不应显示 Quiet row 文案 "Ed is keeping N other watches quietly running."
  # 元素定位:
  # - quiet copy: node_id=87676:36528, data-testid=desk-main-quiet-copy-view
  # PRD 来源: E1-3 AC4

@ui @function @smoke
场景: DESK-039 - No Trackers 点击推荐 Tracker 走主动 Offer
  假如 用户已登录且没有任何任务(No Trackers 空态)
  当 用户点击推荐行 "Help me track NVDA"
  那么 应按后端约定进入 V2.6.3 主动 Offer 流程
  # 元素定位:
  # - rec nvda: node_id=87995:38408/87995:38409, data-testid=desk-empty-rec-nvda-click
  # PRD 来源: E1-4 AC7

@ui @function @edge-case
场景: DESK-040 - 全屏汇报 24h 频控与未读不足不触发
  假如 用户在 24 小时内已触发并看过全屏汇报
  当 用户再次启动 App 且仍满足未读 Signal 数量条件
  那么 不应再次弹出全屏汇报
  假如 用户累计未读 Signal 实际少于 3 条或涉及任务少于 2 个
  当 用户启动 App
  那么 不应弹出全屏汇报且应直接进入 Desk Tab 或默认入口
  # 元素定位:
  # - catch-up root: node_id=88215:37163, data-testid=desk-catchup-root-view
  # PRD 来源: E5-1 AC2, E5-4 AC5

@ui @function @edge-case
场景: DESK-041 - P0 Push 不占配额且 P1 超 6/24h 仅进铃铛
  假如 用户在 24 小时内已收到 6 条 P1 Push
  当 新的 P1 Signal 产生
  那么 不应再向用户发送 Push
  而且 新信号应进入站内铃铛通知
  当 新的 P0 紧急 Signal 产生
  那么 仍应单条实时 Push 且不计入 6/24h 配额
  # 元素定位:
  # - in-app bell: node_id=TBD, data-testid=desk-notification-bell-view
  # PRD 来源: E6-2 AC6, E6-3 AC5

@ui @function @smoke
场景: DESK-042 - Restart 后任务可重新出现在主屏 What Ed Found
  假如 用户已将任务从 Paused Restart 为 Active
  而且 Restart 后该任务产生新 Signal
  当 用户进入 "/desk" 主屏
  那么 该任务应可重新出现在 What Ed Found 列表中
  # 元素定位:
  # - restart: node_id=88125:5347, data-testid=desk-manage-restart-click
  # - found item: node_id=87676:36489, data-testid=desk-main-found-item-open-click
  # PRD 来源: E4-2 AC3

# --- P2 补全: 画像/流式/口吻/History/列表/角标/返回拆分/其余 AC ---

@ui @function @edge-case
场景: DESK-048 - Simple 用户 Summary 省略具体金额保留方向
  假如 用户画像为 Simple 且已进入 "/desk"
  当 Summary LLM 流式输出完成
  那么 Summary 正文不应包含具体金额数字
  而且 应保留涨跌或机会方向性描述
  # 元素定位:
  # - summary text: node_id=87676:36482, data-testid=desk-main-summary-stream-view
  # PRD 来源: E1-1 AC5

@ui @function @edge-case
场景: DESK-049 - Pro 用户 Summary 可含具体数字
  假如 用户画像为 Pro 且已进入 "/desk"
  当 Summary LLM 流式输出完成
  那么 Summary 正文可包含具体金额或百分比数字
  # 元素定位:
  # - summary text: node_id=87676:36482, data-testid=desk-main-summary-stream-view
  # PRD 来源: E1-1 AC6

@ui @function @edge-case
场景: DESK-050 - Summary 流式过程中断按规范降级
  假如 用户进入 "/desk" 且 Summary 正在流式输出
  当 LLM 流式连接中断
  那么 应按实时流式内容展示规范保留已输出内容或展示降级态
  而且 不应出现空白 Summary 区无提示
  # 元素定位:
  # - summary text: node_id=87676:36482, data-testid=desk-main-summary-stream-view
  # PRD 来源: E1-1 AC8

@ui @function @smoke
场景: DESK-051 - 每次进入主屏拉取最新 Summary
  假如 用户曾在 10 分钟前查看过 "/desk" 的 Summary
  当 用户再次进入 "/desk"
  那么 应重新请求并展示最新 Summary 内容
  # 元素定位:
  # - summary text: node_id=87676:36482, data-testid=desk-main-summary-stream-view
  # PRD 来源: E1-1 AC4

@ui @function @edge-case
场景: DESK-052 - 主屏 Summary 与全屏汇报共用 summary_tone
  假如 后端已判定当前 summary_tone 为 positive
  当 用户查看 "/desk" Summary 与随后触发的全屏汇报 Layer 2
  那么 两处口吻倾向应一致(同一次 summary_tone 判定)
  # 元素定位:
  # - summary text: node_id=87676:36482, data-testid=desk-main-summary-stream-view
  # - catch-up layer2 title: node_id=88215:37174, data-testid=desk-catchup-title-view
  # PRD 来源: E1-1 AC3, E5-3 AC6

@ui @function @edge-case
场景大纲: DESK-053 - 全屏汇报 Layer2 按 summary_tone 引导口吻
  假如 已触发全屏汇报且 summary_tone 为 <tone>
  当 Layer 2 大标题 LLM 流式输出完成
  那么 文案口吻应符合 <期望口吻> 且包含任务数 N 的强调
  # 元素定位:
  # - catch-up layer2 title: node_id=88215:37174, data-testid=desk-catchup-title-view
  # PRD 来源: E5-3 AC1-AC4

  例子:
    | tone     | 期望口吻           |
    | positive | 正向陪伴与好事汇总 |
    | neutral  | 中性处理 N 件事    |
    | negative | 冷静风险提示口吻   |

@ui @function @smoke
场景: DESK-054 - 全屏汇报 N 为有新信号的任务数非 Signal 总数
  假如 用户有 2 个任务各有新信号且共 5 条未读 Signal
  当 全屏汇报 Layer 2 展示 N
  那么 N 应显示为 2 而非 5
  # 元素定位:
  # - catch-up layer2 title: node_id=88215:37174, data-testid=desk-catchup-title-view
  # PRD 来源: E5-2 AC7

@ui @function @edge-case
场景: DESK-055 - Push 已点击的 Signal 不计入全屏汇报触发阈值
  假如 用户有 4 条未读 Signal 但已通过 Push 点击其中 2 条
  当 系统计算是否触发全屏汇报
  那么 仅未读且未通过 Push 点击的 Signal 应计入阈值
  而且 若计入后不足 3 条则不应触发全屏汇报
  # 元素定位:
  # - catch-up root: node_id=88215:37163, data-testid=desk-catchup-root-view
  # PRD 来源: E5-1 AC4

@ui @function @edge-case
场景: DESK-056 - 全屏汇报下滑关闭停留在当前 App 入口
  假如 用户正在查看全屏汇报且 App 启动默认在 Invest Tab
  当 用户下滑关闭全屏汇报
  那么 应关闭 teaser 且停留在 Invest Tab 当前入口
  而且 不应自动跳转到 "/desk"
  # 元素定位:
  # - catch-up root: node_id=88215:37163, data-testid=desk-catchup-root-view
  # PRD 来源: E5-4 AC2

@ui @function @smoke
场景: DESK-057 - History 区 Signal 详情 drawer 仅提供 Ask Ed
  假如 用户位于 "/desk/:id" 且 History 区有已读 Signal
  当 用户点击 History 某条打开 Signal 详情 drawer
  那么 drawer 内应仅显示 "Ask Ed" 操作
  而且 不应显示 Dislike 或负反馈入口
  # 元素定位:
  # - history item: node_id=87676:36860, data-testid=desk-detail-history-item-click
  # - drawer ask ed: node_id=TBD, data-testid=desk-detail-history-drawer-ask-ed-click, note=History drawer 稿内无 Ask Ed 层
  # PRD 来源: E3-3 AC2-AC3

@ui @function @edge-case
场景: DESK-058 - History 区已读 Signal 曝光不重复标已读
  假如 History 区 Signal 已为已读状态
  当 用户滚动使该 History 项进入屏幕可见
  那么 不应再次触发已读事件或跨端同步
  # 元素定位:
  # - history item: node_id=87676:36860, data-testid=desk-detail-history-item-click
  # PRD 来源: E3-3 AC4

@ui @function @smoke
场景: DESK-059 - Latest signals 默认展开且按时间倒序
  假如 用户位于 "/desk/:id" 且 Latest 区有多条未读 Signal
  当 页面加载完成
  那么 Latest signals 区应默认展开
  而且 Signal 卡片应按时间倒序排列(最新在上)
  # 元素定位:
  # - latest title: node_id=87676:36718, data-testid=desk-detail-latest-title-view
  # - signal card sample: node_id=87676:36720, data-testid=desk-detail-signal-card-view
  # PRD 来源: E3-2 AC1

@ui @function @smoke
场景: DESK-060 - 任务列表页点击返回回到主屏
  假如 用户位于 "/desk/list"
  当 用户点击左上返回
  那么 应返回 "/desk"
  # 元素定位:
  # - list back: node_id=87676:36623, data-testid=desk-list-back-click
  # PRD 来源: E2-1 AC2

@ui @function @edge-case
场景: DESK-061 - Deleted 任务不出现在任务列表
  假如 用户已将某任务 Delete 为 Deleted 状态
  当 用户进入 "/desk/list"
  那么 列表不应显示该 Deleted 任务
  # 元素定位:
  # - list page: node_id=87676:36618, data-testid=desk-list-page-view
  # PRD 来源: E2-1 AC7, E4-3 AC4

@ui @function @edge-case
场景: DESK-062 - 列表任务从未产出 Signal 时副文案 fallback
  假如 某 Active 任务从未产出过 Signal
  当 用户查看 "/desk/list" 该任务卡
  那么 卡片副文案应使用任务描述节选作为 fallback
  而且 不应显示空的信号摘要标题
  # 元素定位:
  # - list item: node_id=87676:36633, data-testid=desk-list-item-open-click
  # PRD 来源: E2-1 AC5

@ui @function @edge-case
场景: DESK-063 - 列表无任务或全 Deleted 时展示 No Trackers 空态
  假如 用户尚无任何任务或所有任务均为 Deleted
  当 用户进入 "/desk/list"
  那么 应展示与 E1-4 一致的 No Trackers 空态引导
  # 元素定位:
  # - empty root: node_id=87995:38255, data-testid=desk-empty-no-trackers-view
  # PRD 来源: E2-2 AC5

@ui @function @edge-case
场景: DESK-064 - Quiet row 为灰色弱化样式
  假如 用户主屏应显示 Quiet row
  当 用户查看 Quiet row 文案区域
  那么 文案区域应使用灰色弱化样式(非主内容高对比)
  # 元素定位:
  # - quiet copy: node_id=87676:36528, data-testid=desk-main-quiet-copy-view
  # PRD 来源: E1-3 AC5

@ui @function @smoke
场景: DESK-065 - Signal 已读后 Tab 红点与 App 角标派生更新
  假如 Desk Tab 入口或 App 角标因未读 Signal 显示红点
  当 用户在详情页将最后一条未读 Signal 标为已读
  那么 Desk Tab 入口红点应同步消失或递减
  而且 App 角标未读数应同步更新
  # 元素定位:
  # - desk tab badge: node_id=TBD, data-testid=desk-tab-badge-view
  # - app icon badge: node_id=TBD, data-testid=app-icon-badge-view
  # PRD 来源: E7-1 AC5

@ui @function @edge-case
场景: DESK-066 - Signal 正负反馈与 Add Holding 不同步已读态
  假如 用户在某 Signal 上点击 Dislike 或 Add Holding(若展示)
  当 操作完成
  那么 该操作状态不应改变 Signal 未读/已读状态
  而且 跨端已读同步规则仍仅由三渠道已读触发
  # 元素定位:
  # - dislike: node_id=88006:38494, data-testid=desk-detail-signal-dislike-click
  # PRD 来源: E7-1 AC6

@ui @function @edge-case
场景: DESK-067 - Push 前置教育点击 Don't show again 二次确认
  假如 Push 前置教育弹窗已展示
  当 用户点击 "Don't show again"
  那么 应弹出 Phoebe 终稿的二次确认文案
  当 用户在二次确认中选择确认不再展示
  那么 后续不应再展示 Push 前置教育
  # 元素定位:
  # - push pre-permission: node_id=TBD, data-testid=desk-push-pre-permission-dialog-view
  # - dont-show-again confirm: node_id=TBD, data-testid=desk-push-dont-show-again-confirm-view
  # PRD 来源: E6-1 AC4

@ui @function @edge-case
场景: DESK-068 - 连续 3 次划走同类 Push 触发降权
  假如 用户连续 3 次划走同一类「评级变化」Push 且未进 App
  当 同类场景再次满足 Push 条件
  那么 该类 Push 触发权重应降低(如 P0 降为 P1 档)
  # 元素定位:
  # - push notification: node_id=TBD, data-testid=desk-push-notification-view, note=系统通知样式
  # PRD 来源: E6-4 AC3

@ui @function @edge-case
场景: DESK-069 - 用户在系统设置关闭 Push 权限后后端不再推 Push
  假如 用户在 iOS/Android 系统设置中关闭 Push 权限
  当 后端产生 P0/P1 Signal
  那么 不应向该设备发送 Push
  而且 站内铃铛与 Desk 未读展示仍应正常
  # 元素定位:
  # - in-app bell: node_id=TBD, data-testid=desk-notification-bell-view
  # PRD 来源: E6-4 AC4

@ui @function @edge-case
场景: DESK-070 - 点击 Push 进 App 视为强正反馈保持频次
  假如 用户收到某任务相关 Push
  当 用户点击 Push 进入 App 并打开对应内容
  那么 后端应记录强正反馈且该任务类似场景 Push 频次不应被降权
  # 元素定位:
  # - push deep link landing: node_id=87676:36690, data-testid=desk-detail-page-view
  # PRD 来源: E6-4 AC1

@ui @function @edge-case
场景大纲: DESK-071 - P0 Push Title 与 Body 字符与内容规则
  假如 发生 P0 Signal 且系统发送 Push
  当 用户收到 Push 通知
  那么 Title 长度应不超过 <title_max> 字符
  而且 Title 应包含资产名与方向动词且不含具体数字
  而且 Body 长度应不超过 <body_max> 字符
  而且 Body 应包含影响数字与轻量行动召唤
  # 元素定位:
  # - push notification: node_id=TBD, data-testid=desk-push-notification-view
  # PRD 来源: E6-2 AC3-AC4

  例子:
    | title_max | body_max |
    | 30        | 80       |

@ui @function @edge-case
场景: DESK-072 - P1 聚合 Push 展示任务级汇总文案
  假如 同一任务 24h 内产生 3 条 P1 Signal
  当 系统发送聚合 Push
  那么 Title 应类似 "NVDA 今早 3 个新更新" 的任务级汇总
  而且 Body 应说明多类信号变化并引导进任务详情查看
  # 元素定位:
  # - push notification: node_id=TBD, data-testid=desk-push-p1-aggregate-view
  # PRD 来源: E6-3 AC2

@ui @function @edge-case
场景: DESK-073 - Push 点击跨端已读应在 2 秒内同步到 Web
  假如 用户端 A(iOS)点击 Push 将 Signal 标为已读
  而且 用户端 B(Web)同时打开 Desk
  当 端 B 在 2 秒内拉取状态
  那么 端 B 应看到该 Signal 已为已读
  # 元素定位:
  # - read status sync: node_id=TBD, data-testid=desk-read-status-sync-view
  # PRD 来源: E7-2 AC4-AC5

@ui @function @edge-case
场景: DESK-074 - 通过 Push 历史链接进入 Deleted 任务显示 archived
  假如 某任务已为 Deleted
  当 用户点击该任务的历史 Push 通知进入 "/desk/:id"
  那么 应显示 archived 只读详情而非 404
  而且 行为应与 DESK-021 一致
  # 元素定位:
  # - archived page: node_id=TBD, data-testid=desk-detail-archived-view, note=Figma 刷新后仍无 Deleted/archived 画板; 仅有暂停态标注 Frame 87676:38544
  # PRD 来源: E3-4 AC5, E4-3 AC4-AC7

# 本期不做: Figma 87676:36629 备注「這一期不做」— 仅下版启用, V2.7.1 不测正向
@ui @function @edge-case @next-release
场景: DESK-075 - 任务列表 Search Tracker 与 Sort 入口(Figma 2026-05-29)
  假如 下版已 ship 列表搜索排序能力
  而且 用户位于 "/desk/list"
  当 用户查看列表顶部
  那么 应显示 Search Tracker 搜索栏
  而且 应显示 Sort 按钮
  当 用户在搜索栏输入任务关键词
  那么 列表应仅展示名称匹配的任务卡
  # 元素定位:
  # - search sort bar: node_id=87676:36629
  # - search input: node_id=87676:36630, data-testid=desk-list-search-input-view
  # - sort open: node_id=87676:36631, data-testid=desk-list-sort-open-click
  # Figma 刷新: desk_tab_figma_refresh_2026_05_29.md
  # 本期不做: 见文件头「本期不做」表
  # PRD 来源: E2-1(设计扩展)

# 本期不做: Figma 87676:38044 Backdrop 备注「這一期不做」— 仅下版启用
@ui @function @edge-case @next-release
场景: DESK-076 - Sort by drawer 选项与 Confirm
  假如 用户位于 "/desk/list" 且下版 Search/Sort 已 ship
  当 用户点击 Sort 按钮
  那么 应打开 Sort by drawer 标题 "Sort by"
  而且 副标题应显示 "Choose how to order your trackers"
  而且 应展示选项 "Credit"、"Newest"、"Number of trackers"、"Goal expiry time"、"Goal created time"
  而且 默认应勾选 "Newest"
  当 用户选择 "Credit" 并点击 "Confirm"
  那么 drawer 应关闭
  而且 列表应按 Higher impact first 规则重排
  # 元素定位:
  # - sort drawer: node_id=87676:38043, data-testid=desk-list-sort-drawer-view
  # - sort title: node_id=87676:38050, subtitle=87676:38051
  # - option credit: node_id=87676:38056, newest=87676:38061, confirm btn=87676:38082
  # - sort confirm: node_id=87676:38082, data-testid=desk-list-sort-confirm-click
  # - sort option credit click: node_id=87676:38056, data-testid=desk-list-sort-option-credit-click
  # Figma 刷新: desk_tab_figma_refresh_2026_05_29.md
  # 本期不做: 见文件头「本期不做」表
  # PRD 来源: E2-1(设计扩展)

@ui @function @edge-case
场景: DESK-077 - Desk 主屏 Summary 加载骨架屏
  假如 Summary 接口尚未返回
  当 用户进入 "/desk"
  那么 应展示骨架屏占位而非空白(Eyebrow 与 Summary 区 shimmer)
  当 Summary 流式首包到达
  那么 骨架屏应切换为真实 Eyebrow 与 Summary 文案
  # 元素定位:
  # - skeleton root: node_id=88929:37949, data-testid=desk-main-skeleton-view
  # - eyebrow shimmer: node_id=88929:44486, summary shimmer=88929:44492
  # Figma 刷新: 骨架屏 Frame 88929:37949
  # PRD 来源: E1-1 AC2(加载体验)
