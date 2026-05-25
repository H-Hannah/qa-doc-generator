# 需求目录结构规范

本文件定义 `requirements/`、`test-docs/` 与 `tmp/` 的推荐组织方式，以及如何通过 `sources.json` 显式声明版本资料、需求包资料和外部资料来源。

---

## 目标

当需求文档不再平铺在 `requirements/` 根目录，而是按版本管理甚至按“版本 -> 需求包”管理时，必须保证：

- 一次生成只基于**一个版本目录**
- 在一个版本目录内，一次生成只基于**一个需求包**
- 禁止跨版本混读
- 禁止同一轮生成中混读多个独立需求包
- 外部工程资料必须显式声明，不能靠 AI 自行扫描其他目录
- 本次生成所使用的资料来源必须可追溯
- 输出目录与文件命名能清晰追溯到“版本 + 需求”

---

## 推荐目录结构

### 基础版：仅按版本组织

```text
requirements/
  v1.0.0/
    sources.json
    product/
      prd.md
      changelog.md
    design/
      figma-links.md
      login.png
    tech/
      tech-design.md
  v1.1.0/
    sources.json
    product/
      prd.md
    design/
      figma-links.md
    tech/
      tech-design.md
```

说明：

- `requirements/` 下每个一级子目录视为一个版本目录
- 一次生成只读取一个版本目录
- 版本目录内可按 `product/`、`design/`、`tech/` 分类组织文件
- 若版本目录中存在 `sources.json`，优先按清单读取资料

### 推荐版：版本下按需求包组织

当一个版本中包含多个独立需求时，推荐使用“版本 -> 需求包”结构：

```text
requirements/
  v2.6.3/
    README.md
    alpha-home-redesign/
      README.md
      meta.json
      sources.json
      product/
        V2.6.3-Alpha首页重构.md
      design/
        figma-links.md
        interaction-summary.md
      tech/
        Alpha-Eds-Picks-技术方案.md
    earnings-module/
      README.md
      meta.json
      sources.json
      product/
        V2.6.3-财报模块优化.md
      design/
        figma-links.md
      tech/
        earnings-tech.md
```

说明：

- `v2.6.3/` 仍然是版本目录
- `alpha-home-redesign/`、`earnings-module/` 等二级子目录视为**需求包**
- 每个需求包只承载一个相对独立的需求主题
- 一次生成只读取一个需求包，不混读同版本下其他需求包
- 若版本目录下存在多个需求包且用户未指定，应先询问用户选择需求包

---

## 默认需求包骨架（强烈建议）

与仓库内 **`v2.6.5/package-change-upgrade`** 等包保持一致：每个需求包目录下用少量「基础信息」文件固定入口，便于人类浏览与 Agent 稳定读取。

### 目录示意

```text
requirements/
  vX.Y.Z/
    README.md                         # 版本索引：列出本版本下各需求包及清单路径
    <requirement-id>/
      README.md                       # 需求包索引：基本信息、资料结构、对应 test-docs 路径
      meta.json                       # 元数据（version / requirement_id / requirement_name / status 等）
      sources.json                    # 资料清单（相对或绝对路径）
      design/
        figma-links.md                # Figma 链接与 node-id（暂无链接可写占位说明）
        interaction-summary.md        # 交互摘要（可选，也可在 sources 中 required: false）
      product/                        # 可选：PRD、业务说明等 Markdown
      tech/                           # 可选：技术方案、接口说明等 Markdown
```

### 各文件职责

| 文件 / 目录 | 职责 |
|-------------|------|
| `README.md`（需求包根） | **需求解读入口**：标题用 `requirement_name`；固定小节建议为「基本信息」「资料结构」「对应输出目录」；不写长 PRD 正文时可指向 `product/` 内文件。 |
| `meta.json` | 与 `sources.json` 同级的稳定标识；建议与 `sources.json` 中的 `requirement_id` / `requirement_name` 一致。 |
| `sources.json` | 唯一权威资料清单；**建议将 `README.md` 纳入 `sources`**（如 `type: product`，`label: 需求包索引`），保证启用清单模式时也会加载索引说明。 |
| `design/` | 设计侧链接与交互整理，与 PRD 解耦。 |
| `product/`、`tech/` | 有则纳入 `sources.json`；无则可省略整个目录。 |

### 用户通过对话输入 / 附件提供需求时的约定

当用户在输入框中 **@ 文件、粘贴路径或上传 PRD/设计说明**，且目标尚未在 `requirements/` 中落盘时，Agent **默认**应：

1. 与用户确认或推断 **版本号** `vX.Y.Z`、**requirement_id**（目录名，建议英文 kebab-case）、**requirement_name**（中文或业务可读名）。
2. 在 `requirements/vX.Y.Z/<requirement-id>/` 下按上表创建骨架；可复制 `references/templates/requirement-package/` 下模板再改字段。
3. 将本次用户提供的 Markdown / 图片等文件放入合适子路径（主 PRD 建议 `product/`，技术稿 `tech/`），并在 `sources.json` 中逐条登记，`path` 优先使用**需求包内相对路径**。
4. 维护需求包根目录 `README.md` 中的「资料结构」列表，使其与真实目录一致。

### 用户自行在文件夹中添加文件时

若需求包目录 **已存在** 且用户**未**维护 `sources.json`（或暂时删除清单）：

- 仍适用既有规则：当前读取单元下 **不存在** `sources.json` 时，回退为读取该目录（及子目录）内全部 **`.md` 与常见图片**，再进入需求分析与用例编写。
- 一旦用户补写 `sources.json`，则恢复为**仅按清单读取**，不再默认全盘扫描，避免误读无关文件。

---

## 输出目录推荐结构

推荐将生成产物按“版本 -> 需求包”组织在 `test-docs/` 中：

```text
test-docs/
  v2.6.3/
    alpha-home-redesign/
      v2.6.3-alpha首页重构-测试用例.json
      v2.6.3-alpha首页重构-测试用例.md
      v2.6.3-alpha首页重构-测试分析.md
      v2.6.3-alpha首页重构-测试用例.xmind
      v2.6.3-alpha首页重构-测试用例.xlsx
      v2.6.3-alpha首页重构-追溯矩阵.md
    earnings-module/
      v2.6.3-财报模块优化-测试用例.json
      v2.6.3-财报模块优化-测试分析.md
      v2.6.3-财报模块优化-测试用例.xmind
```

规则：

- 一个需求包对应一组独立输出
- 输出目录名建议使用稳定的需求包 ID
- 输出文件名建议使用“版本号 + 需求名称 + 文档类型”
- 不推荐继续把所有版本、所有需求的产物平铺在 `test-docs/` 根目录

---

## 临时草稿目录推荐结构

推荐仅在需要保留历史草稿或中间版本时，按“版本 -> 需求包”组织在 `tmp/` 中：

```text
tmp/
  v2.6.3/
    alpha-home-redesign/
      cases_20260410153555.json
    earnings-module/
      cases_20260410162000.json
```

规则：

- `tmp/` 不再用于保存当前正式产物
- 正式 JSON 产物应与 `.md`、`.xmind` 一起落在 `test-docs/<版本号>/<requirement_id>/`
- `tmp/` 仅用于保留历史草稿或本轮中间版本
- 若本轮尚未确定版本号或需求名称，可先使用 `tmp/cases_<时间戳>.json` 作为生成中间文件
- 若需要保留草稿，建议按原始时间戳文件名归档，便于回溯每轮生成
- `generation-history.json` 中的 `json_snapshot` 应优先记录 `test-docs/` 下的正式 JSON 产物路径

---

## 版本选择规则

- 若用户明确指定版本，则读取指定版本目录
- 若 `requirements/` 下只有一个版本目录，则自动读取该目录
- 若存在多个版本目录且用户未指定，则应询问用户选择版本
- 禁止同时读取多个版本目录的文档

### 需求包选择规则

在已经确定版本目录后，继续按以下规则确定本次要读取的需求包：

- 若用户明确指定需求包，则读取该需求包
- 若版本目录下只有一个需求包，则自动读取该需求包
- 若版本目录下存在多个需求包且用户未指定，则应询问用户选择需求包
- 若版本目录下没有需求包，再回退为直接读取该版本目录中的资料

---

## `sources.json` 作用

`sources.json` 是当前读取单元的资料清单。

- 在基础版结构下，它是**版本资料清单**
- 在推荐版“版本 -> 需求包”结构下，它是**需求包资料清单**

用于显式声明：

- 当前读取单元有哪些本地资料
- 哪些资料来自其他工程
- 每份资料的类型与标签
- 哪些资料是必需的

若存在 `sources.json`，读取优先级为：

1. 先解析 `sources.json`
2. 再按其中列出的路径加载文件
3. 不再默认扫描当前读取单元下的所有文件

若不存在 `sources.json`，才回退到扫描当前读取单元下的 `.md` 和图片文件。

---

## `sources.json` 示例

```json
{
  "version": "v1.2.0",
  "requirement_id": "alpha-home-redesign",
  "requirement_name": "Alpha首页重构",
  "sources": [
    {
      "type": "product",
      "label": "主PRD",
      "path": "product/prd.md",
      "required": true
    },
    {
      "type": "tech",
      "label": "后端技术方案",
      "path": "/Users/nancy/local_project/other-project/docs/v1.2.0/tech/tech-design.md",
      "required": true
    },
    {
      "type": "design",
      "label": "Figma链接说明",
      "path": "design/figma-links.md",
      "required": false
    }
  ]
}
```

---

## 字段说明

| 字段 | 必填 | 说明 |
|------|------|------|
| `version` | ✅ | 当前版本号，如 `v1.2.0` |
| `requirement_id` | 推荐 | 需求包唯一标识，如 `alpha-home-redesign` |
| `requirement_name` | 推荐 | 需求名称，用于输出命名，如 `Alpha首页重构` |
| `sources` | ✅ | 资料列表 |
| `type` | ✅ | 资料类型，建议使用 `product` / `tech` / `design` / `image` |
| `label` | ✅ | 展示名称，便于预览和追溯 |
| `path` | ✅ | 文件路径，可为当前读取单元内相对路径或绝对路径 |
| `required` | ✅ | 是否为必需资料 |

---

## 路径规则

- 相对路径：相对于当前读取单元解析
  - 基础版：相对于版本目录
  - 推荐版：相对于需求包目录
- 绝对路径：允许指向其他工程中的资料文件
- 只允许读取 `sources.json` 中显式声明的外部路径
- 禁止根据自然语言描述自行扫描其他工程目录

---

## `meta.json`（每个需求包推荐必备）

当一个版本内存在多个需求包时，应在每个需求包下增加简洁的 `meta.json`，并与根目录 `README.md` 一起作为**人类可读入口**，用于稳定管理输出目录与文件命名。

示例：

```json
{
  "version": "v2.6.3",
  "requirement_id": "alpha-home-redesign",
  "requirement_name": "Alpha首页重构",
  "owner": "Arya",
  "status": "draft"
}
```

推荐用途：

- 确定输出目录
- 生成文件命名
- 记录历史生成信息
- 在多个需求包并存时帮助 AI 与用户快速确认目标需求

即使已在 `sources.json` 中提供 `requirement_id` 与 `requirement_name`，仍**推荐**保留 `meta.json` 与 `README.md`，与默认需求包骨架保持一致。

---

## 输出命名规则

推荐命名格式：

- 测试用例JSON：`v版本号-需求名称-测试用例.json`
- 测试用例Markdown：`v版本号-需求名称-测试用例.md`
- 测试用例：`v版本号-需求名称-测试用例.xmind`
- 测试分析：`v版本号-需求名称-测试分析.md`
- 追溯矩阵：`v版本号-需求名称-追溯矩阵.md`

示例：

- `v2.6.3-alpha首页重构-测试用例.xmind`
- `v2.6.3-alpha首页重构-测试分析.md`

建议：

- 目录名使用稳定的英文或拼音 `requirement_id`
- 文件名使用更贴近业务阅读的中文 `requirement_name`
- 若需求名称过长，可保留核心业务名，避免文件名冗长

---

## 读取失败处理

- 若 `required: true` 的资料不存在或无法读取，应在解析确认阶段高亮提示
- 若 `required: false` 的资料不存在，可提示后继续
- 若 `sources.json` 格式不合法，应停止自动读取并提示修正

---

## 与其他文档的关系

- 主流程中的读取与输出行为见 `.cursor/skills/qa-doc-generator/SKILL.md`
- 文档来源类型解释见 `.cursor/skills/qa-doc-generator/references/analysis/DOCUMENT-SOURCE-ANALYSIS.md`
- 历史记录字段见 `.cursor/skills/qa-doc-generator/references/memory/MEMORY-SCHEMA.md`
