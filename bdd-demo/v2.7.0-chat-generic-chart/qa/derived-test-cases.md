# 由 BDD + 开发记录推导的测试用例（示例）

> 正式用例见 `test-docs/v2.7.0/chat-generic-chart/`。本文演示**如何从 BDD 场景与 testid 生成可执行步骤**，避免与 dev-log 漂移。

## 概览

| 指标 | 值 |
|------|-----|
| BDD 场景数 | 14 |
| 映射正式 TC | TC001–TC012 |
| 定位方式 | `data-testid` + 行为断言；视觉见 `manual-visual-checklist.md` |

---

## TC001 [P0] 询问单变量连续趋势时触发折线图

- **BDD**：`01-chart-type-selection.feature` → `@line-trend`
- **需求ID**：`REQ-V2.7.0-CHAT-01`
- **设计方法**：ST, EP

| 步骤 | 预期结果 | 定位 |
|------|----------|------|
| 1. 在 `[data-testid=chat-input]` 输入「过去4年ROTCE是怎么变化的？」，点击 `[data-testid=chat-send-btn]` | 文本区 `[data-testid=chat-answer-text]` 出现趋势解释 | testid |
| 2. 等待图表加载完成 | 出现 `[data-testid=chat-chart-block]` 且 `data-chart-type="line"`；`[data-testid=chat-chart-line-series]` 可见 | testid |
| 3. 视觉对比（可选） | 与 Figma `84798:11181` 或 `11269` 同视口截图一致 | 见 visual checklist |

---

## TC002 [P0] 离散分期 — 纵向柱状图

- **BDD**：`@vertical-bar-quarters`
- **需求ID**：`REQ-V2.7.0-CHAT-01`

| 步骤 | 预期结果 | 定位 |
|------|----------|------|
| 1. 提问「过去四个季度营收分别是多少？」 | `data-chart-type="vertical-bar"` | `chat-chart-block` |
| 2. 统计柱体 | `[data-testid=chat-chart-vbar-bar]` 数量 3–8；`chat-chart-vbar-value-label` 有数值 | testid |

---

## TC003 [P0] 双序列对比 — 分组柱状图

- **BDD**：`@grouped-comparison`
- **需求ID**：`REQ-V2.7.0-CHAT-01`

| 步骤 | 预期结果 | 定位 |
|------|----------|------|
| 1. 提问「预期EPS和实际EPS差距大吗？」 | `data-chart-type="grouped-bar"` | `chat-chart-block` |
| 2. 检查图例与分组 | `chat-chart-grouped-legend` 可见；`chat-chart-grouped-group` 2–6 组 | testid |

---

## TC006 [P1] 不出图场景

- **BDD**：`@no-chart-single-fact`、`@no-chart-insufficient-points`

| 步骤 | 预期结果 | 定位 |
|------|----------|------|
| 1. 提问「这一季营收是多少」 | 无 `chat-chart-block`；`chat-answer-text` 有结论 | testid |
| 2. Mock 仅 2 个数据点 | 仍无 `chat-chart-block` | testid |

---

## TC007 [P0] 流式与降级

- **BDD**：`02-chart-rendering-streaming.feature` → `@stream-text-first`、`@chart-load-failure`

| 步骤 | 预期结果 | 定位 |
|------|----------|------|
| 1. 触发图表问题，观察流式过程 | 先 `chat-answer-text` 流式；期间可见 `chat-chart-loading` | testid |
| 2. Mock 图表失败 | 无大块错误 UI；文本完整；无 `chat-chart-block` 或 block 不渲染 | testid |

---

## TC011 [P0] 单资产价格图

- **BDD**：`03-price-component.feature` → `@single-asset-price`
- **需求ID**：`REQ-V2.7.0-CHAT-03`

| 步骤 | 预期结果 | 定位 |
|------|----------|------|
| 1. 提问「TSLA今天为什么跌？」 | 出现 `chat-price-block`，不出现通用 `chat-chart-block` | testid |
| 2. 检查价格字段 | `chat-price-main`、`chat-price-change` 可见；仅一个主价格 | testid + Figma 84798:11774 |

---

## TC012 [P1] 价格图交互

- **BDD**：`@price-range-candle-details`

| 步骤 | 预期结果 | 定位 |
|------|----------|------|
| 1. 点击 `chat-price-range-7d` | `chat-price-canvas` 的 `data-range="7d"` | testid |
| 2. 点击 `chat-price-candle-toggle` | `data-candle="true"` | testid |
| 3. 点击画布 | `chat-price-crosshair` 出现 | testid |
| 4. 点击 `chat-price-view-details` | 跳转详情页 | testid + URL |

---

## 推导规则（团队约定）

1. **1 个 BDD Scenario ≈ 1 条 TC**（可合并 Examples 表为多行步骤）。
2. 步骤「点击/输入」必须写 testid，不写「点击蓝色按钮」。
3. 涉及布局/颜色/间距的步骤，在预期结果注明 **Figma Node ID**，执行时走 `manual-visual-checklist.md`。
4. dev-log 新增 testid 时，同步追加本文件对应步骤列。
