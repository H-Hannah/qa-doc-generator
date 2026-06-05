# Skill 文档索引

本文件用于说明 `qa-doc-generator` skill 内部文档的分层结构，帮助后续维护时快速定位“应该去哪改”。

---

## 核心入口

- `../SKILL.md`
  - 主流程规范
  - 定义生成阶段、检查点、输出要求、记忆更新逻辑
- `../../../../README.md`
  - 用户上手说明
  - 面向使用者，而不是规则维护者

---

## 目录分层

- `rules/`
  - 通用规则、功能规则、领域规则及其索引
- `analysis/`
  - 需求解析、测试设计、场景模块化、测试视角分析
- `output/`
  - 交互模板、优先级、追溯、输出模式
- `memory/`
  - 记忆文件结构与学习闭环

---

## rules

- `rules/GENERAL-CASE-RULES.md`
  - 所有测试用例必须遵守的通用规则
- `rules/GENERIC-FUNCTION-RULES.md`
  - 列表、输入框、按钮、上传、导入导出等通用功能规则
- `rules/DOMAIN-RULES-INDEX.md`
  - 领域规则索引、触发条件与接入方式
- `rules/domain-rules/*.md`
  - 领域专项规则文件
- `rules/BUSINESS-RULES.md`
  - 规则导航与兼容说明

---

## analysis

- `analysis/DOCUMENT-SOURCE-ANALYSIS.md`
  - 按 PRD、技术文档、UI、图片等来源提取可测信息
- `analysis/PARSING-RULES.md`
  - 需求结构识别与场景提取规则
- `analysis/TEST-DESIGN-METHODS.md`
  - EP / BVA / ST / EG 方法说明
- `analysis/TESTING-PERSPECTIVE-ANALYSIS.md`
  - 先做测试分析，再写测试用例
- `analysis/SCENARIO-MODULE-ORGANIZATION.md`
  - 复杂页面按“场景模块 -> 测试维度 -> 用例”组织输出

---

## output

- `output/INTERACTION-PATTERNS.md`
  - 检查点与用户交互模式
- `output/OUTPUT-MODES.md`
  - 业务评审模式 / QA 执行模式
- `output/TEST-PRIORITY.md`
  - 优先级与回归分类
- `output/TRACEABILITY.md`
  - 需求追溯矩阵与覆盖率计算
- `output/CASE-QUALITY-GATE.md`
  - 生成 Phase 2.8 / 质检 Phase 3.5 共用门禁 G1–G10

---

## 关联 Skill

- `../qa-case-checker/SKILL.md`
  - 发布后质检；闭环见 generator Phase 3.5
- `../qa-case-checker/references/CHECK-WORKFLOW.md`
- `../qa-case-checker/references/REVIEW-OUTPUT.md`

---

## memory

- `memory/MEMORY-INTEGRATION.md`
  - P0：`load-context`、`publish` 自动记账的必调时机
- `memory/MEMORY-SCHEMA.md`
  - `.memory/` 数据结构与脚本示例
- `memory/LEARNING-RULES.md`
  - 用户反馈、术语、偏好的学习与沉淀方式

---

## 共享文档

以下文档不再在 skill 内重复保存，统一以仓库根目录为准：

- `../../../../references/DOCS-INDEX.md`
- `../../../../references/PROJECT-BACKGROUND.md`
- `../../../../references/REQUIREMENTS-STRUCTURE.md`
