# 质检报告输出模板

质检完成后必须同时写入 **Markdown（人读）** 与 **JSON（记忆/趋势）**，路径与命名与当次用例三件套一致：

```text
test-docs/<version>/<requirement_id>/
  v<version>-<需求名称>-质检报告.md
  v<version>-<需求名称>-质检报告.json
```

`<需求名称>` 与 `sources.json` / `meta.json` 的 `requirement_name` 一致，经 `sanitize_filename` 语义（与 publish 脚本一致，无路径非法字符）。

---

## Markdown 模板

```markdown
# 测试用例质检报告

| 字段 | 值 |
|------|-----|
| 版本 | {version} |
| 需求包 | {requirement_id} |
| 需求名称 | {requirement_name} |
| 检测时间 | {ISO8601} |
| 用例文件 | {cases_json_path} |
| 裁决 | {pass \| pass_with_warnings \| fail} |
| 质量分 | {0-100} |

## 摘要

{1-3 句结论：是否可交付、主要风险}

## 门禁结果（G1–G10）

| 门禁 | 结果 | 说明 |
|------|------|------|
| G1 需求覆盖 | pass/warn/fail | {coverage_rate} |
| … | … | … |

## 必须修正（fail 时必填）

| # | 类型 | 关联需求/用例 | 问题 | 建议动作 |
|---|------|---------------|------|----------|
| 1 | 覆盖缺口 | REQ-xxx | … | 新增/修改用例标题 … |

## 建议补充（warning）

| # | 维度 | 说明 | 建议用例标题（草稿） |
|---|------|------|----------------------|

## 统计

- 用例总数：{n}
- 优先级：P0 {a}% / P1 {b}% / …
- 设计方法：EP {n} / BVA {n} / …
- 未覆盖需求：{list or 无}

## 修正记录

| 轮次 | 裁决 | 说明 |
|------|------|------|
| 1 | fail | 自动修正 {m} 条 |
| 2 | pass_with_warnings | … |
```

---

## JSON Schema（质检报告.json）

```json
{
  "schema_version": "1.0",
  "checked_at": "ISO8601",
  "version": "v2.7.0",
  "requirement_id": "chat-voice-input",
  "requirement_name": "Chat支持语音输入",
  "cases_json": "test-docs/v2.7.0/chat-voice-input/v2.7.0-Chat支持语音输入-测试用例.json",
  "verdict": "pass_with_warnings",
  "score": 86,
  "round": 1,
  "gates": {
    "G1": { "status": "pass", "detail": "覆盖率 97%" },
    "G2": { "status": "pass", "detail": "" },
    "G8": { "status": "warn", "detail": "缺少录音权限拒绝后的 UI 态" }
  },
  "must_fix": [],
  "suggestions": [
    {
      "dimension": "Interaction",
      "requirement_ref": "F3.2",
      "gap": "未覆盖 Android 权限永久拒绝引导",
      "draft_title": "永久拒绝麦克风权限时展示前往设置引导"
    }
  ],
  "stats": {
    "case_count": 31,
    "priority_distribution": { "P0": 4, "P1": 12, "P2": 11, "P3": 4 },
    "coverage_rate": "97%",
    "uncovered_requirements": []
  },
  "sources_checked": [
    "requirements/v2.7.0/chat-voice-input/sources.json"
  ]
}
```

`gates` 键必须包含 G1–G10；`status` 取 `pass` | `warn` | `fail`。

---

## 自动修正规则

仅在用户未禁止自动修正，且 `verdict=fail` 且缺口类型为以下之一时，允许**直接改 JSON 并重新 publish**：

- 写作规范（步骤/预期模糊、术语、优先级标错）
- 明显重复用例合并
- 遗漏的 **P2/P3** 级 EG 场景（有文档依据）

以下情况**只报告、不自动改 JSON**，交给用户或回到 `qa-doc-generator` Phase 5：

- 大范围需求理解偏差
- 需新增 >5 条用例才能达标
- 标签/平台策略与 Phase 2.5 决策冲突

修正后 `round` 递增，JSON 内保留上一轮 `must_fix` 的 `resolved: true` 备注（可选）。
