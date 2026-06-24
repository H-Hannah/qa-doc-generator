# qa-doc-generator

自主学习型 QA 文档生成器，用于从需求文档、技术文档、UI 资料与截图中生成测试分析、测试用例与追溯产物。

## 简介

`qa-doc-generator` 通过 GitHub Copilot 与 Claude 驱动，面向测试分析与测试设计场景，支持从多来源资料中生成专业测试用例，并导出为 XMind 等结构化产物。核心能力：

- 4 种测试设计方法（EP/BVA/ST/EG）系统覆盖
- 通用规则 + 通用功能规则 + 领域规则三层自动触发
- 需求追溯矩阵 + 覆盖率自动计算
- 持久化记忆，越用越准
- 质量自检门禁，生成前拦截问题；发布后 `qa-case-checker` 二次审计（G1–G10）

## 适用场景

- 根据 PRD、技术方案、交互稿生成测试用例
- 对复杂页面按场景模块组织测试设计
- 为同一版本下的多个需求包分别沉淀测试产物
- 持续积累测试偏好、术语与历史生成经验

## 仓库说明

- 建议仓库名：`qa-doc-generator`
- 建议将 `requirements/` 与 `references/` 作为可追踪资产纳入版本管理
- `tmp/`、`test-docs/`、`.memory/` 默认视为生成产物或本地状态，已在 `.gitignore` 中忽略
- 若需要保留某次输出结果，建议将其作为发布物或单独样例目录管理，而不是长期堆积在默认输出目录

---

## 新人初始化

首次 clone 后，在仓库根目录只需执行一条命令：

```bash
./setup-qa-skills.sh
```

脚本会自动完成：

1. 拉取并初始化 `qa-skills/` submodule
2. 按 `.qa/qa-skills.lock` 检出团队锁定版本
3. 注册 `.cursor/skills/` 下的 BDD、Playwright、Figma、审计等技能入口
4. 创建 `bdd-docs/`、`test_ui_autotest/edgen/` 等必要目录并校验

执行成功后，重开 Cursor 并打开本仓库根目录，即可使用本仓库内置技能。

维护者升级 `qa-skills` 时使用：

```bash
./setup-qa-skills.sh --bump
```

更多说明见 `references/QA-SKILLS-INTEGRATION.md`。

---

## 两条常用工作流

### 默认路由规则

当用户没有明确指定 skill 时，按触发词自动选择工作流：

- 提到 `BDD` / `Gherkin` / `feature` / `.feature` / `bdd文件` / `BDD用例` 等 BDD 相关词语时，默认走 `qa-skills`：`test-bdd-prd` → `test-bdd-case` → `test-bdd-bdd`，产出到 `bdd-docs/<版本号>/<需求包或任务目录>/`
- 提到 `生成测试用例` / `完整测试用例` / `测试计划` / `测试报告` / `根据需求生成测试` / `分析这个 PRD` 等完整测试设计相关词语时，默认走本仓库 `qa-doc-generator`，产出到 `test-docs/`
- 如果用户明确指定 skill、产物格式或输出目录，以用户显式指定为准；如果一句话同时包含 BDD 和完整测试用例但目标不清，先确认再执行

### 结构化测试用例

适合从 PRD、技术方案、UI 资料生成测试分析、测试用例、追溯矩阵与 XMind 产物。

在 Cursor Chat 中输入：

```text
生成测试用例
```

默认产出目录：

```text
test-docs/<版本号>/<requirement_id>/
```

### BDD / Gherkin 用例

适合先做 PRD 规范分析，再生成 02 功能测试用例，最后转为 `.feature` 场景。

在 Cursor Chat 中按顺序使用：

```text
test-bdd-prd -> test-bdd-case -> test-bdd-bdd
```

默认工作目录：

```text
bdd-docs/<版本号>/<需求包或任务目录>/
```

---

## 快速开始

### 第一步：写入需求

推荐将需求资料按版本目录组织在 `requirements/` 下。若一个版本中包含多个独立需求，进一步推荐使用“版本 -> 需求包”结构。每个需求包中可以包含产品文档、技术方案、设计资料，以及一个可选的 `sources.json` 资料清单：

```text
requirements/
  v1.0.0/
    login-feature/
      sources.json
      product/
        prd.md
      design/
        figma-links.md
        login.png
      tech/
        tech-design.md
```

如果当前版本只有一个需求，也可以暂时直接在版本目录下放资料。但只要一个版本里会并行多个需求，建议尽快迁移到“版本 -> 需求包”模式，避免生成时混读。

最简单的产品文档示例：

```markdown
# 用户登录功能

## 需求描述
用户通过账号和密码登录系统。
...
```

也可以在版本目录中放入截图（`.png`、`.jpg` 等），工具会一并识别。

---

## 从图片生成测试用例

### 支持的使用场景

不是所有需求都有文字描述。很多时候需求来源是：

- **UI 设计稿**（Figma/蓝湖截图）
- **原型图**（Axure/墨刀截图）
- **流程图**（业务流程、状态机截图）
- **已有系统截图**（用于补充测试不完整的旧功能）
- **PRD 中的图表**（表格、规则说明截图）

这些图片可以**单独使用**，也可以**配合文字需求一起使用**（推荐）。

### 如何使用

将图片放入当前版本目录，与 `.md` 文件并列或放在 `design/` 子目录下：

```
requirements/
└── v1.0.0/
    ├── product/prd.md          ← 文字需求（可选）
    ├── design/login-ui.png     ← 登录页设计稿
    ├── design/checkout-flow.jpg
    └── design/rules-table.png
```

然后和往常一样触发生成即可：

```
生成测试用例
```

工具会读取当前版本目录中的图片，并与文字需求合并后一起分析。

### 支持的图片格式

`.png` / `.jpg` / `.jpeg` / `.gif` / `.webp` / `.bmp` / `.svg`

### 工具从图片中识别什么

| 图片类型 | 工具识别内容 | 生成的用例方向 |
|---------|------------|-------------|
| UI 设计稿 | 页面元素、输入框、按钮、状态、提示文案 | 表单验证、交互反馈、空态/错误态展示 |
| 流程图 | 分支条件、步骤顺序、异常路径 | 基本流、备选流、异常流（场景法 ST） |
| 原型图 | 页面跳转关系、弹窗触发条件 | 页面间跳转用例、弹窗交互用例 |
| 规则表格截图 | 枚举值、条件组合、限制规则 | 等价类（EP）+ 边界值（BVA）用例 |

### 图文结合的最佳实践

单纯图片能生成用例，但**图 + 文字结合效果最好**：

- 文字需求：描述业务规则、验收标准、数据格式
- 图片：直观展示 UI 状态、流程分支、数据关系

```text
requirements/
  v1.0.0/
    product/prd.md
    design/ui-design.png
```

工具会自动将两者交叉对照，补全单独依赖任何一方都可能遗漏的用例。

### 注意事项

- 图片文件名建议有语义（如 `login-page.png`），便于工具在解析摘要中显示来源
- 图片分辨率过低或内容模糊时，识别准确率会下降，建议使用清晰截图
- 纯图片模式（无 `.md` 文件）可以使用，但建议至少在 `requirement.md` 中写几行背景说明，帮助工具理解业务上下文

### 第二步：触发生成

在 Copilot Chat 中输入任意触发词：

```
生成测试用例
```

```
根据需求生成测试
```

```
分析这个 PRD，生成测试
```

### 第三步：按提示操作

工具采用**快速模式**，大部分步骤自动执行，仅在以下两个检查点暂停：

| 检查点 | 发生时机 | 需要你做什么 |
|--------|---------|-------------|
| **解析确认** | 解析完成后 | 确认识别到的模块和需求数量；首次使用时选择适用端（PC/APP 等） |
| **生成预览** | 生成前 | 确认用例数量和质量统计，回车继续 |

生成时，系统会按以下顺序自动应用规则：

1. `GENERAL-CASE-RULES.md`：所有用例都必须遵守
2. `GENERIC-FUNCTION-RULES.md`：按列表、按钮、上传等功能类型自动补充
3. `DOMAIN-RULES-INDEX.md`：按业务特征自动触发领域专项规则

当前已内置首个领域规则：`membership-payment`（会员 / 支付 / 退款）。
同时，系统会在内部执行 `TESTING-PERSPECTIVE-ANALYSIS.md` 中定义的测试视角分析框架，再进入场景划分和用例生成。

若 `requirements/` 下存在多个版本目录且你没有指定版本，系统会先让你选择本次要分析的版本。

### `sources.json` 外部资料清单

如果某个版本目录或需求包目录中的产品、技术或设计资料来自其他工程，推荐在当前读取单元下放一个 `sources.json` 文件，显式声明需要读取的文件：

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
    }
  ]
}
```

规则说明：

- 若存在 `sources.json`，系统优先按清单读取资料
- 允许相对路径和绝对路径
- 绝对路径可指向其他工程中的文档
- 不会自动扫描 `sources.json` 之外的外部目录
- 推荐补充 `requirement_id` 与 `requirement_name`，便于系统生成输出目录和文件名

### 第四步：获取结果

生成完成后，正式产物推荐保存在：

```
test-docs/<版本号>/<requirement_id>/
```

推荐命名格式：

```text
v版本号-需求名称-测试用例.json
v版本号-需求名称-测试用例.md
v版本号-需求名称-测试用例.xmind
v版本号-需求名称-测试分析.md
v版本号-需求名称-追溯矩阵.md
```

例如：

```text
test-docs/v2.6.3/alpha-home-redesign/
  v2.6.3-alpha首页重构-测试用例.json
  v2.6.3-alpha首页重构-测试用例.md
  v2.6.3-alpha首页重构-测试用例.xmind
  v2.6.3-alpha首页重构-测试分析.md
```

其中：

- `.json` 是结构化正式产物，便于脚本、研发或后续自动化处理直接读取
- `.md` 适合研发、评审和代码仓库直接阅读
- `.xmind` 适合按树结构查看完整测试用例层级

`tmp/` 建议只用于保留历史草稿或中间版本：

```text
tmp/<版本号>/<requirement_id>/
```

例如：

```text
tmp/v2.6.3/alpha-home-redesign/
  cases_20260410153555.json
```

如需手动将时间戳临时文件归档为历史草稿，可执行：

```bash
python3 scripts/archive_cases.py \
  --project . \
  --input "tmp/cases_20260410160000.json" \
  --version "v2.6.3" \
  --requirement-id "alpha-home-redesign" \
  --requirement-name "alpha首页重构"
```

如需将一份结构化 JSON 一次性发布为正式产物，可执行：

```bash
python3 scripts/publish_test_artifacts.py \
  --project . \
  --input "tmp/cases_20260410160000.json" \
  --version "v2.6.3" \
  --requirement-id "alpha-home-redesign" \
  --requirement-name "alpha首页重构" \
  --title "v2.6.3 Alpha 首页重构"
```

---

## 目录结构

```
generate-test-cases/
├── setup-qa-skills.sh      ← 新人一键初始化 / 同步 qa-skills
├── .qa/
│   ├── env.sh              ← 本仓 QA 环境变量
│   ├── qa-skills.lock      ← 团队锁定的 qa-skills commit
│   └── playwright.config.json
├── qa-skills/              ← 外部 QA 技能 submodule（勿直接改）
├── .cursor/
│   └── skills/
│       ├── qa-doc-generator/    ← 生成用例（Phase 1–3）
│       │   ├── SKILL.md
│       │   └── references/      ← analysis / rules / output / memory
│       ├── qa-case-checker/     ← 发布后质检（Phase 3.5，默认自动）
│       │   ├── SKILL.md
│       │   └── references/      ← CHECK-WORKFLOW / REVIEW-OUTPUT
│       └── test-bdd-*           ← qa-skills 注册的 BDD 技能 symlink
├── requirements/          ← 📝 将需求文档放在这里
│   └── v1.0.0/
│       └── login-feature/
│           ├── sources.json
│           ├── product/
│           ├── design/
│           └── tech/
├── test-docs/             ← 📦 结构化测试用例产物
│   └── v1.0.0/
│       └── login-feature/
├── bdd-docs/              ← 🥒 BDD / Gherkin 工作目录（按版本归档）
│   └── v1.0.0/
│       └── login-feature/
├── test_ui_autotest/      ← Playwright 自动化预留目录
├── tmp/                   ← 🗂  历史草稿 / 中间版本（可选保留）
│   └── v1.0.0/
│       └── login-feature/
├── scripts/               ← 工具脚本（无需手动操作）
│   ├── archive_cases.py
│   ├── publish_test_artifacts.py
│   ├── generate_markdown_cases.py
│   ├── generate_xmind.py
│   ├── generate_excel.py
│   └── memory_manager.py
├── references/            ← 项目共享文档目录（非 skill 规则正文）
│   ├── DOCS-INDEX.md
│   ├── PROJECT-BACKGROUND.md
│   └── REQUIREMENTS-STRUCTURE.md
├── .memory/               ← 持久化记忆（自动生成，勿手动修改）
├── SKILL.md               ← 根目录兼容入口（真实 skill 已迁至 .cursor/skills/）
└── CLAUDE.md              ← Claude CLI 入口
```

说明：

- `.cursor/skills/qa-doc-generator/references/` 是测试生成 skill 的权威规则目录，并已按 `analysis/`、`rules/`、`output/`、`memory/` 分层
- `qa-skills/` 通过 submodule 引入；日常同步执行 `./setup-qa-skills.sh`，不要手动维护 `.cursor/skills/` 下的 symlink
- 生成并发布用例后，默认执行 `qa-case-checker` 质检闭环，门禁标准见 `qa-doc-generator/references/output/CASE-QUALITY-GATE.md`；产物含 `*-质检报告.md/json`
- 根目录 `references/` 只保留多个 skill 可能共用的项目级共享文档

---

## 适用端（标签）说明

工具会在首次生成时询问测试用例适用的端，可选：

| 编号 | 选项 |
|------|------|
| 1 | PC |
| 2 | APP |
| 3 | C端 |
| 4 | PC, APP |
| 5 | 小程序 |
| 6 | 其他（自定义） |

你的选择会被记住，下次生成同类需求时自动使用，无需重复选择。

**提示**：若需求文档中已写明适用端（如 `tag只适用于PC端`），工具会直接读取，不会再询问。

---

## 记忆系统

首次运行后，项目根目录会自动生成 `.memory/` 文件夹：

```
.memory/
├── project-context.json      # 项目上下文
├── user-preferences.json     # 你的偏好（标签、步骤粒度等）
├── terminology.json          # 领域术语库
├── generation-history.json   # 历史生成记录
└── ambiguity-decisions.json  # 歧义处理决策
```

**记忆的作用**（P0 已由脚本接线）：
- **发布即记账**：`publish_test_artifacts.py` 自动更新 `generation-history`
- **生成前加载**：`memory_manager.py --action load-context`（见 `.cursor/skills/qa-doc-generator/references/memory/MEMORY-INTEGRATION.md`）
- 自动复用标签偏好、歧义决策、历史遗漏场景（`common_gaps`）

### 新增领域规则

后续新增业务领域时，推荐按以下方式扩展：

1. 优先在 `.cursor/skills/qa-doc-generator/references/rules/domain-rules/` 下新增领域规则文件
2. 在 `.cursor/skills/qa-doc-generator/references/rules/DOMAIN-RULES-INDEX.md` 中登记触发关键词和命中信号
3. 参考 `.cursor/skills/qa-doc-generator/references/rules/domain-rules/TEMPLATE.md` 编写规则结构
4. 保持所有领域规则都建立在通用规则之上，不单独覆盖通用规则

如果你在维护文档体系本身，建议先看：

- `.cursor/skills/qa-doc-generator/references/DOCS-INDEX.md`
- `references/REQUIREMENTS-STRUCTURE.md`

### 记忆管理命令

在 Copilot Chat 中直接输入：

```
查看偏好          # 查看当前保存的用户偏好
更新术语表        # 手动维护领域术语
清除记忆          # 重置所有记忆（慎用）
```

---

## 反馈与学习

生成后，你可以对结果直接提出修改意见，工具会自动学习：

| 你说的 | 工具做的 |
|--------|---------|
| "这条用例逻辑不对" | 重新生成 + 记录歧义模式 |
| "P2 太多了" | 询问是否调整默认优先级分布 |
| "还缺并发场景" | 增补用例 + 记录为常见遗漏 |
| "这里应该叫 XXX" | 询问是否写入术语表 |
| "步骤太细，合并一下" | 询问是否记住粒度偏好 |

---

## 生成质量说明

每次生成前，工具会自动进行以下 7 项质量检查，任一不通过则先修正再输出：

- 需求覆盖率 ≥ 95%
- 每条需求至少关联 1 种设计方法
- P0 占比 10–15%，P1 占比 30–40%，整体优先级分布合理
- 步骤明确可执行、预期结果可验证
- 无需求文档之外编造的场景
- 术语与需求文档保持一致
- 无语义重复用例

---

## 常见问题

**Q: 一个版本里有多个需求，应该怎么放？**  
A: 推荐使用 `requirements/<版本号>/<需求包>/` 结构。一次生成只针对一个需求包，避免多个需求资料混读。

**Q: `test-docs/` 应该怎么管理才清晰？**  
A: 推荐与输入结构对应，使用 `test-docs/<版本号>/<需求包>/`。同一个需求的测试分析、测试用例、追溯矩阵放在同一个目录里。

**Q: 输出文件应该怎么命名？**
A: 推荐成套输出，例如 `v版本号-需求名称-测试用例.md`、`v版本号-需求名称-测试用例.xmind`、`v版本号-需求名称-测试分析.md`。例如 `v2.6.3-alpha首页重构-测试用例.md`、`v2.6.3-alpha首页重构-测试用例.xmind`。

**Q: 能否在需求文档里放截图？**  
A: 支持。将 `.png`、`.jpg`、`.jpeg`、`.gif`、`.webp`、`.bmp`、`.svg` 放在 `requirements/` 目录下即可，无需额外配置。工具支持 UI 设计稿、流程图、原型图、规则表格截图等多种图片类型，详见「从图片生成测试用例」章节。

**Q: 生成的 XMind 文件打开是空的？**  
A: 确认 Python 3 已安装，且 `scripts/generate_xmind.py` 的依赖已就绪。可以在终端运行 `python3 --version` 检查。

**Q: 如何重新生成同一份需求？**  
A: 直接再次触发"生成测试用例"，会以新时间戳生成新文件，不会覆盖历史结果。

**Q: 怎么让工具记住我的偏好？**  
A: 在反馈阶段直接说明（如"步骤细一点"），工具会询问是否持久化，确认后下次自动生效。

---

## 环境要求

- Python 3（用于运行生成脚本）
- GitHub Copilot Chat（VS Code 插件）
- XMind（查看生成结果，可选）
