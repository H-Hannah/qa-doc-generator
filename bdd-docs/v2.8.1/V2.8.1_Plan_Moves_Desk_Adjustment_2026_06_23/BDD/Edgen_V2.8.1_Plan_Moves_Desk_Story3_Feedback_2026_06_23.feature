# language: zh-CN
功能: 连续 Dismiss 反馈弹窗

  背景:
    假如 用户已使用有效账号登录 Edgen
    而且 用户已付费
    而且 用户进入 Plan Activity

  @ui @function
  场景: AC-029 - 连续 Dismiss 三次触发 ov-pm-feedback 并归零
    假如 dismiss_streak=0
    而且 页面存在可 Dismiss 的 A,B,C 类卡片
    当 用户连续对 A,B,C 类执行 Dismiss 直到 streak 达到 3
    那么 应弹出 "ov-pm-feedback"
    而且 弹窗显示即 dismiss_streak 应归 0
    # PRD 来源: Story 3 AC-029

  @ui @function
  场景: AC-030 - 执行非 Dismiss 动作会重置 streak 且不弹窗
    假如 dismiss_streak 未达到 3
    当 用户执行 Set goal,Got it,I've completed,Review 任一动作
    那么 dismiss_streak 应归 0
    而且 不应弹出反馈弹窗
    # PRD 来源: Story 3 AC-030

  @ui @function
  场景: AC-031 - 反馈弹窗展示 PRD 目标标题与 CTA
    假如 "ov-pm-feedback" 已弹出
    当 用户查看反馈弹窗内容
    那么 应展示标题 "Want to take another look with Ed?"
    而且 主 CTA 应展示 "Talk it through with Ed →"
    # PRD 来源: Story 3 AC-031

  @ui @function
  场景: AC-032 - 点击反馈弹窗 CTA 跳转 Chat 并生成预填气泡
    假如 "ov-pm-feedback" 已弹出
    当 用户点击 "Talk it through with Ed →"
    那么 弹窗应关闭
    而且 应跳转 Chat
    而且 Chat 应自动生成用户预填气泡 "I've been skipping a few of these lately. Can we go over my goals and todos?"
    # PRD 来源: Story 3 AC-032

  @ui @function
  场景: AC-033 - 关闭反馈弹窗不跳转 Chat 且不提交反馈
    假如 "ov-pm-feedback" 已弹出
    当 用户点击关闭按钮
    那么 弹窗应关闭
    而且 不应跳转 Chat
    而且 不应提交反馈
    # PRD 来源: Story 3 AC-033
