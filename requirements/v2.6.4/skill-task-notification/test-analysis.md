# 2.6.4 Skill 任务 + 铃铛通知 测试分析

## 1. 需求解析摘要
- **项目名称**：Edgen V2.6.4
- **需求名称**：Skill 任务 + 铃铛通知
- **核心模块**：
  - **Watch Item 来源**：主动 Offer (Chat 初始页/追问), 被动接收 (用户直接提出)
  - **铃铛页面**：Signals Tab (信号流), Watching Tab (监控管理)
  - **Signal 详情页**：Ed's Take, 涉及资产, 关联新闻, Timeline
  - **后端能力**：Proactive Steward API, knotify 推送, 持仓信号 API
  - **Skill 导出**：PDF/Excel/PPT 导出功能

## 2. 测试点提取

### 2.1 Watch Item 创建 (F1/F2/F3)
- **F1 Chat 初始页推荐**：
  - Onboarding 后首次进入展示推荐卡片
  - 接受 Offer (开始盯着) -> 加入 Watching Tab
  - 换一换逻辑 -> 切换符合 Style 的 Offer
- **F2 Chat 追问推荐**：
  - 回答末尾追问逻辑触发
  - 用户确认/拒绝后的状态流转
- **F3 被动接收**：
  - 语义识别「帮我盯着 XXX」
  - 自动分析类型 (Topic/Theme/Asset) 及触发条件
  - 自动生成 Item 并加入 Watching Tab

### 2.2 铃铛页面功能 (F4/F5)
- **F4 Signals Tab**：
  - 信号流展示、日期分组
  - Signal Card 内容 (标题、摘要) 正确性
  - 排序规则 (紧急度 x 影响金额)
  - 空态展示 (Onboarding 后/无新信号)
- **F5 Watching Tab**：
  - 监控列表展示 (持仓/Topic/Theme)
  - 最近信号时间感知
  - Item 管理 (Stop/Delete)
  - Ed 建议区展示逻辑

### 2.3 Signal 触发与推送 (F5 后台逻辑)
- **触发检测频率**：Asset (1h/2h), Theme (4h), Topic (4h)
- **Investment Style 影响**：不同 Style 用户的推送侧重点差异
- **Depth 影响**：Simple/Balanced/Pro 三层表达深度验证
- **频率控制**：24h 上限、每日硬上限 8 条、自动降频逻辑 (3日不打开)
- **knotify 推送**：Redis PUB 载荷验证 (title, body, extParams, ownerId)

### 2.4 Signal 详情页 (F6)
- **Ed's Take**：内容深度与用户 Depth 匹配
- **涉及资产**：排序规则 (持仓 > 关注 > 其他)
- **Timeline**：历史信号追溯、点击跳转
- **CTA 交互**：Chat with Ed (带上下文), Share (生成卡片), Export (触发 Skill)

### 2.5 Skill 导出 (F8)
- **导出格式**：PDF, Excel, PPT, Word
- **异步处理**：导出队列、生成中状态、完成通知
- **权限限制**：Free/Pro/Edge 用户的次数限制

### 2.6 技术联调与异常
- **API 契约**：`/v2/notify/message`, `/v2/notify/signals/holdings`, `/v2/notify/msg/push`
- **credit 分支**：充足 (推送) vs 不足 (仅落库展示)
- **权限校验**：`owner_id` 代查权限校验 (403 场景)

## 3. 风险点分析
- **相关性算法**：Signal 与用户持仓/关注的相关性判断是否精准
- **推送疲劳**：频率控制是否生效，避免骚扰用户
- **多端一致性**：iOS/Android 在通知展示和安全区适配上的差异
- **数据一致性**：knotify 存储与 AI Chat 历史消息的同步逻辑
