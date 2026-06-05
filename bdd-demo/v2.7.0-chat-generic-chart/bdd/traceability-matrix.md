# 追溯矩阵 — V2.7.0 Chat 通用图表

| 需求 ID | BDD Feature | Scenario ID | data-testid（核心） | 对应用例 TC |
|---------|-------------|-------------|---------------------|-------------|
| REQ-V2.7.0-CHAT-01 | 01-chart-type-selection | @line-trend | `chat-chart-block[data-chart-type=line]` | TC001 |
| REQ-V2.7.0-CHAT-01 | 01 | @vertical-bar-quarters | `vertical-bar` | TC002 |
| REQ-V2.7.0-CHAT-01 | 01 | @grouped-comparison | `grouped-bar` | TC003 |
| REQ-V2.7.0-CHAT-01 | 01 | @horizontal-mix-structure | `horizontal-mix` | TC004 |
| REQ-V2.7.0-CHAT-01 | 01 | @donut-composition | `donut` | TC005 |
| REQ-V2.7.0-CHAT-01 | 01 | @no-chart-single-fact | （无 chart-block） | TC006 |
| REQ-V2.7.0-CHAT-02 | 02-chart-rendering-streaming | @stream-text-first | `chat-chart-loading` → `chat-chart-block` | TC007 |
| REQ-V2.7.0-CHAT-02 | 02 | @chart-load-failure | 无 block / 无 error 中断 | TC007 |
| REQ-V2.7.0-CHAT-02 | 02 | @density-weak-rule | 至多 1 个 `chat-chart-block` | TC010 |
| REQ-V2.7.0-CHAT-02 | 02 | @safe-area-theme | `chat-chart-canvas` | TC009 |
| REQ-V2.7.0-CHAT-03 | 03-price-component | @single-asset-price | `chat-price-block` | TC011 |
| REQ-V2.7.0-CHAT-03 | 03 | @price-range-candle-details | `chat-price-range-*` 等 | TC012 |

## PRD 章节映射

| PRD § | 需求 ID |
|-------|---------|
| 5、6.1–6.5、7.1 | REQ-V2.7.0-CHAT-01 |
| 4.1–4.4 | REQ-V2.7.0-CHAT-02 |
| 6.6 | REQ-V2.7.0-CHAT-03 |
