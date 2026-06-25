# language: zh-CN
功能: Plan Activity Banner 交互场景

  背景:
    假如 用户已使用有效账号登录 Edgen
    而且 用户已付费
    而且 用户进入 Plan Activity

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
  场景: AC-014 - Banner 卡片左下角展示交互按钮且右下角展示 Got it
    假如 Banner 中存在需要用户交互动作的卡片
    当 用户查看 Banner 卡片底部按钮布局
    那么 左下角应展示交互动作按钮,例如 "Set Goal" 或 "Check with Ed"
    而且 右下角应展示 "Got it"
    而且 不应展示 Dismiss 或 Not now
    # PRD 来源: Story 2 AC-014

  @ui @function
  场景: AC-015 - 左下角交互完成返回后 Banner 卡片不消失
    假如 Banner 中存在带左下角交互按钮的卡片
    当 用户点击左下角交互按钮
    而且 用户完成对应 Chat,Goal,Ed 交互流程后返回 Activity
    那么 原 Banner 卡片应仍保留展示
    而且 卡片不应因交互完成自动消失
    # PRD 来源: Story 2 AC-015

  @ui @function
  场景: AC-016 - B 类 tracker_event 展示 Check with Ed 与 Got it
    假如 Banner 中存在 B 类 tracker_event
    当 用户查看 B 类 Banner 卡片
    那么 卡片应展示 tracker 相关 subtitle
    而且 左下角应展示 "Check with Ed" 等交互按钮
    而且 右下角应展示 "Got it"
    # PRD 来源: Story 2 AC-016

  @ui @function
  场景: AC-017 - 点击右下角 Got it 后 Banner 卡片永久消失
    假如 Banner 中存在任一可见卡片
    当 用户点击卡片右下角 "Got it"
    那么 当前卡片应永久消失
    而且 卡片不应保留为已完成态
    而且 后续优先级卡应按规则补位
    # PRD 来源: Story 2 AC-017

  @ui @function
  场景: AC-018 - Banner 不再展示 Dismiss 且不触发连续 Dismiss 反馈
    假如 Banner 中存在多张卡片
    当 用户连续点击左下角交互按钮或右下角 Got it 处理多张卡片
    那么 不应展示 Dismiss 或 Not now
    而且 不应记录 dismiss_streak
    而且 不应触发连续 3 次 Dismiss 反馈弹窗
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

  @ui @function @frontend
  场景: AC-029 - Banner 底部按钮左右分区展示
    假如 Banner 卡片已渲染
    当 用户查看卡片底部区域
    那么 左下角应展示交互按钮
    而且 右下角应展示 "Got it"
    而且 两个按钮不应互相遮挡卡片正文与 subtitle
    # PRD 来源: Story 2 AC-029

  @ui @function @frontend
  场景: AC-030 - Banner 左下角交互返回后保持原卡片
    假如 Banner 中存在带左下角交互按钮的卡片
    当 用户点击左下角交互按钮进入 Chat,Goal,Ed 流程
    而且 用户通过返回或流程完成回到 Activity
    那么 原卡片应仍保持在原 Banner 列表中
    而且 原卡片不应展示 completed 态
    # PRD 来源: Story 2 AC-030

  @ui @function @frontend
  场景: AC-031 - Got it 后当前页卡片消失且无空白占位
    假如 Banner 中存在至少 2 张卡片
    当 用户点击第一张卡片右下角 "Got it"
    那么 第一张卡片应立即从当前页面消失
    而且 下一张卡片应成为当前可见卡片
    而且 当前页不应出现空白占位
    # PRD 来源: Story 2 AC-031
