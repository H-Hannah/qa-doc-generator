# v2.6.3 交互资料整理

## 设计来源

- Figma 节点 `80509:4418`：`Home/Apr8 Iteration`
- Figma 节点 `80509:3241`：`Home/Final`
- 原始链接见：`figma-links.md`

## 当前可确认的交互信息

- 页面为移动端首页，顶部包含状态栏和导航栏，底部为 Tab Bar。
- 首页主体为纵向滚动内容区，顶部包含市场切换 Tab。
- `Ed's Picks For You` 区块采用纵向 5 行列表卡片，单行包含名称、价格/涨跌、推荐理由、分数圆环。
- 港股场景存在 `HK IPO` 相关区块。

## 已发现的资料冲突

### 1. PRD 与 Figma 的模块口径不完全一致

- PRD 当前口径：
  - 一级导航为 `US Market / HK Market / Crypto`
  - 内容模块为 `Ed's Picks For You`、`Alpha Picks`、`Next Earnings Plays`、`HK IPO Strategies`
- Figma 当前读到的 section 中，仍出现旧模块：
  - `Ed's Signals`
  - `Crypto Mindshare`
  - 部分节点存在 4 个 Tab，而不是 PRD 描述的 3 个 Market Tabs

### 2. For You 副标题文案不一致

- PRD：副标题为 `Updated daily`
- Figma：当前可读节点仍显示 `These stock picks are based off your interests`

### 3. Figma 更适合作为布局参考，业务规则仍应以 PRD 和技术方案为准

- 个性化问候文案
- reason_tag 优先级
- Alpha Picks / Next Earnings / HK IPO 的条件展示
- `/recommend`、`/stocks`、`/tokens` 的联调逻辑

## 本版本生成测试时的采用原则

1. 业务逻辑、模块结构、埋点口径以 `product/V2.6.3-Alpha首页重构.md` 为准。
2. 数据来源、排序、缓存、接口职责以 `tech/Alpha-Eds-Picks-技术方案.md` 为准。
3. Figma 仅用于补充页面布局、列表形态、分数圆环、区块排布等视觉与交互参考。
4. 对于 PRD 与 Figma 冲突处，测试分析中保留冲突说明，不按旧 Figma 内容编造当前需求。
