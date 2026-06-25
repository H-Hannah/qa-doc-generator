# language: zh-CN
功能: Plan Activity Calendar 与异常场景

  背景:
    假如 用户已使用有效账号登录 Edgen
    而且 用户已付费
    而且 用户进入 Plan Activity

  @ui @function
  场景: AC-020 - Calendar 默认展示今天所在自然周和事件列表
    假如 当前自然周存在 schedule 或 chat_trigger 事件
    当 用户进入 Plan Activity 并查看 Calendar
    那么 默认应展示今天所在自然周 Sun-Sat
    而且 今天应高亮选中
    而且 有事件日期应展示 dot
    而且 事件应按 event_date 正序展示
    # PRD 来源: Story 2 AC-020

  @ui @function
  场景: AC-021 - C 类 schedule 点击 I've completed 后保留为已完成态
    假如 Calendar 中存在 C 类 schedule 事件
    当 用户点击 "I've completed"
    那么 事件应转为已完成态
    而且 事件应保留在当周列表
    # PRD 来源: Story 2 AC-021

  @ui @function
  场景: AC-022 - Calendar 所有事件卡均去除 Dismiss 逻辑
    假如 Calendar 中存在 C 类 schedule 或 D 类 chat_trigger 事件
    当 用户查看 Calendar 事件卡并连续处理多个事件
    那么 所有日历事件卡均不应展示 Dismiss 或 Not now
    而且 处理事件不应记录 dismiss_streak
    而且 不应触发连续 3 次 Dismiss 反馈弹窗
    # PRD 来源: Story 2 AC-022

  @ui @function
  场景: AC-023 - D 类 goal review 仅展示 Review 且无 Monthly review pill
    假如 Calendar 中存在 D 类 chat_trigger goal review
    当 用户查看 D 类事件卡
    那么 仅应展示 "Review" 动作
    而且 不应展示 Dismiss
    而且 不应展示 "Monthly review" pill
    # PRD 来源: Story 2 AC-023

  @ui @function
  场景: AC-024 - 点击 D 类 Review 后进入 Chat goal review
    假如 Calendar 中存在 D 类 chat_trigger goal review
    当 用户点击 "Review"
    那么 应跳转 Chat
    而且 应进入 goal review 收集链路
    # PRD 来源: Story 2 AC-024

  @ui @function
  场景: AC-025 - Calendar 前后 4 周范围内切换自然周
    假如 用户位于 Calendar 本自然周
    而且 前后 4 周范围内均有数据
    当 用户连续点击下一周和上一周切换按钮
    那么 日期条与事件列表应整体切换到目标自然周
    而且 前后第 4 周边界时对应按钮应 disabled
    # PRD 来源: Story 2 AC-025

  @ui @function
  场景: AC-026 - 点击日期条某日只滑动定位不筛选
    假如 当前自然周多日均有事件
    当 用户点击日期条中的某一日
    那么 内容区应滑动到该日事件位置
    而且 其他日期事件仍应可见
    # PRD 来源: Story 2 AC-026

  @ui @function
  场景: AC-027 - 当前自然周无事件时展示 Calendar 空态
    假如 当前自然周无任何事件
    当 用户进入 Plan Activity 并查看 Calendar
    那么 应展示 "No Data Yet" 或 "All clear this week"
    而且 应保留区段头部与周切换能力
    # PRD 来源: Story 2 AC-027

  @ui @function
  场景: AC-028 - Banner 或 Calendar 接口失败时只影响失败区段
    假如 Banner 或 Calendar 任一区段接口超时 3s 或返回错误
    而且 另一区段接口正常
    当 用户进入 Plan Activity
    那么 失败区段应展示 "Couldn't load. Tap to retry."
    而且 另一区段应正常展示且不受影响
    # PRD 来源: Story 2 AC-028

  @ui @function @frontend
  场景: AC-032 - Calendar 不同类型卡片均不展示 Dismiss
    假如 Calendar 同时存在 schedule 与 goal review 卡片
    当 用户查看每张 Calendar 卡片动作区
    那么 schedule 卡片应仅展示 I've completed 相关动作
    而且 goal review 卡片应仅展示 "Review"
    而且 任一卡片均不应展示 Dismiss 或 Not now
    # PRD 来源: Story 2 AC-032

  @ui @function @frontend
  场景: AC-033 - 连续处理 Activity 卡片不弹反馈弹窗
    假如 Activity 中存在多张 Banner 与 Calendar 卡片
    当 用户连续执行左下角交互,右下角 Got it,I've completed 或 Review
    那么 页面不应弹出 ov-pm-feedback
    而且 页面不应出现反馈弹窗入口
    # PRD 来源: Story 2 AC-033
