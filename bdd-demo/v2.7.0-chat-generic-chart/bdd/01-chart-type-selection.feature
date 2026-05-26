# language: zh-CN
@REQ-V2.7.0-CHAT-01 @chart-selection @App
Feature: Chat 回答内通用图表选型
  作为 Chat 用户
  我希望 AI 根据问题语义插入正确的通用图表
  以便更快理解趋势、结构或对比关系

  背景:
    Given 用户已登录并进入 Chat 页面
    And 测试环境可 Mock 图表 schema 响应

  @line-trend @P0
  Scenario: 询问单指标连续趋势时展示折线图
    When 用户在 "[data-testid=chat-input]" 输入 "过去4年ROTCE是怎么变化的？"
    And 用户点击 "[data-testid=chat-send-btn]"
    Then "[data-testid=chat-answer-text]" 应包含趋势方向的文字解释
    And 回答中应出现 1 个 "[data-testid=chat-chart-block]" 且 data-chart-type 为 "line"
    And "[data-testid=chat-chart-line-series]" 应可见
    And 折线图数据点数量应在 3 到 8 之间

  @vertical-bar-quarters @P0
  Scenario: 询问单指标离散分期时展示纵向柱状图
    When 用户提问 "过去四个季度营收分别是多少？"
    Then 回答中应出现 data-chart-type 为 "vertical-bar" 的图表块
    And "[data-testid=chat-chart-vbar-bar]" 数量应大于等于 3 且小于等于 8
    And 柱顶 "[data-testid=chat-chart-vbar-value-label]" 应展示数值

  @grouped-comparison @P0
  Scenario: 询问双序列对比时展示分组对比柱状图
    When 用户提问 "预期EPS和实际EPS差距大吗？"
    Then 回答中应出现 data-chart-type 为 "grouped-bar" 的图表块
    And "[data-testid=chat-chart-grouped-legend]" 应可见
    And "[data-testid=chat-chart-grouped-group]" 数量应在 2 到 6 之间

  @horizontal-mix-structure @P1
  Scenario: 询问同时间点结构排序时展示横向结构对比柱状图
    When 用户提问 "英伟达收入主要来自哪些业务？"
    Then 回答中应出现 data-chart-type 为 "horizontal-mix" 的图表块
    And "[data-testid=chat-chart-hmix-row]" 应按占比从高到低排列
    And 类别数量应在 3 到 8 之间

  @donut-composition @P1
  Scenario: 询问整体构成时展示环形结构图
    When 用户提问 "这家公司收入整体是怎么分布的？"
    Then 回答中应出现 data-chart-type 为 "donut" 的图表块
    And "[data-testid=chat-chart-donut-segment]" 或 "[data-testid=chat-chart-donut-legend]" 应展示类别与占比
    And 扇区/类别数量应小于等于 6

  @no-chart-single-fact @P1
  Scenario Outline: 不满足出图条件时不展示通用图表
    When 用户提问 "<question>"
    Then 回答中不应出现 "[data-testid=chat-chart-block]"
    And "[data-testid=chat-answer-text]" 应给出文字或数字结论

    Examples:
      | question              |
      | 这一季营收是多少        |
      | 今天天气怎么样          |

  @no-chart-insufficient-points @P1
  Scenario: 数据点不足 3 个时不展示折线或柱状通用图
    Given Mock 返回仅 2 个数据点的趋势 schema
    When 用户提问 "过去两年利润率变化？"
    Then 回答中不应出现 "[data-testid=chat-chart-block]"
    And 应保留纯文本解释

  @prefer-business-component @P1
  Scenario: 已有更合适业务组件时不使用通用图表
    Given 问题语义命中财报历史收益表单组件
    When 用户提问需要查具体历史财报记录的问题
    Then 回答中不应出现通用图表 data-chart-type
    And 应展示业务组件而非 "[data-testid=chat-chart-block]"
