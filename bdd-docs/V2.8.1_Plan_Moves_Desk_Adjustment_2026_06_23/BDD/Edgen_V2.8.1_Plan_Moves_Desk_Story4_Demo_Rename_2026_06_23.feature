# language: zh-CN
功能: Activity Demo 锁定态与改名引用

  背景:
    假如 用户已使用有效账号登录 Edgen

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
