---
name: qa-case-checker
description: 测试用例质量检测器。在 qa-doc-generator 发布用例后默认执行（Phase 3.5），也可独立触发「检测用例质量」「针对交互/后端补强」。与生成 Skill 共用 CASE-QUALITY-GATE 门禁标准。
compatibility: Requires Python 3
---

# 测试用例质量检测 (QA Case Checker)

本 Skill 与 **`qa-doc-generator` 组成闭环**：生成 → 发布三件套 → **本 Skill 质检** → 修正复验 → 记忆沉淀。

## 与生成 Skill 的关系

| 角色 | Skill | 阶段 |
|------|-------|------|
| 生成 | `qa-doc-generator` | Phase 1–3、4–5 |
| 质检 | `qa-case-checker`（本 Skill） | **Phase 3.5**（默认强制，可 `skip-check` 跳过） |

**质量标准唯一出处**（禁止在本文件重复定义冲突阈值）：

- [CASE-QUALITY-GATE.md](../qa-doc-generator/references/output/CASE-QUALITY-GATE.md) — 门禁 G1–G10 与 verdict
- [GENERAL-CASE-RULES.md](../qa-doc-generator/references/rules/GENERAL-CASE-RULES.md) — 步骤/预期写作底线

**工作流细节**：[CHECK-WORKFLOW.md](references/CHECK-WORKFLOW.md)  
**报告模板**：[REVIEW-OUTPUT.md](references/REVIEW-OUTPUT.md)

## 检测维度（G1–G10 摘要）

| 门禁 | 维度 | 要点 |
|------|------|------|
| G1–G7 | 与生成 Phase 2.8 一致 | 覆盖、方法、优先级、可执行、无编造、术语、去重 |
| G8 | 交互细节 | UI 态、多端、安全区、空态/加载态（有 design 时） |
| G9 | 后端逻辑 | API、鉴权、分支、数据一致（有 tech 时） |
| G10 | 异常与降级 | 超时、失败、权限、频控、降级 UI |

专项指令只加深 G8 或 G9，仍须跑 G1–G7 快速校验。

## Workflow（简表）

完整步骤见 [CHECK-WORKFLOW.md](references/CHECK-WORKFLOW.md)。

### Phase 0–1: 上下文与资料

- 对齐 `version`、`requirement_id`、`requirement_name`（与 generator 相同读取单元）。
- 用例输入：**已发布**的 `test-docs/<version>/<requirement_id>/*-测试用例.json`（闭环时禁止误用 `tmp/` 旧稿）。

### Phase 2: 门禁审计

- 按 G1–G10 打标；输出 `gates` 与 `must_fix` / `suggestions`。

### Phase 3: 评分与裁决

- `score` 0–100；`verdict`: `pass` | `pass_with_warnings` | `fail`（规则见 CASE-QUALITY-GATE）。

### Phase 4: 输出报告

```text
test-docs/<version>/<requirement_id>/
  v<version>-<需求名称>-质检报告.md
  v<version>-<需求名称>-质检报告.json
```

### Phase 5: 修正与复验（fail 时）

- 允许自动修正的类型见 REVIEW-OUTPUT；更新 JSON 后**必须**再调 `publish_test_artifacts.py`。
- 同轮最多自动复验 **2** 次；仍 fail 则交用户决策。

### Phase 6: 学习沉淀

- `suggestions` / 重复缺口 → `.memory/generation-history.json` 的 `common_gaps`。
- 供下次 generator Phase 2 主动补场景。

## 触发指令

| 用户说法 | 行为 |
|----------|------|
| （generator 发布完成后，默认） | 全量 G1–G10，写质检报告 |
| `检测用例质量` / `质检用例` | 独立复检，发现最新用例 JSON |
| `针对交互细节进行补强` | 深度 G8 + G1–G7 快检 |
| `针对后端逻辑进行补强` | 深度 G9 + G1–G7 快检 |
| `跳过质检` / `skip-check` | 仅 generator 闭环可用；记录 `checker_skipped` |

## 脚本调用（修正后重新发布）

```bash
python3 scripts/publish_test_artifacts.py \
  --project "${SKILL_ROOT}" \
  --input "test-docs/<version>/<requirement_id>/<cases>.json" \
  --version "<version>" \
  --requirement-id "<requirement_id>" \
  --requirement-name "<requirement_name>"
```

## 约束

- **严禁编造**：缺口必须有 PRD/tech/design 依据。
- **颗粒度**：`must_fix` / `suggestions` 须含可执行的用例标题草稿或明确修改对象。
- **不替代生成**：大范围重写应回到 `qa-doc-generator` Phase 5，而非在本 Skill 内重写全部用例。

## 参考文档

- [CASE-QUALITY-GATE.md](../qa-doc-generator/references/output/CASE-QUALITY-GATE.md)
- [CHECK-WORKFLOW.md](references/CHECK-WORKFLOW.md)
- [REVIEW-OUTPUT.md](references/REVIEW-OUTPUT.md)
- [TRACEABILITY.md](../qa-doc-generator/references/output/TRACEABILITY.md)
- [TEST-PRIORITY.md](../qa-doc-generator/references/output/TEST-PRIORITY.md)
- [REQUIREMENTS-STRUCTURE.md](../../../references/REQUIREMENTS-STRUCTURE.md)
