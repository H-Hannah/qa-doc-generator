# language: zh-CN
Feature: Invest US1 - 在 Moves 看 Ed 的投资信号并决定下一步

  Background:
    假如 用户已登录 Edgen App
    而且 Moves 页面不展示连接外部资产卡

  @ui @function
  场景: AC-001 - 无 tracker 仅展示推荐栏
    假如 用户没有任何 tracker
    当 用户点底部 Tab "Invest" 进入 Moves 子 tab
    而且 用户查看页面主体区域
    那么 仅展示推荐栏,含 4 项: "做投资体检" / "创建 goal" / "顾问方案复核" / "创建 tracker"
    而且 不展示 "今日待汇报" 模块
    而且 不展示信号卡片流
    而且 不展示连接外部资产卡
    # PRD 来源: Story 1 AC-001

  @ui @function
  场景: AC-002 - 有 tracker 且当天有待汇报 signal 展示精简卡
    假如 用户已有至少一个 tracker
    而且 当天存在用户设了汇报时点且当天到期的 signal
    当 用户进入 Moves 子 tab
    而且 用户查看顶部 "今日待汇报" 模块
    那么 顶部展示 "今日待汇报" 模块
    而且 每条待汇报项为精简卡,只显示来自的 tracker 名与该 signal 标题
    而且 精简卡不含 viz 图,Ed 解读,Toward 行,"Talk to Ed about this" 按钮
    # PRD 来源: Story 1 AC-002

  @ui @function
  场景: AC-002 - 有 tracker 且当天无待汇报 signal 模块不渲染
    假如 用户已有至少一个 tracker
    而且 当天没有任何待汇报 signal
    当 用户进入 Moves 子 tab
    而且 用户查看页面顶部区域
    那么 "今日待汇报" 模块整块不渲染
    而且 页面无 "今日待汇报" 标题,无占位,无空态文案
    而且 页面直接从信号卡片流开始展示
    # PRD 来源: Story 1 AC-002

  @ui @function
  场景: AC-002 - 信号卡片流近 3 天窗且与今日待汇报去重
    假如 用户已有至少一个 tracker
    而且 存在近 3 天内产生的 signal
    而且 部分 signal 已出现在 "今日待汇报"
    当 用户进入 Moves 子 tab
    而且 用户对比 "今日待汇报" 与下方信号卡片流
    那么 中间展示信号卡片流
    而且 信号卡片流只展示近 3 天内产生的 signal
    而且 已在 "今日待汇报" 出现的 signal 不在信号卡片流重复展示
    # PRD 来源: Story 1 AC-002

  @ui @function
  场景: AC-002 - 有 tracker 不展示推荐栏
    假如 用户已有至少一个 tracker
    当 用户进入 Moves 子 tab
    而且 用户查看页面是否出现推荐栏
    那么 不展示推荐栏
    # PRD 来源: Story 1 AC-002

  @ui @function
  场景: AC-003 - 点击信号卡卡体进入 tracker 详情页并置顶
    假如 用户已有至少一个 tracker
    而且 "今日待汇报" 或信号卡流中存在至少一条信号卡
    当 用户点击某条信号卡卡体
    那么 进入该信号关联的 tracker 详情页
    而且 被点击的这条信号卡以展开态置于该 tracker 详情页所有信号卡的最顶部
    # PRD 来源: Story 1 AC-003

  @ui @function
  场景: AC-004 - 点击 Talk to Ed about this 跳转 Chat
    假如 用户已有至少一个 tracker
    而且 信号卡片流中存在至少一条完整信号卡
    当 用户点击某条信号卡上的 "Talk to Ed about this"
    那么 跳转到 Chat
    而且 Chat 携带该信号上下文
    # PRD 来源: Story 1 AC-004

  @ui @function
  场景: AC-005 - 点推荐栏体检项跳转 Chat
    假如 用户没有任何 tracker
    而且 用户处于 Moves 推荐栏页
    当 用户点击推荐栏中 "做投资体检"
    那么 跳转到 Chat
    而且 Chat 携带对应预填意图
    # PRD 来源: Story 1 AC-005

  @ui @function
  场景: AC-005 - 点创建 tracker 跳转 Chat 并展示 No Trackers 推荐
    假如 用户没有任何 tracker
    而且 用户处于 Moves 推荐栏页
    当 用户点击推荐栏中 "创建 tracker"
    那么 跳转到 Chat
    而且 Chat 内展示 1-3 条推荐 tracker
    而且 Chat 内展示 "Tell Ed what to watch"
    # PRD 来源: Story 1 AC-005

  @ui @function
  场景: AC-006 - 信号区加载失败显示 inline 错误卡
    假如 用户已有至少一个 tracker
    而且 "今日待汇报" 或信号卡流接口返回失败
    当 用户进入 Moves 子 tab
    而且 用户观察信号区展示
    那么 对应信号区显示 inline 错误卡
    而且 显示 "Retry" 重试控件
    而且 不展示空的信号卡骨架冒充数据
    当 用户点击 "Retry"
    那么 重新拉取信号区数据
    # PRD 来源: Story 1 AC-006
