# language: zh-CN
Feature: Invest US2 - 在 Opportunity 浏览官方策略

  Background:
    假如 用户已登录 Edgen App
    而且 用户已进入 Invest Opportunity 子 tab

  @ui @function
  场景: AC-001 - 浏览 4 个官方策略模块
    当 用户查看策略模块列表
    那么 页面展示 "Alpha Pick" 模块
    而且 页面展示 "IPO" 模块
    而且 页面展示 "Earnings Play" 模块
    而且 页面展示 "大佬持仓" 模块
    而且 各模块卡含签名 hero,指标,资产 tease
    而且 未付费部分名单可见加锁与 "See all N names"
    # PRD 来源: Story 2 AC-001

  @ui @function
  场景: AC-001 - 同页 4 模块并存且互不串型
    假如 Opportunity 首页同时加载 4 个策略模块数据
    当 用户在同一页面依次查看 4 个模块卡
    那么 4 个模块在同一页并存且可区分
    而且 各模块展示各自策略类型对应的 hero,指标与 tease 内容
    # PRD 来源: Story 2 AC-001

  @ui @function
  场景: AC-002 - Alpha Pick 列表页只浏览
    当 用户点击 "Alpha Pick" 模块
    而且 用户进入列表页后查看操作入口
    那么 进入 Alpha Pick 列表页
    而且 可浏览该列表
    而且 不提供 Track 入口
    而且 不提供问 Ed 入口
    # PRD 来源: Story 2 AC-002

  @ui @function
  场景: AC-002 - IPO 列表页只浏览
    当 用户点击 "IPO" 模块
    而且 用户进入列表页后查看操作入口
    那么 进入 IPO 列表页
    而且 可浏览该列表
    而且 不提供 Track 入口
    而且 不提供问 Ed 入口
    # PRD 来源: Story 2 AC-002

  @ui @function
  场景: AC-002 - Earnings Play 列表页只浏览
    当 用户点击 "Earnings Play" 模块
    而且 用户进入列表页后查看操作入口
    那么 进入 Earnings Play 列表页
    而且 可浏览该列表
    而且 不提供 Track 入口
    而且 不提供问 Ed 入口
    # PRD 来源: Story 2 AC-002

  @ui @function
  场景: AC-003 - 大佬持仓列表页 Track 大佬
    当 用户点击 "大佬持仓" 模块进入列表页
    而且 用户对某个大佬点击 Track
    那么 进入大佬持仓列表页
    而且 按 Brief 中 tracker 大佬逻辑创建追踪
    # PRD 来源: Story 2 AC-003

  @ui @function
  场景: AC-004 - 模块或列表加载失败
    假如 Opportunity 模块或列表数据拉取失败
    当 用户进入 Opportunity 子 tab
    那么 对应区域显示 inline 错误卡
    而且 显示 "Retry" 重试控件
    当 用户点击 "Retry"
    那么 重新拉取数据
    # PRD 来源: Story 2 AC-004
