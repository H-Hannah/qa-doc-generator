# language: zh-CN
功能: V2.7.1 新增 Tracker TAB (全屏汇报与 Push)
  为了在用户离开后回归时提供简短告知，并在不开 App 时推送关键信号
  作为 Tracker Tab 用户
  我希望能够接收全屏汇报、推送通知并实现多端状态同步

@ui @function @smoke
场景: TRACKER-015 - 累积 ≥3 未读且涉及 ≥2 任务时弹全屏汇报
  假如 用户上次打开 app 后累积未读 Signal 达到 3 条及以上
  而且 这些未读 Signal 涉及的任务数达到 2 个及以上
  当 用户在 24 小时内首次启动 App
  那么 应该弹出一屏 "Onboarding/Welcome" 页面
  当 用户看过全屏汇报后
  那么 累积未读数应该被重置
  # 设计参考 LINK: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=87763:40559
  # PRD 来源: Story E5-1

@ui @function @smoke
场景: TRACKER-016 - 全屏汇报展示清晰的 3 层结构
  假如 触发了全屏汇报
  当 用户查看 "Onboarding/Welcome" 页面
  那么 顶部应该显示"ed: by edgen"logo
  而且 应该显示灰色的"Hi, {name}"问候语
  而且 应该显示核心标题"Ed handled N items in your absence."
  而且 应该显示固定的品牌副段文案
  而且 底部应该显示全宽的深绿色"Click to view"按钮
  而且 页面进场时文案应当依次错峰滑入，且 0-N 计数器应有滚动动画并在结束时平滑渐变为橙色
  而且 底部按钮应当带有向上淡入的动画效果
  而且 问候语中的用户名如果超过 240px 宽度应该截断显示省略号
  # 设计参考 LINK: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=87763:40559
  # PRD 来源: Story E5-2

@ui @function @edge-case
场景: TRACKER-017 - 全屏汇报大标题按倾向随机展示候选文案
  假如 触发了全屏汇报
  当 summary_tone 为 positive 时
  那么 应该从正向 6 条候选中随机选择 1 条作为大标题
  当 summary_tone 为 negative 时
  那么 应该从负向 6 条候选中随机选择 1 条作为大标题
  # 设计参考 LINK: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=87763:40559
  # PRD 来源: Story E5-3

@ui @function @smoke
场景: TRACKER-018 - 点击 Click to view 进 Tracker Tab 主屏
  假如 用户正在查看全屏汇报
  当 用户点击"Click to view"按钮或屏幕任意位置
  那么 应该进入 Tracker Tab 主屏 "/trackers"
  当 用户下滑关闭 "Onboarding/Welcome" 页面时
  那么 应该停留在当前 app 默认入口位置
  # 设计参考 LINK: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=87763:40559
  # PRD 来源: Story E5-4

@ui @function @smoke
场景: TRACKER-019 - 首次进入 Tracker Tab 时引导授权 Push
  假如 用户首次进入 Tracker Tab 且尚未授权 Push
  当 页面加载时
  那么 应该展示一次前置教育弹窗
  而且 应该包含"开启 Push"相关的占位文案
  当 用户点击同意
  那么 应该触发系统授权弹窗
  当 用户点击"Don't show again"
  那么 不应该再弹出该前置教育
  # PRD 来源: Story E6-1

@ui @function @smoke
场景: TRACKER-020 - P0 紧急 Signal 单条推送并支持定位
  假如 用户已授权 Push
  而且 发生 P0 紧急 Signal 事件
  当 系统发送推送通知时
  那么 应该以单条形式发送而不进行聚合
  而且 Title 应该包含具体资产名和方向动词，但不放具体数字
  而且 Body 应该包含影响数字和行动召唤
  当 用户点击该 Push
  那么 应该跳转至详情页并滚动定位到该 Signal Card
  # PRD 来源: Story E6-2

@ui @function @smoke
场景: TRACKER-021 - P1 同任务多条 Signal 聚合为 1 条 Push
  假如 同一个任务在 24 小时内产生多条 P1 Signal
  当 系统发送推送通知时
  那么 应该将这些 Signal 合并为 1 条 Push
  而且 Body 应该说明不同类别的信号变化
  当 用户点击该聚合 Push
  那么 应该跳转至任务详情页但不作滚动定位
  # PRD 来源: Story E6-3

@ui @function @edge-case
场景: TRACKER-022 - 划走 Push 降权及静默时段规则
  假如 用户收到 Push
  当 用户划走 Push 未进入 App 时
  那么 后端应记录为弱负信号以降低同类触发权重
  当 当前时间处于用户时区的 10pm–9am 静默时段
  那么 系统不应该推送通知但允许将 P0 写入站内铃铛
  # PRD 来源: Story E6-4

@ui @function @smoke
场景: TRACKER-023 - 跨端多渠道阅读后全渠道同步为已读
  假如 用户同时使用 iOS App 和 Web 端
  当 用户在 Tracker 详情页的 Signal Card 曝光超过 2 秒，或在 Chat 引用卡中曝光，或点击了对应 Push
  那么 该 Signal 应该被标记为已读
  而且 主屏列表、任务详情页、Chat 和 Push 角标应该同步更新已读状态
  # PRD 来源: Story E7-1

@ui @function @edge-case
场景: TRACKER-024 - 多端同时操作和离线已读的服务端冲突处理
  假如 用户在端 A 和端 B 同时标读同一 Signal
  当 同步至服务端时
  那么 应该按服务端的最后写入时间为准
  假如 端 A 离线时标读 Signal
  当 端 A 上线后批量提交事件
  那么 服务端应该按本地时间戳排序并合并状态
  # PRD 来源: Story E7-2
