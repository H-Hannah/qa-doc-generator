# Figma 交互摘要

## 说明

- 本轮依据你提供的 Figma 长图、PRD 第 6 节 Figma 对照表，以及需求中的节点映射整理交互摘要。
- 由于本次输入以长图和节点清单为主，交互摘要重点沉淀页面结构、身份分支、CTA 变化和状态切换，不额外编造未明确的视觉细节。

## 交互结构结论

### 1. Pricing Page

- Pricing Page 按用户身份拆出了多组状态：Starter（Trial 可用 / 已用）、Pro Weekly / Monthly / Annual / Lifetime、Expert Weekly / Monthly / Annual / Lifetime。
- 页面核心结构为：周期切换器 + Pro/Expert 双卡片 + 权益对比区。
- 年付与终身为主推形态，年付强调省钱，终身强调超值与回本。
- CTA 明显按“当前计划 / 升级 / 无按钮”三类分流，而不是所有卡片都展示按钮。

### 2. Current Plan 与 Manage Billing

- Current Plan 区域新增了周付和终身两个展示形态。
- 三点菜单按购买渠道分流：Stripe 有 Manage 与 Cancel，IAP 只有 Cancel。
- Manage Billing 是独立页面，包含当前计划、下次扣款、管理入口和 Payment History。

### 3. 取消订阅挽留

- 首次取消展示 500 Credits 挽留弹窗，核心元素为 Ed 形象、权益列表、Claim 500 Credits 与 Still want to cancel。
- 反馈流程为单选 radio 首页 + Other 详情页两层结构。
- IAP 路径在反馈结束后会追加一个 Manage in App Store 提示弹窗。

### 4. Paywall Ed 弹窗

- Starter Trial 可用和 Trial 已用是两套独立展示态。
- Trial 可用态强调 7 天试用 + 年付自动续费。
- Trial 已用态强调年付主推，并允许用户切到终身方案。

### 5. 底部 Expert 卡片

- 本期需求为删除型改动，没有新增 UI 区块。
- 校验重点应放在“不再出现”以及“历史关闭后的二次确认路径被移除”。

## 测试落点建议

- 先按 Pricing、Manage Billing、取消订阅挽留、Paywall Ed 四大用户可见模块组织。
- 再补后端穿透验证：500 Credits 发放、lifetime 支付、Google one-time、week/lifetime 周期结算。
- 对 Figma 长图中每组身份态，至少覆盖默认态、点击态、分流态 3 种测试角度。
