# language: zh-CN
功能: Plan Activity Banner 与 Calendar 第二组场景

  背景:
    假如 用户已使用有效账号登录 Edgen
    而且 用户已付费
    而且 用户进入 Plan Activity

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
