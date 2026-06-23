Feature: US3 在 Portfolio 查看投资组合
  作为 Invest 用户
  我想要在 Portfolio 看清我投资账户的净值、配置与持仓，并能按账户切着看
  以便于我能静静看清投资全貌、也能单看某个账户

  Background:
    Given 用户已登录 Edgen App
    And 用户进入了 Invest 的 Portfolio 子 tab

  @ui @function
  Scenario: AC-001 - 未连接投资账户时展示 ghost card 引导
    Given 用户未连接任何投资账户
    When 用户查看 Portfolio 页面
    Then 页面展示 ghost card 占位预览
    And 页面展示连接引导文案 "Link your first account"
    And 页面展示 "Account" 按钮与 "upload a screenshot >" 链接
    But 不展示冒充数据的空骨架
    # PRD 来源: Story 1 AC-001

  @ui @function
  Scenario: AC-002 - 已连接账户时默认展示全部账户汇总看板
    Given 用户已连接至少一个投资账户
    When 用户查看 Portfolio 页面
    Then 页面默认展示 "全部账户(All)" 汇总看板
    And 顶部账户切换器默认选中 "All"
    And 页面展示 "Portfolio Summary" 和 "What happened today?" 入口卡
    # PRD 来源: Story 1 AC-002

  @ui @function
  Scenario: AC-003 - 切换到单个账户看板
    Given 用户在已连接的 Portfolio 页面
    And 当前展示 "全部账户(All)" 汇总看板
    When 用户在顶部账户切换器点击某个具体投资账户
    Then 看板刷新为该单账户口径的净值、配置与持仓数据
    # PRD 来源: Story 1 AC-003

  @ui @function
  Scenario: AC-003 - 账户切换器仅展示投资类账户
    Given 用户在已连接的 Portfolio 页面
    When 用户点击账户切换器展开列表
    Then 列表仅展示投资类账户
    But 不展示现金、债务、退休等非投资账户
    # PRD 来源: Story 1 AC-003

  @ui @function
  Scenario: AC-004 - 从单账户切回全部账户
    Given 用户在已连接的 Portfolio 页面
    And 当前展示单账户看板
    When 用户在账户切换器点击 "All"
    Then 看板刷新回全部投资账户的总体口径
    # PRD 来源: Story 1 AC-004

  @ui @function
  Scenario: AC-005 - 打开账户管理面板
    Given 用户在 Portfolio 页面
    When 用户点击账户管理入口
    Then 弹出 "Your portfolio accounts" 面板
    And 列表展示已连接的投资账户
    And 底部展示 "Connect another brokerage" 和 "Upload holdings screenshot or CSV" 按钮
    # PRD 来源: Story 1 AC-005

  @ui @function
  Scenario: AC-005 - 通过上传截图方式连接账户
    Given 用户在 "Your portfolio accounts" 面板
    When 用户点击 "Upload holdings screenshot or CSV" 按钮
    Then 进入 "Upload Image" 页面
    And 页面提示 "Upload image to identify your assets (Maximum 5 images)"
    And 底部展示 "Analyze Image" 按钮
    # PRD 来源: Story 1 AC-005

  @ui @function
  Scenario: AC-006 - 看板数据加载失败时降级展示
    Given 用户在 Portfolio 页面
    When 看板数据拉取失败
    Then 对应区域显示 inline 错误卡
    And 提供 "Retry" 重试控件
    # PRD 来源: Story 1 AC-006

  @ui @function
  Scenario: AC-007 - 未 tracker 过 summary 时查看 Portfolio Summary
    Given 用户在已连接的 Portfolio 页面
    And 用户未 tracker 过 portfolio summary
    When 用户点击顶部 "Portfolio Summary" 卡
    Then 展示 portfolio summary 内容
    And 底部展示 "Track this portfolio" 按钮
    # PRD 来源: Story 1 AC-007

  @ui @function
  Scenario: AC-007 - 已 tracker 过 summary 时查看 Portfolio Summary
    Given 用户在已连接的 Portfolio 页面
    And 用户已 tracker 过 portfolio summary
    When 用户点击顶部 "Portfolio Summary" 卡
    Then 展示 portfolio summary 内容
    And 底部展示 "Ask" 按钮
    # PRD 来源: Story 1 AC-007

  @ui @function
  Scenario: AC-008 - 点击 What happened today 进入体检
    Given 用户在已连接的 Portfolio 页面
    When 用户点击顶部 "What happened today?" 卡
    Then 页面跳转进入 Chat
    And 自动带入 invest 方向的体检发问意图
    # PRD 来源: Story 1 AC-008
