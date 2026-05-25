# 共享文档索引

本目录现在只保留**项目级共享文档**，不再承载 `qa-doc-generator` skill 的规则正文。

---

## 目录定位

- 根目录 `references/`
  - 放项目共享资料
  - 面向整个仓库，而不是某一个 skill
- `.cursor/skills/qa-doc-generator/references/`
  - 放 `qa-doc-generator` 的规则、解析、交互、学习等 skill 专属文档
  - 这是当前测试生成 skill 的权威规则目录

---

## 当前保留文档

- `DOCS-INDEX.md`
  - 共享文档总入口
  - 说明根目录 `references/` 与 skill 文档目录的职责边界
- `PROJECT-BACKGROUND.md`
  - 项目业务背景、行业语境、长期稳定的业务口径
  - 适合被多个 skill 共用
- `REQUIREMENTS-STRUCTURE.md`
  - `requirements/`、`test-docs/`、`tmp/` 的项目级结构规范
  - 适合被多个 skill 共用
- `templates/requirement-package/`
  - 新建需求包时的默认骨架可复制文件（`README.md`、`meta.json`、`sources.json`、`design/figma-links.md`）
  - 使用说明见该目录下 `TEMPLATE.md`

---

## 维护建议

- 若是测试生成规则、解析策略、交互模板、优先级规则，请维护到 `.cursor/skills/qa-doc-generator/references/`
- 若是仓库级目录规范、通用业务背景、多个 skill 都会复用的说明，才放在根目录 `references/`
