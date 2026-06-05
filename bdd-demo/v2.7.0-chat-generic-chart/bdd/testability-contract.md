# 可测性契约 — Chat 通用图表（React）

> **单一事实来源**：BDD 场景、`dev-log.md`、测试步骤均引用下表 `data-testid`。  
> 命名规则：`chat-{模块}-{元素}`，全小写 kebab-case。

## 全局 — Chat 回答区

| data-testid | 元素 | 说明 |
|-------------|------|------|
| `chat-answer-list` | 回答消息列表容器 | 单条回答的父级 |
| `chat-answer-item` | 单条回答 | 可带 `data-answer-id` |
| `chat-answer-text` | 流式文本区 | 图表未就绪时不阻塞 |
| `chat-input` | 输入框 | 发送问题 |
| `chat-send-btn` | 发送按钮 | |

## 通用图表块（五类共用外壳）

| data-testid | 元素 | 说明 |
|-------------|------|------|
| `chat-chart-block` | 图表容器 | `data-chart-type` 见下表 |
| `chat-chart-title` | 图表标题（可选） | PRD：建议标题在图表上方 |
| `chat-chart-loading` | 加载占位 | 流式阶段展示 |
| `chat-chart-error-fallback` | 失败降级区 | 应隐藏或不占位；不中断会话 |
| `chat-chart-canvas` | 图表绘制区 | 视觉对比主区域 |

### `data-chart-type` 枚举

| 值 | 图表 | Figma |
|----|------|-------|
| `line` | Line Chart | 84798:11181 / 11269 |
| `vertical-bar` | Vertical Bar | 84798:11397 |
| `grouped-bar` | Grouped Comparison | 84798:11473 |
| `horizontal-mix` | Horizontal Mix Bar | 84798:11597 |
| `donut` | Donut Composition | 84798:11689 |

## 各图表子元素（行为断言）

### Line Chart (`line`)

| data-testid | 说明 |
|-------------|------|
| `chat-chart-line-series` | 主折线 |
| `chat-chart-line-ref-line` | 可选参考线（Industry Avg） |
| `chat-chart-line-point` | 数据点（可重复，带 index） |

### Vertical Bar (`vertical-bar`)

| data-testid | 说明 |
|-------------|------|
| `chat-chart-vbar-bar` | 单根柱（`data-index`） |
| `chat-chart-vbar-value-label` | 柱顶数值 |

### Grouped Bar (`grouped-bar`)

| data-testid | 说明 |
|-------------|------|
| `chat-chart-grouped-legend` | 图例 |
| `chat-chart-grouped-group` | 单组双柱（`data-index`） |

### Horizontal Mix (`horizontal-mix`)

| data-testid | 说明 |
|-------------|------|
| `chat-chart-hmix-row` | 横向条行（`data-category`） |
| `chat-chart-hmix-value` | 条末数值 |

### Donut (`donut`)

| data-testid | 说明 |
|-------------|------|
| `chat-chart-donut-segment` | 扇区 |
| `chat-chart-donut-legend` | 图例/长尾列表 |

## 单价格走势图（复杂组件，§6.6）

| data-testid | 元素 |
|-------------|------|
| `chat-price-block` | 价格图容器 |
| `chat-price-main` | 单一主价格（Crypto/港股规则） |
| `chat-price-change` | 涨跌幅 |
| `chat-price-range-1d` | 1D 切换 |
| `chat-price-range-7d` | 7D |
| `chat-price-range-30d` | 30D |
| `chat-price-candle-toggle` | Candle View |
| `chat-price-canvas` | 走势/K 线区 |
| `chat-price-crosshair` | 十字辅助线（交互后） |
| `chat-price-view-details` | View Details 跳转 |

## 前端实现要求

```tsx
// 推荐：集中常量，避免硬编码字符串漂移
import { TEST_IDS } from './constants/testIds';

<div data-testid={TEST_IDS.chartBlock} data-chart-type="line" />
```

- 禁止使用不稳定 CSS 选择器作为测试主定位。
- `id` 属性可用于锚点，但**测试以 `data-testid` 为准**。
- 新增 testid 须同步更新本文件与 `dev-log.md`。
