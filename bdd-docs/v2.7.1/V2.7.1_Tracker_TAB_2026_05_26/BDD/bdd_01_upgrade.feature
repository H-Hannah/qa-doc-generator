# language: zh-CN
功能: Tracker Tab - 主屏与任务管理
  为了让用户能一眼看到 Ed 的跟踪成果，并有效管理所有追踪任务
  作为 已登录用户
  我希望 在 Tracker Tab 主屏查看摘要和信号，在详情页管理任务

  背景:
    假如 用户已登录 Edgen 平台
    而且 用户进入 Tracker Tab 主屏 "/trackers"

@ui @smoke @regression
场景: TRACKER-001 - 查看 Summary 一句话总结
  当 页面加载完成
  那么 顶部应显示 "What I’ve Watched for You" 标题
  而且 其下方应显示 Summary 一句话总结文案

@ui @smoke @regression
场景: TRACKER-002 - 查看 What Ed Found 中的新信号任务
  假如 用户存在带有新信号的 Active 任务
  当 用户查看主屏列表区域
  那么 应显示 "What Ed Found" 区块标题
  而且 仅展示 Active 状态的任务
  而且 任务卡片按最高紧急信号等级及时间倒序排列
  而且 每张卡片应显示任务名称、信号摘要和 "N signals · 相对时间"
  当 用户点击某任务卡片进入详情页后返回
  那么 该任务卡片的未读红点应消失
  当 用户离开 Tracker 主屏再次返回
  那么 该任务应从 "What Ed Found" 消失并归入 My Trackers 列表

@ui @smoke @regression
场景: TRACKER-003 - 查看 Quiet 区域（静默运行任务）
  假如 用户存在至少1个无新信号的 Active 任务
  当 用户查看主屏底部 Quiet 区域
  那么 应显示 "Ed is keeping N other watches quietly running. View all ›" 文案
  当 用户点击 "View all ›"
  那么 应跳转至 My Trackers 列表页 "/trackers/list"

@ui @function @edge-case
场景: TRACKER-004 - 无任务时的空态引导
  假如 用户当前没有任何 Tracker 任务
  当 用户进入 Tracker Tab 主屏
  那么 应显示空态提示 "你还没有 Ed 在帮你盯的事"
  而且 应显示中心 CTA 按钮 "+ Tell Ed to watch something"
  当 用户点击 "+ Tell Ed to watch something"
  那么 应拉起聊天窗口并触发主动 Offer 流程

@ui @smoke @regression
场景: TRACKER-005 - My Trackers 列表基础展示
  当 用户进入 My Trackers 列表页 "/trackers/list"
  那么 页面标题应为 "My Trackers"
  而且 列表应按创建时间倒序展示所有 Active 和 Paused 任务
  而且 不显示 Stopped 状态的任务
  而且 每行应显示：状态 chip、任务名称、Total signals 及 Last updated 时间

@ui @smoke @regression
场景: TRACKER-006 - Paused 任务视觉区分
  假如 My Trackers 列表中存在 Paused 状态的任务
  当 用户查看该任务行
  那么 状态 chip 应显示为 "Paused" 且为暂停样式
  而且 其他字段应正常展示只读历史信息

@ui @smoke @regression
场景: TRACKER-007 - 任务详情页顶部关键信息
  当 用户进入某个任务详情页 "/trackers/:id"
  那么 顶部应显示状态 chip、任务名称和 "Total N signals · Last checked" 信息
  而且 若有关联 Support Goal，则应显示 "Support Goal: {Goal名称}"

@ui @smoke @regression
场景: TRACKER-008 - Latest Findings 未读信号展示与已读逻辑
  假如 任务详情页存在未读 Signal
  当 用户查看 Latest Findings 区域
  那么 未读 Signal 应默认展开并按时间倒序排列
  而且 每张 Signal 卡片应显示标题、正文、资产、表格及时间
  而且 卡片底部应显示 "Ask Ed" 和 "View Details" 操作
  当 Signal 卡片在屏幕曝光达到 2 秒
  那么 该 Signal 应自动标记为已读

@ui @function
场景: TRACKER-009 - History 历史记录查看
  假如 任务存在已读的历史 Signal
  当 用户查看 History 区域
  那么 历史记录默认折叠，仅显示标题和时间
  当 用户点击某条历史记录
  那么 应弹出 Drawer 显示该 Signal 的完整内容

@ui @smoke
场景: TRACKER-010 - 查看 What Ed Tracks 任务描述
  当 用户在详情页查看任务描述区域
  那么 应显示 "What Ed Tracks" 区块
  而且 包含任务详细描述、Timeframe、Delivery 及 Support Goal 信息

@ui @function
场景: TRACKER-011 - 详情页返回行为
  假如 用户从主屏 What Ed Found 进入详情页
  当 用户点击左上角返回按钮
  那么 应返回 Tracker 主屏
  假如 用户从外部（如 Push 或 Chat）进入详情页
  当 用户点击左上角返回按钮
  那么 应返回 Tracker 主屏 "/trackers"

@ui @smoke @regression
场景大纲: TRACKER-012 - 任务状态管理（Pause / Resume / Stop）
  假如 用户进入 <初始状态> 的任务详情页
  当 用户打开 Manage Drawer
  而且 用户点击 <操作按钮>
  那么 任务状态应变更为 <目标状态>
  而且 界面应反映对应状态的样式和可用操作

  例子:
    | 初始状态 | 操作按钮          | 目标状态 |
    | Active   | Pause watching    | Paused   |
    | Paused   | Restart watching  | Active   |
    | Active   | Delete            | Stopped  |

@ui @edge-case
场景: TRACKER-013 - Stopped 任务只读状态
  假如 用户将任务 Stopped
  当 用户再次进入该任务详情页
  那么 状态 chip 应显示为灰色 "Stopped" 及停止时间
  而且 Latest Findings 区域不应显示
  而且 Manage Drawer 入口不应显示