# Figma 交互摘要

## 已获取节点

- Detail Page / Edgen AI Tab：`80254:38687`

## 页面结构摘要

- Detail Page 顶部保留现有 Header、价格区和原有 Tab 容器
- `Edgen AI` 作为 Detail Page 的新增首个 Tab，位于原有 `Overview / Forecast / Earnings / Dividends / Financials` 之前
- Tab 面板首屏包含两个主要模块：
  - `Ranking`
  - `Score Breakdown`

## Ranking 视觉与交互信息

- 标题区为 `Ranking`
- 标题下方存在 Theme Chips，用于切换不同 Theme
- 首屏列表按 3 行对比展示，每行含：
  - 排名标识
  - 资产卡片头部信息
  - 各维度分数或百分位信息
- 底部存在 `查看更多` 类型的文字按钮入口

## Score Breakdown 视觉与交互信息

- 标题为 `Score Breakdown`
- 标题右侧存在 `?` 帮助入口
- 上半区为雷达图，围绕 8 个维度展示分数
- 雷达图中心展示整体 Score 与资产名
- 下半区为按维度展开的 Insight 列表，每个维度至少包含：
  - 维度名称
  - Score
  - 1 段 AI 文案说明

## 设计补充说明

- 本次通过 Figma MCP 成功获取了 Detail Page 节点的结构信息
- Ranking Detail Page 的第二个节点链接已记录在 `figma-links.md`
- 由于本轮 Figma MCP 调用额度限制，第二个节点未取得结构化上下文；对应页面细节主要以 PRD §5.4 为准补齐测试覆盖
