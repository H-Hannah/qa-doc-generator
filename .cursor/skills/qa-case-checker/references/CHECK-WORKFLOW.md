# 质检工作流（与 qa-doc-generator 对齐）

## 触发方式

| 场景 | 谁触发 | 输入 |
|------|--------|------|
| **闭环（默认）** | `qa-doc-generator` Phase 3.5 | 刚发布的 `test-docs/.../*-测试用例.json` + 同需求包 `requirements/` |
| **独立复检** | 用户说「检测用例质量」「质检用例」 | 用户指定或自动发现最新 `*-测试用例.json` |
| **专项** | 「针对交互细节补强」「针对后端逻辑补强」 | 同上，仅深度审计 G8 或 G9 |

## Phase 0: 上下文对齐

1. 读取与生成相同的读取单元：`requirements/<version>/<requirement_id>/`（优先 `sources.json`）。
2. 确认用例文件：
   - 闭环：Phase 3 刚发布的 JSON 路径（禁止改用 `tmp/` 旧稿，除非用户指定）。
   - 独立：若存在 `*-质检报告.json`，说明上次结论；本次为**新轮**则 `round` 从 1 计，**复验**则 `round` +1。
3. 加载质量标准：[CASE-QUALITY-GATE.md](../../qa-doc-generator/references/output/CASE-QUALITY-GATE.md)。
4. 加载写作底线：[GENERAL-CASE-RULES.md](../../qa-doc-generator/references/rules/GENERAL-CASE-RULES.md)。

## Phase 1: 资料加载

与 generator Phase 1 规则一致：有 `sources.json` 则只读清单内文件；禁止扫描清单外目录。

额外加载（若存在）：

- `test-docs/.../*-测试分析.md`、`*-追溯矩阵.md`（辅助 G1，非必须）
- `.memory/terminology.json`、`ambiguity-decisions.json`（G6、歧义一致性）

## Phase 2: 门禁审计（G1–G10）

按 [CASE-QUALITY-GATE.md](../../qa-doc-generator/references/output/CASE-QUALITY-GATE.md) 逐项打标 `pass` | `warn` | `fail`。

**G1 需求覆盖**：构建需求清单（来自 PRD 章节、F 编号、验收条件）；映射到用例 `需求ID`；计算覆盖率。

**G2 方法覆盖**：统计每条需求的 `设计方法` 集合。

**G3–G7**：与 generator Phase 2.8 相同算法；阈值以 CASE-QUALITY-GATE 为准。

**G8 交互**：仅当 `sources` 含 `design` 或 PRD 描述 UI/多端时执行；否则标 `pass` 并注明 N/A。

**G9 后端**：仅当 `sources` 含 `tech` 或接口/API 文档时执行；否则 N/A。

**G10 异常**：始终检查；无 tech 时以 PRD 异常描述为准。

**设计方法穿透（辅助 G2/G10）**：

- ST：触发→反馈闭环是否完整
- EG：失败/超时/权限/额度类是否遗漏
- EP：多端/多角色等价类是否分裂合理

## Phase 3: 评分与裁决

- **质量分 0–100**：G1–G7 每项 fail 扣 15，warn 扣 5；G8–G10 每项 warn 扣 3（上限 100）。
- 按 CASE-QUALITY-GATE 裁决表输出 `verdict`。

## Phase 4: 输出报告

按 [REVIEW-OUTPUT.md](REVIEW-OUTPUT.md) 写入 `.md` + `.json`。

## Phase 5: 修正与复验（闭环）

`verdict=fail` 且轮次 ≤ 2：

1. 按 REVIEW-OUTPUT「自动修正规则」更新用例 JSON。
2. 调用 `publish_test_artifacts.py` 重新发布三件套。
3. 返回 Phase 2，同一 `round` 计数 +1。

`verdict=pass` 或 `pass_with_warnings`：

- 将摘要交给 generator Phase 4（`checker_summary`）。
- 将 `suggestions` 中可复现缺口写入 `.memory/generation-history.json` 的 `common_gaps`（见 MEMORY-SCHEMA）。

## Phase 6: 学习沉淀

| 发现 | 写入 |
|------|------|
| 反复出现的交互遗漏 | `generation-history.json` → `common_gaps[]` |
| 术语不一致 | 询问后写入 `terminology.json` |
| 用户否定自动修正 | `ambiguity-decisions.json` 或 `user-preferences.json` → `skip_auto_fix: true` |

禁止在无文档依据时编造缺口。
