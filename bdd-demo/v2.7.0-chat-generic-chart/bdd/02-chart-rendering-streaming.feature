# language: zh-CN
@REQ-V2.7.0-CHAT-02 @chart-rendering @App
Feature: 通用图表渲染与流式加载
  作为 Chat 用户
  我希望文本先流出、图表异步补入且失败时不打断阅读
  以便流式回答体验顺畅

  背景:
    Given 用户已登录 Chat
    And 问题将触发通用图表 schema

  @stream-text-first @P0
  Scenario: 文本优先流式输出，图表异步加载
    When 用户提问触发折线图的问题
    Then "[data-testid=chat-answer-text]" 应率先出现并持续流式更新
    And 在图表就绪前应可见 "[data-testid=chat-chart-loading]"
    And 图表加载完成后 "[data-testid=chat-chart-loading]" 应不可见
    And "[data-testid=chat-chart-block]" 应出现在对应结论段落之后
    And 文本流式输出不应被图表加载阻塞

  @chart-load-failure @P0
  Scenario: 图表接口失败时静默降级保留文本
    Given Mock 图表渲染接口返回失败或超时
    When 用户提问触发图表的问题
    Then "[data-testid=chat-answer-text]" 应完整保留
    And 不应出现阻断会话的错误 Toast
    And "[data-testid=chat-chart-error-fallback]" 不应占据大块错误 UI
    And 回答主语义不受图表失败影响

  @density-weak-rule @P1
  Scenario: 多指标长问题优先保留一个核心图表
    When 用户提问同时涉及趋势与结构的长问题
    Then 同一条回答中 "[data-testid=chat-chart-block]" 数量应小于等于 1
    And 图表应紧跟最能支撑结论的段落而非全部堆在末尾

  @insert-after-conclusion @P1
  Scenario: 图表跟随语义插入而非固定末尾堆叠
    When 用户提问触发结构图的问题
    Then "[data-testid=chat-chart-block]" 应位于解释结构/占比的文字段落之后
    And 不应在无关开场白之前出现图表

  @safe-area-theme @P1
  Scenario: 图表在安全区与深浅色主题下可读
    Given 设备为 iOS 灵动岛或 Android 长屏
    When 用户触发任意通用图表
    Then "[data-testid=chat-chart-canvas]" 不应被状态栏或底部安全区遮挡
    When 用户切换系统深色模式
    Then 图表线条、文字、背景在深浅色下均应可读
