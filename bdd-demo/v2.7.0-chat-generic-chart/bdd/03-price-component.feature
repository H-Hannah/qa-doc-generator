# language: zh-CN
@REQ-V2.7.0-CHAT-03 @price-chart @App
Feature: Chat 内单资产价格走势图（复杂组件）
  作为 Chat 用户
  当我询问单一资产短期走势时
  我应看到单价格展示与可切换周期的走势图（非五类通用图表）

  背景:
    Given 用户已登录 Chat
    And 问题语义为单一明确资产走势

  @single-asset-price @P0
  Scenario: 询问单一资产行情时展示单价格走势图
    When 用户提问 "TSLA今天为什么跌？"
    Then 回答中应出现 "[data-testid=chat-price-block]"
    And 不应将此类问题渲染为通用图表 "[data-testid=chat-chart-block]"
    And "[data-testid=chat-price-main]" 应展示单一主价格
    And "[data-testid=chat-price-change]" 应展示涨跌幅信息
    And Figma 参考帧 84798:11774 — Crypto/港股仅显示一个主价格

  @price-range-candle-details @P1
  Scenario: 价格图支持周期切换、K 线与详情跳转
    Given 回答中已展示 "[data-testid=chat-price-block]"
    When 用户点击 "[data-testid=chat-price-range-7d]"
    Then "[data-testid=chat-price-canvas]" 应刷新为 7 日走势数据
    When 用户点击 "[data-testid=chat-price-candle-toggle]"
    Then 图表应切换为 K 线视图
    When 用户在 "[data-testid=chat-price-canvas]" 上选择数据点
    Then "[data-testid=chat-price-crosshair]" 应可见
    When 用户点击 "[data-testid=chat-price-view-details]"
    Then 应跳转至资产行情详情页
