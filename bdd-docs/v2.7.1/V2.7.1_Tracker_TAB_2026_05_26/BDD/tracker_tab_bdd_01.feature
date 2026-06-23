# language: zh-CN
功能: V2.7.1 新增 Tracker TAB (主屏与详情)
  为了让用户能一眼看到 Ed 替自己盯了什么，并能管理所有主动设置的任务
  作为 Tracker Tab 用户
  我希望能在主屏查看摘要和列表，并在详情页管理任务

@ui @function @smoke
场景: TRACKER-001 - 进 Tracker Tab 看到 Summary 一句话总结
  假如 用户已设置过追踪任务
  而且 用户进入 "/trackers" 主屏
  当 页面加载完成
  那么 应该在顶部 Eyebrow 显示"What Ed Watched for You"(node_id="87765:40778", data-testid="trackers-summary-eyebrow-view")
  而且 应该在 Eyebrow 下显示 Summary 一句话总结(node_id="87765:40779", data-testid="trackers-summary-summary-view")
  # 设计参考 LINK: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=87763:40559
  # PRD 来源: Story E1-1

@ui @function @smoke
场景: TRACKER-002 - 在 What Ed Found 看到最近有新信号的任务卡片
  假如 用户存在有新信号的 Active 任务
  当 用户查看 Tracker 主屏
  那么 应该显示"What Ed Found"区块标题
  而且 仅显示 Active 任务；Paused 和 Stopped 任务不在主屏显示
  而且 应该按该任务下最高紧急 Signal 等级及时间倒序展示任务卡片列表
  而且 每张卡片应该显示"任务名称"、"信号摘要标题"以及"N signals · 相对时间"
  当 用户点击任意任务卡片进入详情页后返回主屏
  那么 该任务卡片上的红点应该消失
  当 用户离开 Tracker 主屏再次返回时
  那么 该任务卡片应该从"What Ed Found"中消失，并归入"My Trackers"列表
  # 设计参考 LINK: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=87763:40559
  # PRD 来源: Story E1-2

@ui @function @smoke
场景: TRACKER-003 - 知道 Ed 还在后台静默盯着多少无新动静的任务
  假如 用户有至少 1 个 Active 任务但没有新信号
  当 用户查看 Tracker 主屏
  那么 应该在列表下方显示 Quiet row 文案"Ed is keeping N other watches quietly running. View all ›"
  当 用户点击"View all ›"
  那么 应该进入任务列表页 "/trackers/list"
  而且 "My Trackers"按钮应该支持悬停交互 (ON_HOVER)
  # 设计参考 LINK: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=87763:40559
  # PRD 来源: Story E1-3

@ui @function @edge-case
场景: TRACKER-004 - 新手无任务时被引导 Tell Ed to watch something
  假如 用户已登录但尚无任何任务
  当 用户进入 Tracker Tab
  那么 应该显示空态文案"你还没有 Ed 在帮你盯的事"
  而且 应该显示中心 CTA 按钮"+ Tell Ed to watch something"
  当 用户点击"+ Tell Ed to watch something"按钮
  那么 应该拉起 chat 且触发主动 Offer 流程
  # 设计参考 LINK: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=87763:40559
  # PRD 来源: Story E1-4

@ui @function @smoke
场景: TRACKER-005 - 在 My Trackers 看到所有任务列表
  假如 用户位于 "/trackers/list" 页面
  当 用户查看任务列表
  那么 顶部应该显示"My Trackers"标题和返回按钮
  而且 应该按创建时间倒序显示所有 Active 和 Paused 的任务
  而且 不应该显示 Stopped 状态的任务
  而且 每一行应该显示状态 chip、任务名称、Total N signals 及 Last updated
  而且 "Active" 状态的 chip 应该带有"Signal"图标
  # 注：Search 和 Sort 功能由于 Figma 批注标明“这一期不做”，故在此暂不包含其测试断言
  # 设计参考 LINK: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=87763:40559
  # PRD 来源: Story E2-1

@ui @function @smoke
场景: TRACKER-006 - 通过 Paused chip 视觉区分暂停的任务
  假如 列表中存在 Paused 状态的任务
  当 用户查看该任务的卡片
  那么 状态 chip 应该显示为红色的"Paused"并带有"stop"图标
  而且 Total signals 等字段应该正常显示只读历史信息
  # 设计参考 LINK: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=87763:40559
  # PRD 来源: Story E2-2

@ui @function @smoke
场景: TRACKER-007 - 详情页顶部一眼看到状态未读数和关联 Goal
  假如 用户进入任务详情页 "/trackers/:id"
  当 用户查看页面顶部
  那么 应该显示状态 chip、任务名称和"Total N signals · Last checked"信息
  而且 如果有关联 Goal，应该显示"Support Goal: {Goal名称}"
  而且 应该在"Latest Findings"标题旁显示未读数 tag
  # 设计参考 LINK: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=87763:40559
  # PRD 来源: Story E3-1

@ui @function @smoke
场景: TRACKER-008 - Latest Findings 直接看到未读 Signal 全文及 Ask Ed
  假如 任务详情页的 Latest Findings 区有未读 Signal
  当 用户浏览该区域
  那么 未读 Signal 应该默认展开并按时间倒序排列
  而且 每张卡片应该显示标题、正文、资产、Table和时间
  而且 卡片底部应该显示"Ask Ed"和"👎"操作按钮
  而且 "Ask Ed"按钮应该支持点击 (ON_CLICK) 和悬停 (ON_HOVER) 交互
  而且 应该显示"View Details"按钮，支持悬停 (ON_HOVER) 交互
  当 Signal Card 在屏幕上曝光达到 2 秒
  那么 该 Signal 应该被标记为已读
  # 设计参考 LINK: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=87763:40559
  # PRD 来源: Story E3-2

@ui @function @smoke
场景: TRACKER-009 - History 看到已读历史并可点击展开 Drawer
  假如 任务有已读的历史 Signal
  当 用户查看 History 区域
  那么 历史记录应该默认处于折叠态，仅显示标题和时间
  当 用户点击某条历史 Signal
  那么 应该弹出 Drawer 显示该 Signal 完整内容，并提供关联的分析数据
  # 设计参考 LINK: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=87763:40559
  # PRD 来源: Story E3-3

@ui @function @smoke
场景: TRACKER-010 - 在任务详情页直接查看 What Ed Tracks 描述
  假如 用户位于任务详情页
  当 用户查看详情页任务描述区域
  那么 应该直接在页面上显示"What Ed Tracks"区块，且无需弹出 Drawer
  而且 应该包含任务详情的描述信息
  而且 应该显示关联的"Support Goal"字段
  而且 "Support Goal"的文本应包含"Beat the S&P with Ed"
  # 设计参考 LINK: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=87763:40559
  # PRD 来源: Story E3-4

@ui @function @edge-case
场景: TRACKER-011 - 详情页返回原入口及外部入口 Fallback
  假如 用户从主屏 What Ed Found 任务卡进入详情
  当 用户点击左上返回
  那么 应该返回主屏
  假如 用户从 Push 或 Chat 引用进入详情页
  当 用户点击左上返回
  那么 应该跳至 Tracker Tab 主屏 "/trackers"
  # 设计参考 LINK: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=87763:40559
  # PRD 来源: Story E3-5

@ui @function @smoke
场景: TRACKER-012 - 通过 Manage drawer 暂停 Active 任务
  假如 用户在 Active 任务详情页
  当 用户点击右上角"file 🌓"图标
  那么 应该展开 Manage drawer
  而且 Drawer 应该显示"Pause watching"和"Delete"按钮
  当 用户点击"Pause watching"按钮
  那么 任务应该变更为 Paused 状态且停止产出新信号
  # 设计参考 LINK: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=87763:40559
  # PRD 来源: Story E4-1

@ui @function @smoke
场景: TRACKER-013 - 在 Paused 任务上点 Resume 恢复扫描
  假如 用户在 Paused 任务详情页展开 Manage drawer
  当 页面显示"Restart watching"和"Delete"操作时
  而且 用户点击"Restart watching"按钮
  那么 任务应该变回 Active 状态
  而且 从恢复时刻起恢复扫描产生新信号
  # 设计参考 LINK: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=87763:40559
  # PRD 来源: Story E4-2

@ui @function @edge-case
场景: TRACKER-014 - Stopped 任务变成 archived 只读
  假如 用户在 Manage drawer 中点击"Delete"
  当 弹出标题为"Confirm to stop this tracker?"的确认对话框时
  而且 用户点击"Confirm"
  那么 任务应该变更为 Stopped 状态且不可恢复
  而且 详情页顶部 chip 应该显示为灰色的"Stopped"及停止时间戳
  而且 Latest Findings 区应该不再显示且不再展示"file 🌓"图标
  # 设计参考 LINK: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=87763:40559
  # PRD 来源: Story E4-3
