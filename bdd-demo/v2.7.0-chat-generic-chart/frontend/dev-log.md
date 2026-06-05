# 开发记录 — V2.7.0 Chat 通用图表

> **读者**：测试同学  
> **版本**：demo-0.1（分支 `bdd_test_demo`）  
> **需求**：`requirements/v2.7.0/chat-generic-chart/V2.7.0-chat回答内增加通用图表.md`

## 变更摘要

| 模块 | 说明 | 相关 BDD |
|------|------|----------|
| `ChatAnswerChartBlock` | 通用图表外壳，含 loading / 静默失败 | `02-chart-rendering-streaming.feature` |
| `LineChart` | 折线图 | `@line-trend` |
| `VerticalBarChart` | 纵向柱状图 | `@vertical-bar-quarters` |
| `PriceChartBlock` | 单资产价格图（复杂组件） | `03-price-component.feature` |

## 已实现 data-testid 清单

与 `bdd/testability-contract.md` 一致，源码见 `src/constants/testIds.ts`。

### Chat 全局

| testid | 组件/位置 |
|--------|-----------|
| `chat-answer-list` | 待接入主 Chat 列表 |
| `chat-answer-item` | 单条回答 |
| `chat-answer-text` | 流式 Markdown/文本区 |
| `chat-input` | 输入框 |
| `chat-send-btn` | 发送 |

### 通用图表（本 PR 已落地）

| testid | 组件文件 |
|--------|----------|
| `chat-chart-block` | `ChatAnswerChartBlock.tsx` |
| `chat-chart-title` | 同上 |
| `chat-chart-loading` | 同上 |
| `chat-chart-canvas` | 同上 |
| `chat-chart-line-series` | `charts/LineChart.tsx` |
| `chat-chart-line-point` | 同上 |
| `chat-chart-vbar-bar` | `charts/VerticalBarChart.tsx` |
| `chat-chart-vbar-value-label` | 同上 |

### 待主仓补全（契约已定义，demo 未写组件）

| testid | 计划文件 |
|--------|----------|
| `chat-chart-grouped-legend` | `charts/GroupedBarChart.tsx` |
| `chat-chart-hmix-row` | `charts/HorizontalMixBarChart.tsx` |
| `chat-chart-donut-segment` | `charts/DonutChart.tsx` |

### 价格图（本 PR 已落地）

| testid | 组件文件 |
|--------|----------|
| `chat-price-block` | `PriceChartBlock.tsx` |
| `chat-price-main` | 同上 |
| `chat-price-change` | 同上 |
| `chat-price-range-1d/7d/30d` | 同上 |
| `chat-price-candle-toggle` | 同上 |
| `chat-price-canvas` | 同上 |
| `chat-price-crosshair` | 同上 |
| `chat-price-view-details` | 同上 |

## 部署与验证环境

| 项 | 值 |
|----|-----|
| 分支 | `bdd_test_demo`（示例） |
| 构建 | 接入主仓后填写 staging URL |
| Mock | 图表 schema 可走 MSW / 后端 Mock |

## 测试注意事项

1. **行为定位**：步骤使用 `[data-testid=...]`，见 `qa/derived-test-cases.md`。
2. **视觉对比**：Figma Node ID 见 `qa/manual-visual-checklist.md`，与部署页同视口截图。
3. **Crypto 单价格**：仅展示一个主价格（Figma `84798:11774`），勿与五类通用图混淆。

## 校验命令

```bash
./bdd-demo/v2.7.0-chat-generic-chart/scripts/extract-testids.sh
```

输出应与上表及 `testability-contract.md` 无 diff（允许「待补全」项在脚本中标记 WARN）。
