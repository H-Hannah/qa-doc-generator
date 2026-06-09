# 用例质量门禁（生成 + 质检共用）

本文档是 `qa-doc-generator` 与 `qa-case-checker` 的**唯一质量标准**。生成侧 Phase 2.8 预审、发布前写作规范、质检侧 Phase 3.5 审计均引用本文件，禁止在两份 Skill 中重复定义冲突阈值。

---

## 维度映射

| 门禁 ID | 生成侧（Phase 2.8） | 质检侧（qa-case-checker） | 通过标准 |
|---------|---------------------|---------------------------|----------|
| G1 | 需求覆盖 | 需求覆盖 (Requirement) | 追溯覆盖率 ≥ 95%；PRD/技术方案中的验收点均有对应用例或明确「不可自动化/手工」说明 |
| G2 | 方法覆盖 | EP→BVA→ST→EG 穿透 | 每条需求至少 1 种设计方法；高风险需求 ≥ 2 种 |
| G3 | 优先级分布 | 写作规范-分布 | P0: 10–15%, P1: 30–40%, P2 补足, P3 ≤ 20% |
| G4 | 步骤可执行 | 写作规范-步骤 | 步骤单一动作、可执行；预期可验证；禁止模糊词（见 GENERAL-CASE-RULES） |
| G5 | 无需求外编造 | 需求覆盖-子项 | 每条用例可追溯到需求 ID 或规则补充说明 |
| G6 | 术语一致 | 写作规范-术语 | 与 PRD、`terminology.json` 一致 |
| G7 | 无冗余重复 | 写作规范-去重 | 无语义重复；无「仅数据状态不同」的变体堆砌 |
| G8 | — | 交互细节 (Interaction) | 有 UI/多端需求时：空态/加载态/安全区/端差异有覆盖或记入 `gaps` |
| G9 | — | 后端逻辑 (Technical) | 有 tech 资料时：API/鉴权/分支/数据一致性有覆盖或记入 `gaps` |
| G10 | — | 异常与降级 (Resilience) | 超时/失败/权限/频控等高风险点有覆盖或记入 `gaps` |

G1–G7：**发布阻断项**（任一 hard_fail 则 verdict 不得为 `pass`）。  
G8–G10：**增强项**（缺失记为 warning，是否阻断由 verdict 规则决定）。

---

## 裁决规则（verdict）

| verdict | 条件 | 后续动作 |
|---------|------|----------|
| `pass` | G1–G7 全部通过；G8–G10 无 hard 级缺口 | 进入 Phase 4 更新记忆 |
| `pass_with_warnings` | G1–G7 通过；G8–G10 仅有 warning | 默认进入 Phase 4；在 `qa-review` 列出建议补充项 |
| `fail` | G1–G7 任一项未通过 | **不得**写入 `generation-history` 为成功终态；修正用例 → 重新发布 → 重新质检（见下方修正环） |

---

## 修正环（生成 ↔ 质检）

```
Phase 3 发布三件套
    ↓
Phase 3.5 qa-case-checker 审计
    ↓
verdict = fail? ──是──→ 按 qa-review 修正 JSON → 重新 publish → 再审计（同轮最多 2 次）
    ↓ 否
Phase 4 记忆（含 checker_summary）
```

- 第 2 次仍为 `fail`：停止自动修正，**AskUserQuestion** 展示缺口清单，由用户选择「手动修正后继续」或「带警告交付」。
- 用户显式说 **「跳过质检」** / **`skip-check`**：可跳过 Phase 3.5，须在 `generation-history` 记录 `checker_skipped: true`。

---

## 质检产物（固定路径）

与当次生成相同的 `test-docs/<version>/<requirement_id>/`：

| 文件 | 格式 | 说明 |
|------|------|------|
| `v<version>-<需求名称>-质检报告.md` | Markdown | 人读摘要、缺口清单、修正建议 |
| `v<version>-<需求名称>-质检报告.json` | JSON | 机器可读，供记忆与趋势分析 |

Markdown 结构模板见：`.cursor/skills/qa-case-checker/references/REVIEW-OUTPUT.md`。

---

## 与脚本的关系

质检**不替代** `publish_test_artifacts.py`。流程永远是：先发布 JSON/MD/XMind → 再质检 → 若修正则更新 JSON 后**再次 publish**。
