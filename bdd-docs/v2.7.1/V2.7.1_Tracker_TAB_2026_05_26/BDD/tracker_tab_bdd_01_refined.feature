# language: zh-CN
功能: V2.7.1 Desk TAB 细化版 (同步 2026-05-26/2026-05-27 PRD + Figma 5u9TvHh6FzxydDBW6ncDja)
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
  # - eyebrow title: node_id=87715:35623(desktop)/87676:36481(mobile), data-testid=desk-main-eyebrow-title-view
  # - summary text: node_id=87676:36482(mobile), data-testid=desk-main-summary-stream-view
  # Figma: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja?node-id=87676-36460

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
  # - found item sample: node_id=87676:36489, data-testid=desk-main-found-item-open-click
  # - quiet copy: node_id=87676:36528, data-testid=desk-main-quiet-copy-view
  # - quiet view all: node_id=87715:35671(desktop)/87676:36529(mobile), data-testid=desk-main-quiet-view-all-click

@ui @function @smoke
场景: DESK-003 - 主屏右上 All Notes 进入列表
  假如 用户位于有内容的主屏 "/desk"
  当 用户点击右上 "All Notes"
  那么 应跳转到 "/desk/list"
  # 元素定位:
  # - header link: node_id=87676:36471(desktop)/87922:37565(no-signal), data-testid=desk-main-all-notes-click
  # 文案说明: Figma 当前为 "All Notes"; PRD E2 目标文案为 "My Trackers"

@ui @function @smoke
场景: DESK-004 - 主屏底部 Tell Ed to watch something
  假如 用户有任务且主屏非 No Trackers/No Signal 空态
  当 用户查看主屏底部
  那么 应显示 "Tell Ed to watch something"
  当 用户点击该 CTA
  那么 应拉起 chat 并进入主动 Offer 流程
  # 元素定位:
  # - cta: node_id=87715:35674(desktop)/87676:36532(mobile), data-testid=desk-main-tell-ed-cta-click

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
  # Figma: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja?node-id=87995-38255

@ui @function @edge-case
场景: DESK-006 - 未登录 Sign-in wall
  假如 用户未登录
  当 用户通过 Tab/Push/Deeplink 进入 "/desk"
  那么 应显示 Sign-in wall 含 "Sign in to see what Ed's tracking for you" 与 Sign-in 按钮
  当 用户完成登录
  那么 应回到 "/desk"
  # PRD E1-4 AC1; Figma Sign-in wall node 待设计稿补充后更新 node_id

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

@ui @function @edge-case
场景: DESK-008 - No Signal 入口 See what's moving 跳转 Invest
  假如 用户处于 No Signal 空态
  当 用户点击 "See what's moving"
  那么 应跳转到 Invest Tab
  # 元素定位:
  # - card: node_id=87959:37817, title=87959:37821, subtitle=87959:37823, data-testid=desk-empty-see-moving-click
  # Figma: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja?node-id=87959-37817

@ui @function @edge-case
场景: DESK-009 - No Signal 入口 Explore opportunities 跳转 Brief
  假如 用户处于 No Signal 空态
  当 用户点击 "Explore opportunities"
  那么 副文案应显示 "Browse new ideas and signals worth a closer look."
  而且 应跳转到 Brief Tab
  # 元素定位:
  # - card: node_id=88006:38430, title=88006:38434, subtitle=88006:38435, data-testid=desk-empty-explore-opportunities-click

@ui @function @edge-case
场景: DESK-010 - No Signal 入口 Ask Ed anything 拉起 chat
  假如 用户处于 No Signal 空态
  当 用户点击 "Ask Ed anything"
  那么 副文案应显示 "Talk market, give instructions, or tell Ed what to track."
  而且 应拉起 chat
  # 元素定位:
  # - card: node_id=88006:38439, title=88006:38443, subtitle=88006:38444, data-testid=desk-empty-ask-ed-anything-click

@ui @function @smoke
场景: DESK-011 - All Notes 列表页展示与排序
  当 用户进入 "/desk/list"
  那么 顶部应显示 "All Notes" 与返回按钮
  而且 列表排序应为 Active 在前、Paused 在后
  而且 Active chip 应为绿色 "Active"
  而且 Paused 行应显示红色 "Paused · Total N signals · 时间"
  而且 每行应含任务名称与最新 Signal 标题摘录副文案
  而且 不展示 Search bar 与 Sort(本期不 ship)
  # 元素定位:
  # - page root: node_id=87676:36618, data-testid=desk-list-page-view
  # - title: node_id=87676:36625, data-testid=desk-list-title-view
  # - back: node_id=87676:36623, data-testid=desk-list-back-click
  # - active chip sample: node_id=88035:37670, data-testid=desk-list-active-chip-view
  # - paused row sample: node_id=87676:36687, data-testid=desk-list-paused-chip-view
  # 文案说明: 列表标题 Figma 为 "All Notes"; PRD E2 目标为 "My Trackers"

@ui @function @smoke
场景: DESK-012 - 列表任务卡进入详情页
  假如 用户位于 "/desk/list"
  当 用户点击任一任务卡
  那么 应跳转到 "/desk/:id"
  而且 顶部应显示任务名称与 "Active · Total N signals · 相对时间" 或 Paused 等价文案
  # 元素定位:
  # - list item: node_id=87676:36633, data-testid=desk-list-item-open-click
  # - detail title: node_id=87676:36706(mobile)/87765:40788(desktop), data-testid=desk-detail-title-view
  # - status line: node_id=87676:36708, data-testid=desk-detail-status-line-view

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
  # Figma detail: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja?node-id=87676-36690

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

@ui @function @smoke
场景: DESK-015 - History 折叠项打开 Signal 详情 drawer
  假如 用户位于 "/desk/:id"
  当 用户点击 History 区某条如 "Bitcoin's technical setup strengthens"
  那么 应打开该条 Signal 详情 drawer 展示完整内容
  # 元素定位:
  # - history item: node_id=87676:36856/87676:36860(mobile), data-testid=desk-detail-history-item-click
  # - drawer root: node_id=TBD, data-testid=desk-detail-history-drawer-view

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
  # - drawer root active: node_id=88109:39015, paused: node_id=87676:38021, data-testid=desk-manage-drawer-view
  # - task desc: node_id=88109:39030, data-testid=desk-manage-task-desc-view
  # - close: node_id=88109:39024, data-testid=desk-manage-drawer-close-click
  # 文案说明: Figma 为 "Manage Note"; PRD E4 写 "Manage Trackers"

@ui @function @smoke
场景: DESK-017 - Active 任务执行 Pause this desk
  假如 当前任务为 Active 且已打开 Manage drawer
  当 用户点击 "Pause this desk"
  那么 任务状态应切换为 Paused
  而且 主屏 What Ed Found 中不应再显示该任务
  # 元素定位:
  # - pause: node_id=88109:39045, data-testid=desk-manage-pause-click

@ui @function @smoke
场景: DESK-018 - Paused 任务执行 Restart this desk
  假如 当前任务为 Paused 且已打开 Manage drawer
  当 用户点击 "Restart this desk"
  那么 任务状态应切换为 Active
  而且 从 Restart 时刻起恢复扫描(不补扫 Pause 期间)
  # 元素定位:
  # - restart: node_id=88125:5347, data-testid=desk-manage-restart-click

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
  # - dialog: node_id=87676:38564, title=I87676:38564;41:6506, body=I87676:38564;41:6507
  # - cancel: node_id=I87676:38564;125:7269, data-testid=desk-delete-confirm-cancel-click
  # - confirm: node_id=I87676:38564;125:7278, data-testid=desk-delete-confirm-confirm-click
  # PRD E4-3 目标文案 "Confirm to delete this tracker?" — 与当前 Figma 不一致, 以实现稿为准

@ui @function @edge-case
场景: DESK-020 - Delete 确认弹窗点击 Cancel
  假如 Delete 确认弹窗已打开
  当 用户点击 "Cancel"
  那么 弹窗应关闭且任务状态不变
  # 元素定位: 同 DESK-019 cancel 按钮

@ui @function @edge-case
场景: DESK-021 - Deleted 任务 archived 只读详情
  假如 任务已为 Deleted
  当 用户通过 URL/Push/chat 引用进入 "/desk/:id"
  那么 顶部 chip 应显示 "Deleted" 与删除时间
  而且 不应显示 Latest signals 区
  而且 History 仍只读可见且可点开 drawer
  而且 不应显示 "Manage Note" 按钮
  # PRD E4-3 AC5-7; archived 占位 Figma node 待补

@ui @function @edge-case
场景: DESK-022 - 详情页返回行为
  假如 用户从主屏 What Ed Found 进入 "/desk/:id"
  当 用户点击左上返回
  那么 应返回 "/desk"
  假如 用户从 "/desk/list" 进入详情
  当 用户点击左上返回
  那么 应返回 "/desk/list"
  假如 用户从 Push/Deeplink/chat 无栈进入详情
  当 用户点击左上返回
  那么 应 fallback 到 "/desk"
  假如 任务 ID 不存在
  当 用户进入 "/desk/:id"
  那么 应跳转 "/desk" 并 Toast "找不到这个任务"
  # 元素定位:
  # - back: node_id=87676:36695(mobile)/87765:40773(desktop), data-testid=desk-detail-back-click

@ui @function @smoke
场景: DESK-023 - 累积未读触发全屏汇报(Catch-up)
  假如 用户上次打开 App 后累计未读 Signal 达到 3 条及以上
  而且 这些未读 Signal 涉及任务数达到 2 个及以上
  当 用户在 24 小时内首次启动 App
  那么 应弹出全屏汇报页面 "Onboarding/Welcome"
  当 用户看完全屏汇报
  那么 本轮累计未读计数应重置
  # 元素定位:
  # - catch-up root: node_id=87676:37864(TBD, 需在 Figma 激活画板后补抓), data-testid=desk-catchup-root-view
  # PRD E5-1: 全屏汇报 24h 内最多 1 次; 不与 Push 前置教育同弹

@ui @function @smoke
场景: DESK-024 - 全屏汇报展示 3 层结构与动画
  假如 已触发全屏汇报
  当 用户查看 "Onboarding/Welcome"
  那么 顶部应显示 "ed: by edgen" logo 与 "Hi, {name}" 问候
  而且 中间应显示 "Ed handled N items in your absence."
  而且 应显示品牌副段文案(LLM 流式)
  而且 底部应显示全宽按钮 "Click to view"
  而且 文案应按层级错峰进场, N 计数器应带滚动与颜色过渡
  # 元素定位:
  # - catch-up title: node_id=TBD, data-testid=desk-catchup-title-view
  # - catch-up cta: node_id=TBD, data-testid=desk-catchup-click-to-view-click

@ui @function @smoke
场景: DESK-025 - 点击全屏汇报进入 Desk 主屏
  假如 用户正在查看全屏汇报
  当 用户点击 "Click to view" 或点击屏幕主体
  那么 应进入 Desk 主屏 "/desk"
  当 用户下滑关闭全屏汇报
  那么 应停留在当前 App 默认入口
  # 元素定位:
  # - click to view: node_id=TBD, data-testid=desk-catchup-click-to-view-click
  # - screen tap area: node_id=TBD, data-testid=desk-catchup-screen-tap-click

@ui @function @smoke
场景: DESK-026 - 首次进入 Desk 且未授权时展示 Push 前置教育
  假如 用户首次进入 Desk 且 Push 未授权
  当 页面加载完成
  那么 应展示一次 Push 前置教育弹窗
  而且 弹窗应包含 "开启 Push" 相关教育文案
  当 用户点击同意
  那么 应触发系统 Push 授权弹窗
  当 用户点击 "Don't show again"
  那么 后续不应再次展示该前置教育
  # 元素定位:
  # - push pre-permission dialog: node_id=TBD, data-testid=desk-push-pre-permission-dialog-view
  # PRD E6-1: 与全屏汇报不同步同弹

@ui @function @smoke
场景: DESK-027 - P0 紧急信号单条 Push 与锚点定位
  假如 用户已授权 Push
  而且 发生 P0 紧急 Signal 事件
  当 系统发送 Push
  那么 应以单条 Push 发送, 不参与聚合
  而且 Push Title 应包含资产名与方向动词, 不包含具体数字
  而且 Push Body 应包含影响数字与行动召唤
  当 用户点击该 Push
  那么 应跳转到 "/desk/:id" 并滚动定位到对应 Signal Card
  # 元素定位:
  # - signal anchor card: node_id=87676:36720(sample), data-testid=desk-detail-signal-anchor-view

@ui @function @smoke
场景: DESK-028 - P1 同任务多条信号聚合为 1 条 Push
  假如 同一任务在 24 小时内产生多条 P1 Signal
  当 系统发送 Push
  那么 应将该任务下多条 P1 信号聚合为 1 条 Push
  而且 Body 应说明不同类别变化摘要
  当 用户点击聚合 Push
  那么 应跳转 "/desk/:id" 且默认不做锚点滚动
  # 元素定位:
  # - detail page root: node_id=87676:36690, data-testid=desk-detail-page-view

@ui @function @edge-case
场景: DESK-029 - 划走 Push 触发弱负反馈与静默时段处理
  假如 用户收到 Push
  当 用户划走 Push 且未进入 App
  那么 后端应记录弱负反馈以降低同类触发权重
  当 当前时间位于用户时区 22:00-09:00 静默时段
  那么 不应发送普通 Push
  而且 P0 可降级写入站内铃铛通知
  # 元素定位:
  # - in-app bell entry: node_id=TBD, data-testid=desk-notification-bell-view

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
  # - chat引用卡 / push通知: node_id=TBD, data-testid=desk-cross-channel-read-sync-view
  # PRD E7-1: 已读触发以可见即标记, 无 dwell time 要求

@ui @function @edge-case
场景: DESK-031 - 多端并发与离线补传采用服务端最后写入
  假如 用户在端 A 与端 B 同时对同一 Signal 执行标读
  当 双端状态同步到服务端
  那么 应以服务端最后写入状态为准
  假如 端 A 离线后本地标读并稍后补传
  当 端 A 恢复网络并提交事件
  那么 服务端应按事件时间排序合并, 最终状态与服务端准实时态一致
  # 元素定位:
  # - read status service sync: node_id=TBD, data-testid=desk-read-status-sync-view
