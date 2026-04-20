# Figma 交互摘要

## 说明

- 本轮已拿到主 Section 的结构化节点信息，并结合 PRD 第 6 节 Figma 对照表整理交互摘要。
- 由于 Figma MCP 本次触达了 View seat 的调用上限，未继续逐个拉取全部子 Frame 的完整截图与代码上下文。
- 因此交互校验以 PRD 明确文案、Figma 节点命名和主 Section 层级结构为主，不对未拉取到的视觉细节做额外编造。

## 交互结构结论

### 1. Credit 不足 - Frosted Glass

- 主体结构为 Chat 页头部 + AI Answer 内容 + Frosted Glass 区域 + 底部输入区。
- Credit 不足时，基础回答内容已生成，深度部分被遮罩；卡片 CTA 随用户等级切换。
- 输入框存在单独的 disable 态设计，说明发送后到流式输出完成期间需要锁住输入、发送和模式切换。
- 用户等级与 PRD 一致按 **Starter / Trial / Pro / Expert** 划分；Figma 中 Starter（含未用过/已用过 Trial）、Trial、Pro、Expert 均有对应 Frame。

### 2. Credit=0 - 前置拦截

- Credit=0 场景与 Credit 不足场景拆开设计，说明它不是回答后遮罩，而是在发送前直接拦截。
- Figma 中同时存在小弹窗、弹框场景图和会员弹框，符合 PRD 中“付费引导优先，再轮到领奖或任务”的多状态设计。

### 3. 续费挽留

- Figma 覆盖了从未付费/已到期、会员即将到期、Pro 正常续订、不同 credit=0 状态以及挽留弹框；挽留弹窗分支与 PRD 用户等级 **Starter / Trial / Pro / Expert** 对齐（Starter 按是否已使用过 Trial 再分子形态）。
- 顶部入口、输入框上方条状提示、挽留弹框是一个完整挽留场景，而不是三个独立需求。
- 挽留弹框中包含 Ed 形象、Journey 回顾、月付/年付选择和主 CTA。

### 4. Paywall Ed 版

- 顶部 Upgrade 对应单独的 Paywall 版本，强调 Ed 品牌话术、试用和倒计时。
- 该弹窗与 Frosted Glass 卡片、Credit=0 拦截弹窗属于不同触发入口，应分别校验文案和支付路径。

## 测试落点建议

- 按“Credit 不足”“Credit=0”“续费挽留”“到期 Push”四条流程组织。
- 对用户等级分支、CTA 分流、到期时间规则、会员状态切换做重点覆盖。
- 对 Figma 未继续下钻到的细节，以 PRD 文案和结构为准验证，不额外编造组件层规则。
