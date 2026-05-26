/**
 * Chat 通用图表 — 测试锚点常量（单一事实来源）
 * 须与 bdd/testability-contract.md 保持同步
 */
export const TEST_IDS = {
  // Chat 全局
  answerList: 'chat-answer-list',
  answerItem: 'chat-answer-item',
  answerText: 'chat-answer-text',
  input: 'chat-input',
  sendBtn: 'chat-send-btn',

  // 通用图表外壳
  chartBlock: 'chat-chart-block',
  chartTitle: 'chat-chart-title',
  chartLoading: 'chat-chart-loading',
  chartErrorFallback: 'chat-chart-error-fallback',
  chartCanvas: 'chat-chart-canvas',

  // Line
  lineSeries: 'chat-chart-line-series',
  lineRefLine: 'chat-chart-line-ref-line',
  linePoint: 'chat-chart-line-point',

  // Vertical bar
  vbarBar: 'chat-chart-vbar-bar',
  vbarValueLabel: 'chat-chart-vbar-value-label',

  // Grouped bar
  groupedLegend: 'chat-chart-grouped-legend',
  groupedGroup: 'chat-chart-grouped-group',

  // Horizontal mix
  hmixRow: 'chat-chart-hmix-row',
  hmixValue: 'chat-chart-hmix-value',

  // Donut
  donutSegment: 'chat-chart-donut-segment',
  donutLegend: 'chat-chart-donut-legend',

  // Price（复杂组件）
  priceBlock: 'chat-price-block',
  priceMain: 'chat-price-main',
  priceChange: 'chat-price-change',
  priceRange1d: 'chat-price-range-1d',
  priceRange7d: 'chat-price-range-7d',
  priceRange30d: 'chat-price-range-30d',
  priceCandleToggle: 'chat-price-candle-toggle',
  priceCanvas: 'chat-price-canvas',
  priceCrosshair: 'chat-price-crosshair',
  priceViewDetails: 'chat-price-view-details',
} as const;

export type ChartType =
  | 'line'
  | 'vertical-bar'
  | 'grouped-bar'
  | 'horizontal-mix'
  | 'donut';
