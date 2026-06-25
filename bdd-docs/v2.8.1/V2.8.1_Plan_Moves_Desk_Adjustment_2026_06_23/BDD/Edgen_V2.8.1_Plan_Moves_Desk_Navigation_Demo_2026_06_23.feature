# language: zh-CN
功能: Desk 入口 trackers 管理与 Activity Demo 改名

  背景:
    假如 用户已使用有效账号登录 Edgen

  @ui @function
  场景: AC-001 - 从一级 tab 顶部 Desk 入口进入 trackers 列表
    假如 用户位于 Brief,Invest,Plan,Chat 任一一级 tab
    当 用户点击顶部 Desk 入口图标
    那么 应进入 Desk trackers 列表
    而且 底部仍保持 Brief,Invest,Plan,Chat 4 个一级 tab
    # PRD 来源: Story 1 AC-001

  @ui @function
  场景: AC-002 - unread 信号大于 0 时 Desk 入口展示红点
    假如 后端聚合 unread 信号计数大于 0
    当 用户进入任一一级 tab 并查看顶部 Desk 入口图标
    那么 图标右上角应显示红点
    而且 红点仅为 dot 形态
    而且 红点不显示数字
    # PRD 来源: Story 1 AC-002

  @ui @function
  场景: AC-003 - unread 信号等于 0 时 Desk 入口不展示红点
    假如 后端聚合 unread 信号计数等于 0
    当 用户进入任一一级 tab 并查看顶部 Desk 入口图标
    那么 图标不应显示红点
    # PRD 来源: Story 1 AC-003

  @ui @function
  场景: AC-004 - Desk trackers 列表按 Active 和 Paused 展示
    假如 用户至少创建过 1 个 Active tracker 和 1 个 Paused tracker
    当 用户点击顶部 Desk 入口进入 Desk
    那么 应展示 trackers 列表
    而且 Active tracker 应排在 Paused tracker 前
    而且 Deleted tracker 不应显示
    # PRD 来源: Story 1 AC-004

  @ui @function
  场景: AC-005 - tracker 行按 has_new 展示未读 dot
    假如 Desk 列表中同时存在 has_new=true 和 has_new=false 的 tracker
    当 用户查看 Desk trackers 列表
    那么 has_new=true 的 tracker 行右侧应显示未读 dot
    而且 has_new=false 的 tracker 行不应显示未读 dot
    # PRD 来源: Story 1 AC-005

  @ui @function
  场景: AC-006 - 进入 tracker 详情后未读 dot 消失
    假如 Desk 列表中存在带未读 dot 的 tracker
    当 用户点击带未读 dot 的 tracker 行进入详情
    那么 应进入 "/desk/:id" 详情页
    当 用户返回 Desk 列表
    那么 该 tracker 应被视为已读
    而且 该行未读 dot 应消失
    # PRD 来源: Story 1 AC-006

  @ui @function
  场景: AC-007 - 从未创建 tracker 时展示 Desk 空态
    假如 用户从未创建过 tracker
    当 用户点击顶部 Desk 入口进入 Desk
    那么 应展示空态标题 "Give me something to watch"
    而且 应展示副文案与推荐入口
    而且 不应展示列表底部 "Tell Ed to watch something" CTA
    # PRD 来源: Story 1 AC-007

  @ui @function
  场景: AC-008 - 非空态 Desk 底部 CTA 拉起 Chat 创建 tracker
    假如 用户已进入非空态 Desk 列表
    当 用户点击底部 "Tell Ed to watch something"
    那么 应拉起 Chat
    而且 应进入 tracker 任务创建链路
    # PRD 来源: Story 1 AC-008

  @ui @function
  场景: AC-009 - trackers 列表加载失败展示错误卡
    假如 trackers 列表接口超时 3s 或返回错误
    当 用户点击顶部 Desk 入口进入 Desk
    那么 列表区域应展示 inline 错误卡 "Couldn't load your trackers. Tap to retry."
    # PRD 来源: Story 1 AC-009

  @ui @function
  场景: AC-034 - 未完成 check-up 时展示 Activity demo 引导
    假如 用户未完成 check-up
    当 用户进入 Activity demo
    那么 顶部标题应展示 "Demo"
    而且 底部提示卡应展示 "This is just sample data"
    而且 底部提示卡应展示 "Start your check-up to see yours."
    # PRD 来源: Story 4 AC-034

  @ui @function
  场景: AC-035 - 未付费时展示 Activity locked demo 引导
    假如 用户未付费
    当 用户进入 Activity locked demo
    那么 顶部标题应展示 "Demo"
    而且 底部提示卡应展示 "This is just sample data"
    而且 底部提示卡应展示 "Upgrade to unlock yours."
    # PRD 来源: Story 4 AC-035

  @ui @function
  场景: AC-036 - 关闭 Activity demo 或 locked demo 返回上一级
    假如 用户位于 Activity demo 或 locked demo
    当 用户点击关闭按钮
    那么 应退出 demo 或 locked 预览
    而且 应返回上一级入口
    # PRD 来源: Story 4 AC-036

  @ui @function
  场景: AC-037 - 上游旧 tab 名称统一替换为 Activity 与 Check-ups
    假如 系统中存在旧 Plan 子 tab 引用
    当 用户查看 onboarding,空态,报告页跳转引导,push 文案模板
    那么 Next Step,For you,Moves 应替换为 Activity
    而且 Diagnosis 应替换为 Check-ups
    # PRD 来源: Story 4 AC-037
