# V2.7.0 Chat 回答内通用图表 — BDD 协作示例

## 需求切片（与 PRD 对齐）

| 需求 ID | PRD 章节 | 说明 |
|---------|----------|------|
| `REQ-V2.7.0-CHAT-01` | §5–7、§6.1–6.5 | 五类通用图表选型与不触发场景 |
| `REQ-V2.7.0-CHAT-02` | §4.1–4.4 | 插入原则、流式加载、降级、密度弱规则 |
| `REQ-V2.7.0-CHAT-03` | §6.6 | Crypto/港股单价格走势图（复杂组件，非通用图表） |

## Figma 参考（验收截图对比用）

| 图表/组件 | Figma Node ID |
|-----------|---------------|
| Line Chart（短/长周期） | `84798:11181`、`84798:11269` |
| Vertical Bar Chart | `84798:11397` |
| Grouped Comparison Bar | `84798:11473` |
| Horizontal Mix Bar | `84798:11597` |
| Donut Composition | `84798:11689` |
| Crypto 单价格 | `84798:11774` |

## 文件清单

| 文件 | 读者 |
|------|------|
| `bdd/01-chart-type-selection.feature` | 前端、测试 |
| `bdd/02-chart-rendering-streaming.feature` | 前端、测试 |
| `bdd/03-price-component.feature` | 前端、测试 |
| `bdd/testability-contract.md` | 前端（实现）、测试（定位） |
| `bdd/traceability-matrix.md` | 全员 |
| `frontend/dev-log.md` | 测试 |
| `frontend/src/**` | 前端参考 |
| `qa/derived-test-cases.md` | 测试执行 |
| `qa/manual-visual-checklist.md` | 测试执行 |

## 与已有用例的关系

`test-docs/v2.7.0/chat-generic-chart/` 中 `TC001–TC012` 为本示例的**目标形态**；`qa/derived-test-cases.md` 展示如何从 BDD + testid **推导**同等覆盖，避免三份文档口径不一致。
