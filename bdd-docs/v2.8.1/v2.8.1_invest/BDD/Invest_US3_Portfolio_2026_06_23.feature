# language: zh-CN
Feature: Invest US3 - 在 Portfolio 查看投资组合

  Background:
    假如 用户已登录 Edgen App

  @ui @function
  场景: AC-001 - 未连接投资账户展示 ghost 引导
    假如 用户未连接任何投资账户
    当 用户点底部 Tab "Invest" 进入 Portfolio 子 tab
    而且 用户查看页面主体
    那么 展示 ghost card 及连接账户引导
    而且 可见 "Connect another brokerage"
    而且 可见 "Upload holdings — screenshot or files"
    而且 不展示冒充真实数据的空骨架
    # PRD 来源: Story 3 AC-001

  @ui @function
  场景: AC-002 - 已连接默认展示 All 汇总看板
    假如 用户已连接至少一个投资账户
    当 用户进入 Portfolio 子 tab
    而且 用户查看账户切换器默认选中项及看板口径
    那么 默认展示 "全部账户(All)" 汇总看板
    而且 顶部账户切换器默认选中 "All"
    而且 看板展示总价值,历史记录图,资产 donut,持仓表
    # PRD 来源: Story 3 AC-002

  @ui @function
  场景: AC-003 - 切换到单个投资账户看板
    假如 用户已连接多个投资类账户
    当 用户进入 Portfolio 子 tab
    而且 用户在账户切换器选择某个投资账户 chip
    那么 看板刷新为该单账户口径的数据
    而且 账户切换器只列出投资类账户 chip
    # PRD 来源: Story 3 AC-003

  @ui @function
  场景: AC-003 - 切换器不列非投资类账户
    假如 用户同时存在投资类账户与非投资类账户
    当 用户进入 Portfolio 子 tab
    而且 用户打开账户切换器查看可选账户列表
    那么 切换器只列投资类账户
    而且 不列现金,债务,退休等非投资账户
    # PRD 来源: Story 3 AC-003

  @ui @function
  场景: AC-004 - 切回全部账户汇总口径
    假如 用户已连接投资账户
    而且 用户当前在 Portfolio 单账户看板
    当 用户在账户切换器选择 "All"
    那么 看板刷新为全部投资账户的总体汇总口径
    # PRD 来源: Story 3 AC-004

  @ui @function
  场景: AC-005 - 账户管理 sheet 两个录入入口
    假如 用户已连接投资账户
    而且 用户在 Portfolio 已连接看板
    当 用户点击顶栏 "管理" 进入账户管理 sheet
    那么 可查看已连接投资账户
    而且 可见 "Connect another brokerage"
    而且 可见 "Upload holdings — screenshot or files"
    # PRD 来源: Story 3 AC-005

  @ui @function
  场景: AC-006 - 看板数据加载失败
    假如 用户已连接投资账户
    而且 看板数据拉取失败
    当 用户进入 Portfolio 已连接看板
    那么 看板区显示 inline 错误卡
    而且 显示 "Retry" 重试控件
    当 用户点击 "Retry"
    那么 重新拉取看板数据
    # PRD 来源: Story 3 AC-006

  @ui @function
  场景: AC-007 - Portfolio Summary 未 tracker 过展示 Tracker portfolio summary
    假如 用户已连接投资账户
    而且 用户未 tracker 过 portfolio summary
    当 用户在 Portfolio 已连接看板点击 "Portfolio Summary" 卡
    而且 用户进入 summary 页查看底部按钮
    那么 展示 portfolio summary 内容
    而且 底部展示 "Tracker portfolio summary"
    # PRD 来源: Story 3 AC-007

  @ui @function
  场景: AC-007 - Portfolio Summary 已 tracker 过展示 Chat with Ed
    假如 用户已连接投资账户
    而且 用户已 tracker 过 portfolio summary
    当 用户在 Portfolio 已连接看板点击 "Portfolio Summary" 卡
    而且 用户进入 summary 页查看底部按钮
    那么 展示 portfolio summary 内容
    而且 底部展示 "Chat with Ed"
    # PRD 来源: Story 3 AC-007

  @ui @function
  场景: AC-008 - Portfolio Check 进入 Chat 体检发问
    假如 用户已连接投资账户
    当 用户在 Portfolio 已连接看板点击 "Portfolio Check" 卡
    那么 进入 Chat
    而且 Ed 发起 invest 方向的体检发问
    # PRD 来源: Story 3 AC-008

  @ui @function
  场景: AC-009 - ghost 态上传 holdings 经 Chat 录入
    假如 用户未连接任何投资账户
    而且 用户处于 Portfolio ghost 态
    当 用户点击 "Upload holdings — screenshot or files"
    那么 进入 Chat
    而且 Ed 询问上传方式
    而且 用户上传后 Ed 在 Chat 内收集并识别资产内容
    # PRD 来源: Story 3 AC-009

  @ui @function
  场景: AC-009 - 账户管理 sheet 上传 holdings 经 Chat 录入
    假如 用户已连接投资账户
    而且 用户已打开账户管理 sheet
    当 用户在 sheet 中点击 "Upload holdings — screenshot or files"
    那么 进入 Chat
    而且 Ed 询问上传方式
    而且 用户上传后 Ed 在 Chat 内收集并识别资产内容
    # PRD 来源: Story 3 AC-009
