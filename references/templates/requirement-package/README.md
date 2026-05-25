# 〈需求名称〉

## 基本信息

- 版本：`vX.Y.Z`
- requirement_id：`〈英文 kebab-case 目录名〉`
- requirement_name：`〈业务可读名称〉`

## 资料结构

- `product/`（可选）
  - PRD、业务说明 Markdown
- `tech/`（可选）
  - 技术方案、接口说明 Markdown
- `design/`
  - `figma-links.md`：Figma 链接与 node-id
  - `interaction-summary.md`（可选）：交互摘要
- `sources.json`
  - 当前需求包资料清单（**建议包含本 README.md**，以便启用 `sources.json` 时仍加载索引）
- `meta.json`
  - 当前需求包元数据

## 对应输出目录

- `test-docs/vX.Y.Z/〈requirement_id〉/`
