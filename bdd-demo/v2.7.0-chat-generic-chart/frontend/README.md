# 前端参考实现（React）

本目录为 **契约演示代码**，非可运行完整应用。复制 `data-testid` 与组件结构到实际 Chat 仓库即可。

## 文件说明

| 路径 | 说明 |
|------|------|
| `src/constants/testIds.ts` | testid 常量，与 `bdd/testability-contract.md` 同步 |
| `src/components/chat/ChatAnswerChartBlock.tsx` | 五类通用图共用外壳 |
| `src/components/chat/charts/LineChart.tsx` | 折线图示例 |
| `src/components/chat/charts/VerticalBarChart.tsx` | 纵向柱状图示例 |
| `src/components/chat/PriceChartBlock.tsx` | §6.6 单价格复杂组件 |
| `dev-log.md` | 合入后交给测试的开发记录 |

## 实现检查清单（PR 自检）

- [ ] 每个 BDD 场景中的 `data-testid` 均已落地
- [ ] `data-chart-type` 与契约枚举一致
- [ ] 图表失败时 `ChatAnswerChartBlock` 返回 `null`（静默降级）
- [ ] 流式阶段展示 `chat-chart-loading`，不阻塞 `chat-answer-text`
- [ ] 已更新 `dev-log.md` 并运行 `../scripts/extract-testids.sh`

## 接入真实项目

```tsx
import { LineChart, TEST_IDS } from '@your-scope/chat-charts';

// 流式回答渲染
{chartSchema?.type === 'line' && (
  <LineChart title={chartSchema.title} points={chartSchema.points} loading={!chartReady} />
)}
```
