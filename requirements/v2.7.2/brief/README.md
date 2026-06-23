# Brief 页面

> 主 PRD：`V2.7.2-Brief页面.md` · 技术方案：`V2.7.2-Brief.md`  
> 测试产物：`test-docs/v2.7.2/brief/`

## 需求背景
Brief Tab 替代 News Tab，承载 proactive 卡片流、池子、Track 与 Paywall（详见 Brief 页面 PRD）。

---

## 附录：早期 Figma 提取（Tracker TAB，非本期 Brief 主路径）

以下为早期从 Figma 提取的 Tracker TAB 要点，**与 Brief 页面 PRD 为不同功能**；Tracker 详细用例见 v2.7.1。

## 需求内容
从 Figma 提取的内容：
1. 新增 Tracker TAB (Invest, Explore, Tracker, Portfolio, Missions)
2. Tracker 列表包含：My Trackers, What Ed Watched for You
3. Tracker 状态：Active, Paused
4. Tracker 分类：Rank Movement, Earnings Call, Alpha Picks, Technical Signals, News
5. 排序方式：Credit (Higher impact first), Newest, Number of trackers, Goal expiry time, Goal created time
6. 动作：Pause watching, Stop watching this, Start Tracking
7. 全屏汇报：Ed reviewed your portfolio and found a few shifts worth your attention... / All clear today. Ed scanned 13 watches. Nothing crossed your threshold.
8. Push 能力：Tracked tab + important app alerts. Pings when one of your top holdings changes rank in your book.

## 补充内容 (来自 87763:40559)
1. Tracker 详情页包含：
   - 状态 (Active/Paused)
   - 分类 (Rank Movement 等)
   - 频率 (Daily 等)
   - 信号总数及最后更新时间 (Total 12 signals · Last checked 2 hours ago)
   - 追踪目标 (Support Goal: Beat the S&P with Ed)
   - 最新信号列表 (Latest signals)
2. 信号详情包含：
   - 信号时间 (Today 09:11)
   - 信号标题 (NVDA’s growth rank moved up)
   - 信号摘要
   - 资产信息 (NVDA, NVIDIA Corporation)
   - 变动详情 (Dimension, Rank, Change)
   - 动作：View Details, Ask Ed
3. 历史记录：
   - History 列表，按时间倒序排列
4. 追踪设置：
   - What Ed Tracks 模块，说明追踪逻辑和频率
   - 交付方式：Tracked tab + important app alerts
5. 停止追踪确认：
   - 二次确认弹窗："Are you sure you want to stop this tracker now?"
   - 支持生物识别验证："Just use face or fingerprint identification, no password"