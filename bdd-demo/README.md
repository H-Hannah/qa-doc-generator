# BDD 协作流程演示（bdd_test_demo 分支）

本目录演示：**PRD + Figma → BDD → React 实现（data-testid）→ 开发记录 → 测试用例 → 手工视觉对比** 的端到端契约，不依赖 Playwright。

## 示例需求

| 项 | 路径 |
|----|------|
| PRD | `requirements/v2.7.0/chat-generic-chart/V2.7.0-chat回答内增加通用图表.md` |
| Figma 元数据 | `requirements/v2.7.0/chat-generic-chart/figma.json` |
| 已有测试用例（对照） | `test-docs/v2.7.0/chat-generic-chart/` |

## 目录结构

```
bdd-demo/
├── README.md                          # 本文件
└── v2.7.0-chat-generic-chart/
    ├── README.md                      # 本需求协作说明
    ├── bdd/                           # 测开输出 → 给前端
    │   ├── *.feature                  # Gherkin 场景
    │   ├── testability-contract.md    # testid 契约（与 BDD 同步维护）
    │   └── traceability-matrix.md     # 需求 ↔ BDD ↔ testid ↔ TC
    ├── frontend/                      # 前端参考实现（React）
    │   ├── README.md
    │   ├── dev-log.md                 # 开发记录 → 给测试
    │   └── src/                       # 带 data-testid 的组件示例
    └── qa/                            # 测试侧
        ├── derived-test-cases.md      # 由 BDD + dev-log 推导的用例骨架
        └── manual-visual-checklist.md # 无 Playwright 时的 Figma 对比清单
```

## 角色与产物

```mermaid
flowchart LR
  PRD[PRD + Figma] --> BDD[BDD .feature]
  BDD --> FE[React + data-testid]
  FE --> DevLog[dev-log.md]
  BDD --> QA[测试用例]
  DevLog --> QA
  Figma[Figma] --> QA
  Page[部署页面] --> QA
  QA --> Visual[截图对比]
```

| 角色 | 输入 | 输出 |
|------|------|------|
| 测开 | PRD、Figma | `bdd/*.feature`、`testability-contract.md` |
| 前端 | BDD、契约 | `frontend/src/**`、`dev-log.md`（testid 清单） |
| 测试 | BDD、dev-log、Figma、页面 | `qa/derived-test-cases.md`、执行记录、截图 |

## 使用方式

1. 前端按 `bdd/` 实现组件，**必须**使用 `testability-contract.md` 中的 `data-testid`。
2. 合入前更新 `dev-log.md`，运行 `scripts/extract-testids.sh` 校验与契约一致。
3. 测试从 BDD 场景编号映射到 `TC00x`，步骤中引用 `data-testid` 而非文案定位。
4. 视觉断言走 `qa/manual-visual-checklist.md`（对比 Figma Frame ID + 部署页截图）。

## 后续接入 Playwright

契约已预留 `data-testid`，后续可在 `frontend/` 旁增加 `e2e/`，用 `@playwright/test` 直接消费 Gherkin 步骤与 testid，无需改 BDD 结构。
