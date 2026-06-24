# language: zh-CN
功能: Plan Activity Banner 与 Calendar 第一组场景

  背景:
    假如 用户已使用有效账号登录 Edgen
    而且 用户已付费
    而且 用户进入 Plan tab

  @ui @function
  场景: AC-010 - Plan 子 tab 展示 Activity 与 Check-ups
    当 用户查看 Plan 子 tab
    那么 第一子 tab 应展示 "Activity"
    而且 第二子 tab 应展示 "Check-ups"
    而且 不应展示旧名 Next Step,For you,Moves,Diagnosis
    # PRD 来源: Story 2 AC-010

  @ui @function
  场景: AC-011 - Banner 候选卡超过 5 张时最多展示 5 张
    假如 Banner 候选卡超过 5 张
    当 用户进入 Plan Activity 并查看 Banner
    那么 Banner 最多应展示 5 张卡
    而且 应展示 "Ed flagged for you"
    而且 应展示计数 "M / 5"
    # PRD 来源: Story 2 AC-011

  @ui @function
  场景: AC-012 - Banner 中 A 类优先且 B 类按时间倒序补位
    假如 Banner 同时存在 A 类 goal_todo 和 B 类 tracker_event
    当 用户查看 Banner 卡片顺序
    那么 A 类未激活 goal todo 应优先展示
    而且 剩余槽位应由过去 7 天 B 类 event tracker 信号按 event_time 倒序补位
    # PRD 来源: Story 2 AC-012

  @ui @function
  场景: AC-013 - Banner 候选卡少于 5 张时按实际数量展示
    假如 Banner 候选卡少于 5 张
    当 用户进入 Plan Activity 并查看 Banner
    那么 Banner 应按实际数量展示
    而且 不应补空卡或占位卡
    # PRD 来源: Story 2 AC-013

  @ui @function
  场景: AC-014 - A 类 goal_todo 展示 Set goal 与 Dismiss 语义次动作
    假如 Banner 中存在 A 类 goal_todo
    当 用户查看 A 类 Banner 卡片
    那么 主动作应展示 "Set goal"
    而且 次动作应按 Dismiss 语义展示为 "Dismiss" 或待定文案 "Not now"
    # PRD 来源: Story 2 AC-014

  @ui @function
  场景: AC-015 - A 类 Set goal 成功后卡片移除并补位
    假如 Banner 中存在 A 类 goal_todo
    当 用户点击 A 类卡片 "Set goal"
    而且 用户完成 Chat goal flow 立 Goal + Tracker
    那么 该卡应从 Banner 移除
    而且 后续优先级卡应补位
    # PRD 来源: Story 2 AC-015

  @ui @function
  场景: AC-016 - B 类 tracker_event 展示 Got it 与 tracker subtitle
    假如 Banner 中存在 B 类 tracker_event
    当 用户查看 B 类 Banner 卡片
    那么 主动作应展示 "Got it"
    而且 卡片应展示 tracker 相关 subtitle
    # PRD 来源: Story 2 AC-016

  @ui @function
  场景: AC-017 - 点击 B 类 Got it 后卡片转已完成态并保留
    假如 Banner 中存在 B 类 tracker_event
    当 用户点击 B 类卡片 "Got it"
    那么 卡片应转为已完成态并保留展示
    而且 卡片仍应占 Banner 槽位
    # PRD 来源: Story 2 AC-017

  @ui @function
  场景: AC-018 - 点击 Banner Dismiss 或 Not now 后永久移除并计入 streak
    假如 Banner 中存在 A 类或 B 类卡片
    当 用户点击卡片 Dismiss 或 Not now
    那么 卡片应永久移除
    而且 后续优先级卡应补位
    而且 dismiss_streak 应加 1
    # PRD 来源: Story 2 AC-018

  @ui @function
  场景: AC-019 - Banner 无候选内容时展示 More ways to plan
    假如 Banner 无 A 类未激活 todo
    而且 Banner 无过去 7 天 B 类 event 信号
    当 用户进入 Plan Activity 并查看 Banner 区
    那么 Banner 区应展示 More ways to plan
    而且 应展示 "Choose a checkup" 入口
    而且 应展示 "Start chat" 入口
    # PRD 来源: Story 2 AC-019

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
  场景: AC-022 - C 类 schedule 点击 Dismiss 或 Not now 后移除
    假如 Calendar 中存在 C 类 schedule 事件
    当 用户点击 Dismiss 或 Not now
    那么 该事件应从当周列表移除
    而且 dismiss_streak 应加 1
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
