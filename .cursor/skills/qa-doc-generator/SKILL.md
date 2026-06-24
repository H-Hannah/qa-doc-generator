---
name: qa-doc-generator
description: 自主学习型 QA 文档生成器。从需求文档、技术文档、UI 资料与截图生成测试分析、测试用例与追溯产物，支持通用规则、功能规则、领域规则自动触发，以及持久化记忆和持续学习。当用户提到"生成测试用例"、"根据需求生成测试"时触发。
compatibility: Requires Python 3
---

# 根据需求生成测试用例

从需求、技术、UI 与截图资料中自动生成专业测试用例，具备深度解析、规则分层、质量自检、自主学习能力。

## 默认工作流路由

当用户没有明确指定 skill 时，先判断触发词再进入生成流程：

- 提到 `BDD` / `Gherkin` / `feature` / `.feature` / `bdd文件` / `BDD用例` 等 BDD 相关词语时，默认不要使用本 skill，改走 `qa-skills` 链路：`test-bdd-prd` → `test-bdd-case` → `test-bdd-bdd`，产出到 `bdd-docs/<版本号>/<需求包或任务目录>/`
- 提到 `生成测试用例` / `完整测试用例` / `测试计划` / `测试报告` / `根据需求生成测试` / `分析这个 PRD` 等完整测试设计相关词语时，默认使用本 skill，产出到 `test-docs/`
- 用户明确指定 skill、产物格式或输出目录时，以用户显式指定为准；若同一句同时包含 BDD 与完整测试用例但目标不清，先澄清再执行

## 核心能力

- **深度解析**：4 种测试设计方法（EP/BVA/ST/EG）系统性覆盖需求
- **规则分层**：通用用例规则始终生效，功能规则与领域规则按特征自动追加
- **质量内建**：覆盖率验证 + 优先级分布检查 + 自检门禁，生成前拦截缺陷
- **质检闭环**：发布用例后默认调用 `qa-case-checker`（Phase 3.5），共用 [CASE-QUALITY-GATE.md](references/output/CASE-QUALITY-GATE.md) 门禁标准
- **需求追溯**：自动建立需求↔用例双向追溯矩阵，量化覆盖率
- **自主学习**：持久化记忆 + 历史趋势分析 + 歧义决策复用，越用越准
- **交互式确认**：快速模式，关键节点人工把关

## 质量标准

生成的测试用例必须满足以下 7 维度（Phase 2.8 质量预审时逐项检查）：

| 维度 | 标准 | 检查方式 |
|------|------|----------|
| **需求覆盖** | 每条需求至少关联 1 条用例，覆盖率 ≥ 95% | 追溯矩阵计算 |
| **方法覆盖** | 每条需求至少使用 1 种设计方法，复杂需求 ≥ 2 种 | 方法分布统计 |
| **优先级分布** | P0: 10-15%, P1: 30-40%, P2: 30-40%, P3: 10-20% | 分布比例检查 |
| **步骤可执行** | 每条用例的步骤明确、可操作，预期结果可验证 | AI 自检 |
| **无需求外编造** | 所有用例来源于需求文档，不凭空编造场景 | 追溯关系验证 |
| **术语一致** | 用例中使用的术语与需求文档、`terminology.json` 一致 | 术语对照 |
| **无冗余重复** | 不同设计方法产生的用例无语义重复；已覆盖的验证目标不得以不同数据状态为由重复生成 | 去重扫描 |

> 上表对应门禁 **G1–G7**；发布后的 **G8–G10**（交互/后端/异常）与裁决规则见 [CASE-QUALITY-GATE.md](references/output/CASE-QUALITY-GATE.md)，由 `qa-case-checker` 在 Phase 3.5 执行。

## 交互模式

详见 [INTERACTION-PATTERNS.md](references/output/INTERACTION-PATTERNS.md)

采用**快速模式**：回车继续，仅在发现问题或异常时询问用户。

### 交互检查点

| 检查点 | 阶段 | 行为 |
|--------|------|------|
| 解析确认 | Phase 2.5 | 摘要 + 有问题时询问 |
| 歧义处理 | Phase 2.6 | 仅关键歧义 |
| 生成预览 | Phase 2.8 | 统计数据 |
| 质检确认 | Phase 3.5 | 展示 verdict；`fail` 且复验耗尽时询问是否带警告交付 |

## 测试设计方法

> 详细定义与示例见 [TEST-DESIGN-METHODS.md](references/analysis/TEST-DESIGN-METHODS.md)

**4 种方法按序叠加使用**：

```
EP 等价类划分 → BVA 边界值分析 → ST 场景法 → EG 错误推测
```

| 方法 | 核心动作 | 触发条件 |
|------|---------|---------|
| **EP 等价类** | 划分有效/无效等价类，无效类单独覆盖 | 有输入范围、格式、枚举约束 |
| **BVA 边界值** | 测试上点、离点、内点 | 有数值/长度/时间边界 |
| **ST 场景法** | 基本流→备选流→异常流各生成用例 | 涉及多步骤业务流程 |
| **EG 错误推测** | 补充特殊字符、极端值、并发场景 | 高风险模块、历史缺陷多 |

## 规则分层

生成测试用例时，必须按以下顺序应用规则：

1. **通用用例规则**：始终生效，定义所有用例都必须满足的编写与质量要求，见 [GENERAL-CASE-RULES.md](references/rules/GENERAL-CASE-RULES.md)
2. **通用功能规则**：按需求涉及的功能类型追加，如列表、输入框、按钮、上传、导入导出等，见 [GENERIC-FUNCTION-RULES.md](references/rules/GENERIC-FUNCTION-RULES.md)
3. **领域专项规则**：按业务关键词与语义信号自动触发，如会员/支付/退款等，见 [DOMAIN-RULES-INDEX.md](references/rules/DOMAIN-RULES-INDEX.md)

规则应用原则：

- **业务内容以需求原文为准**：功能事实、业务口径、验收条件优先来自需求文档
- **质量与写作底线由通用用例规则约束**
- **通用功能规则与领域专项规则仅做补充**，不得覆盖需求原文，也不得突破通用用例规则

## 需求追溯与覆盖率

> 详细规范见 [TRACEABILITY.md](references/output/TRACEABILITY.md)

- **需求ID**：自动识别 `REQ-xxx`、`F1.2`、`US_042`、`PROJ-123` 等模式；无ID时生成 `MOD_{缩写}_{序号}`
- **双向追溯**：需求→用例 + 用例→需求，Phase 2.8 输出覆盖率统计
- **覆盖率目标**：≥ 95%，未覆盖需求在预览中高亮警告

## 优先级与回归分类

> 详细规则见 [TEST-PRIORITY.md](references/output/TEST-PRIORITY.md)

| 级别 | 来源 | 回归集 |
|------|------|--------|
| **P0** 核心 | 基本流用例 | 冒烟测试（每次构建） |
| **P1** 主要 | 备选流 + 边界值 | 核心回归（每日/提测） |
| **P2** 次要 | 异常流 + 错误推测 | 全量回归（发版前） |
| **P3** 边缘 | 边缘错误推测 | 全量回归（发版前） |

## .memory 记忆系统

> 完整 Schema 定义见 [MEMORY-SCHEMA.md](references/memory/MEMORY-SCHEMA.md)

Skill 在项目中创建 `.memory/` 文件夹，存储跨会话学习数据：

```
.memory/
├── project-context.json      # 项目上下文（路径、名称）
├── terminology.json          # 领域术语库（自动学习 + 手动补充）
├── generation-history.json   # 生成历史（质量趋势分析）
├── user-preferences.json     # 用户偏好（交互模式、默认标签）
└── ambiguity-decisions.json  # 歧义决策记录（避免重复询问）
```

**核心机制**（P0 脚本接线见 [MEMORY-INTEGRATION.md](references/memory/MEMORY-INTEGRATION.md)）：
- **发布即记账**：`publish_test_artifacts.py` 成功后自动 `record_from_publish` 写入 `generation-history.json`
- **生成前加载**：Phase 2 开始前必须执行 `memory_manager.py --action load-context`
- 歧义处理决策写入 `ambiguity-decisions.json`，后续相似歧义自动复用
- 用户修正的术语、偏好通过 Phase 5 / `set-pref` 持久化

## Workflow

### Phase 0: 项目初始化（首次运行）
1. 检测项目结构（扫描 `requirements/`、`test-docs/` 等目录）
2. 创建 `.memory/` 文件夹（`memory_manager.py --action init`）
3. 从需求文档提取领域术语，存入 `terminology.json`
4. 保存用户偏好到 `user-preferences.json`

### Phase 1: 读取需求
1. 按 [REQUIREMENTS-STRUCTURE.md](../../../references/REQUIREMENTS-STRUCTURE.md) 识别 `requirements/` 目录结构，优先使用版本目录模式
2. 一次生成只读取**一个版本目录**：
   - 用户明确指定版本 → 读取指定版本目录
   - 仅存在一个版本目录 → 自动读取该目录
   - 存在多个版本目录且用户未指定 → 在解析前询问用户选择版本
3. 在已确定版本目录后，优先识别是否采用“版本 -> 需求包”结构：
   - 若版本目录下存在多个需求包 → 一次生成只读取**一个需求包**
   - 用户明确指定需求包 → 读取指定需求包
   - 仅存在一个需求包 → 自动读取该需求包
   - 存在多个需求包且用户未指定 → 在解析前询问用户选择需求包
   - **需求包默认骨架（落盘）**：当用户在对话中通过 `@` 附件、粘贴路径或提供 PRD/设计说明，且仓库中尚无对应的 `requirements/<版本>/<requirement-id>/` 时，应先按 [REQUIREMENTS-STRUCTURE.md](../../../references/REQUIREMENTS-STRUCTURE.md) 中「默认需求包骨架」创建 `README.md`、`meta.json`、`sources.json`、`design/`（按需 `product/`、`tech/`），将材料写入合适路径并在 `sources.json` 中登记（建议将需求包根目录 `README.md` 作为 `sources` 中一条，以便清单模式下仍加载索引）；可复制 `references/templates/requirement-package/` 下模板再改字段。
   - **无 `sources.json` 时**：若用户自行在需求包（或版本）目录下添加文件但未维护清单，则适用下述第 5 步的回退扫描策略。
4. 若当前读取单元（版本目录或需求包目录）下存在 `sources.json`，则优先按清单读取资料：
   - 相对路径相对于当前读取单元解析
   - 绝对路径允许指向其他工程中的资料文件
   - 禁止自行扫描 `sources.json` 之外的外部目录
5. 若当前读取单元下不存在 `sources.json`，则回退为读取该目录中的所有 `.md` 和图片文件
6. 将读取到的 Markdown 内容按来源识别为需求文档、技术文档、UI/交互说明等，并按 [DOCUMENT-SOURCE-ANALYSIS.md](references/analysis/DOCUMENT-SOURCE-ANALYSIS.md) 提取可测信息
7. 读取到的图片文件（`.png`、`.jpg`、`.jpeg`、`.gif`、`.webp`、`.bmp`、`.svg`）与文本一起作为多模态输入
8. 以上述内容进入 Phase 2 解析

### Phase 2: 解析需求
0. **【必做】加载记忆上下文**：在解析需求正文之前执行：
   ```bash
   python3 scripts/memory_manager.py --action load-context \
     --project "${SKILL_ROOT}" \
     --version "<版本号>" \
     --requirement-id "<requirement_id>"
   ```
   将输出的 Markdown 摘要纳入本轮推理；规则见 [MEMORY-INTEGRATION.md](references/memory/MEMORY-INTEGRATION.md)。
1. **加载记忆并应用**（与 load-context 输出一致，并补充读文件）：
   - 读取 `terminology.json` → 解析时统一术语，避免同义词重复
   - 读取 `ambiguity-decisions.json` → 相似歧义自动复用历史决策，跳过询问
   - 读取 `generation-history.json` → 提取该 `requirement_id` 的 active 记录：优先级分布基线、`common_gaps` 主动补场景
   - 读取 `user-preferences.json` → 应用用户步骤粒度、标题风格、输出模式、`default_tag` 等偏好
2. **提取需求ID**：识别或生成需求唯一标识
3. **结构识别**：识别文档来源、功能模块、验收条件、业务规则、角色与状态
   - 若需求属于首页、聚合页、Dashboard、多模块页面，按 [SCENARIO-MODULE-ORGANIZATION.md](references/analysis/SCENARIO-MODULE-ORGANIZATION.md) 进一步识别“场景模块”（如 Top Nav、Tabs、推荐区块、底部导航、技术联调）
4. **测试视角分析**：
   - 按 [TESTING-PERSPECTIVE-ANALYSIS.md](references/analysis/TESTING-PERSPECTIVE-ANALYSIS.md) 在内部完成可测性、风险、冲突、体验问题分析
   - 默认不完整外显，除非用户明确要求分析或发现会影响用例设计的重大问题
5. **规则扫描与命中**：
   - 始终应用 [GENERAL-CASE-RULES.md](references/rules/GENERAL-CASE-RULES.md)
   - 扫描需求涉及的功能类型，应用 [GENERIC-FUNCTION-RULES.md](references/rules/GENERIC-FUNCTION-RULES.md)
   - 扫描业务关键词与语义信号，按 [DOMAIN-RULES-INDEX.md](references/rules/DOMAIN-RULES-INDEX.md) 自动命中领域规则
   - 同一需求可同时命中多个领域规则，命中结果需用于预览和历史记录
6. **系统性测试设计**（按 EP→BVA→ST→EG 顺序叠加）：
   - 等价类划分：识别所有输入的有效/无效等价类
   - 边界值提取：识别数值、长度、时间边界
   - 场景流识别：基本流、备选流、异常流
   - 错误推测补充：根据输入类型和模块风险等级触发
   - 通用功能规则补充：按功能类型追加控件/页面类通用场景
   - 领域专项规则补充：按命中的领域规则追加业务专项场景
   - 若已识别场景模块，则为每个模块选择合适的测试维度（如主流程、展示规则、条件分支、异常处理、埋点、联调一致性）
7. **去重扫描**：不同方法产生的用例可能语义重复（如 EP 无效类与 EG 错误推测场景重叠），合并等价用例，保留更具体的那条。
   - **状态变体去重**：若某条规则已被一个清晰的用例验证，不要再以"不同数据状态"为由生成同等验证目标的变体用例。
     - ✅ 已有「系统报表展示【系统】标签」+ 「自定义报表不展示【系统】标签」→ **不需要再生成**「仅存在自定义报表时不显示标签」「新增系统报表后自动显示标签」「删除系统报表后自定义报表仍不显示标签」，因为验证目标完全相同，只是前置数据状态不同
     - 判断标准：**新用例的验证目标（"验什么"）是否已被现有用例覆盖**，若是则丢弃；只有"验什么"不同才保留
   - **场景修饰词变体去重**：不要在已有用例的基础上，通过添加"混合时""同时存在时""共存时"等场景修饰词生成新用例，若验证目标实质相同则合并。
     - ✅ 已有「系统汇总表排在上方自定义汇总表排在下方」→ **不需要再生成**「存在系统表和自定义表混合时排序规则正确」，因为"混合场景"本就是前者的前置条件，两者验证目标完全相同
     - 判断标准：去掉修饰词后，两条用例核心断言（"系统在上、自定义在下"）是否一致，一致则合并，保留表述更明确的那条
8. **歧义检测**：识别不明确的需求描述；与 `ambiguity-decisions.json` 比对，相似歧义自动复用历史决策
9. **覆盖率预计算**：统计需求→用例映射，标记未覆盖需求
10. **核心链路提炼**：在详细用例前，内部提炼 3-8 条核心业务链路，用于冒烟优先级判断与完整性检查
11. 参考 [PARSING-RULES.md](references/analysis/PARSING-RULES.md)

### Phase 2.5: 【检查点1】解析确认
使用 **AskUserQuestion** 确认解析结果。

- 摘要模板、显示字段、警告时的提问方式见 [INTERACTION-PATTERNS.md](references/output/INTERACTION-PATTERNS.md)
- 该检查点需展示：模块数、需求数、规则数、标签摘要、功能规则、领域规则
- 若无 `default_tag` 或发现警告，在此阶段处理标签问题
- 若需求文档中有显式平台声明，直接读取并应用，不得询问用户
- **标签问题只能在此阶段处理一次**，后续阶段不得再次询问

### Phase 2.6: 歧义处理
对检测到的关键歧义逐一询问。

- 歧义类型、展示模板、选项配置见 [INTERACTION-PATTERNS.md](references/output/INTERACTION-PATTERNS.md)
- 歧义识别模式见 [PARSING-RULES.md](references/analysis/PARSING-RULES.md)
- 仅询问影响 P0/P1 的关键歧义，其他歧义自动采用 AI 理解并标注

### Phase 2.8: 【检查点2】质量预审 & 生成预览
使用 **AskUserQuestion** 预览生成方案。

- 预览模板、展示字段、分布异常时的提问方式见 [INTERACTION-PATTERNS.md](references/output/INTERACTION-PATTERNS.md)
- 优先级分布阈值与判断逻辑见 [TEST-PRIORITY.md](references/output/TEST-PRIORITY.md)
- 质量门禁必须覆盖：覆盖率、方法覆盖、优先级分布、步骤可执行、无编造、术语一致、无重复

### Phase 3: 生成文档
1. **确定输出模式**：根据 `user-preferences.json` 和用户当前需求，选择业务评审模式或 QA 执行模式，规则见 [OUTPUT-MODES.md](references/output/OUTPUT-MODES.md)
2. **分配优先级**：根据用例类型自动判断 P0-P3
3. **关联需求ID**：每个用例记录来源需求
4. **组织输出结构**：
   - 默认按业务可读性组织输出
   - 若需求属于复杂页面 / 聚合页 / 首页，优先按 [SCENARIO-MODULE-ORGANIZATION.md](references/analysis/SCENARIO-MODULE-ORGANIZATION.md) 组织为：`页面/项目 -> 场景模块 -> 测试维度 -> 用例`
   - 若需求属于纯表单页 / 纯 CRUD 页 / 单一弹窗 / 单接口需求，则继续优先使用 `列表 / 详情 / 新增 / 编辑 / 删除` 等功能区域分组
   - 避免在复杂页面中仅使用过于扁平的 `列表 / 详情` 作为唯一目录，也避免在简单页面中为了模块化而过度拆分
5. **核心链路**：先整理核心业务链路，用于冒烟与完整性核对；默认内部使用，可按需在最终输出中展示
6. **用例写作规范**：
   - 标题格式：`动作 + 对象 + 条件/场景`，禁用模糊词（“正常”“正确”）
   - 步骤粒度：每步只做一件事，禁止多动作合并（如"输入用户名并点击登录"应拆为两步）；步骤只写操作，禁止在步骤中使用"验证""检查""确认"等验证类动词
   - 步骤编号：每条操作以 `N. ` 起始（如 `1. 打开登录页面`），对应预期结果使用**相同编号**（如 `1. 显示账号密码输入框`），编号从 1 开始连续递增，steps 与预期结果数组长度必须相等
   - 预期结果：必须可验证，包含具体数据/状态，禁用"系统正常处理""正常显示"等模糊描述；一个步骤有多个验证点时用逗号连接写在同一条预期结果中，不拆分步骤
   - 前置条件：仅当需要特定环境准备时填写，避免写"用户已登录"这类显而易见的内容
   - 所有用例必须遵守 [GENERAL-CASE-RULES.md](references/rules/GENERAL-CASE-RULES.md)
   - 通用功能规则与领域规则属于合理推断范围，但不得脱离需求主旨或破坏追溯
   - 应用 `user-preferences.json` 中存储的步骤粒度、标题风格偏好
7. 结合当前读取单元中的 `sources.json` 或 `meta.json`，确定：
  - `requirement_id`：用于输出目录命名
  - `requirement_name`：用于输出文件命名
  - 若缺失上述字段，则回退为当前需求包目录名或版本目录名
8. 将用例组织为 JSON 数组，先写入项目临时文件 `tmp/cases_<时间戳>.json`（如 `tmp/cases_20260225143022.json`），目录不存在时自动创建
  - 时间戳必须为 **14 位**：`YYYYmmddHHMMSS`（正则：`^\d{14}$`）
  - 禁止仅日期命名（如 `tmp/cases_20260226.json`）
  - `tmp/` 仅用于当前轮生成中的临时文件或历史草稿，不作为正式产物目录
  - 如需保留本轮草稿，推荐调用 `scripts/archive_cases.py` 归档到：`tmp/<版本号>/<requirement_id>/cases_<时间戳>.json`
9. 输出目录优先使用：`test-docs/<版本号>/<requirement_id>/`
10. 输出文件优先命名为：
  - `v版本号-需求名称-测试用例.json`
  - `v版本号-需求名称-测试用例.md`
  - `v版本号-需求名称-测试用例.xmind`
  - `v版本号-需求名称-测试分析.md`
  - `v版本号-需求名称-追溯矩阵.md`
11. 优先调用 `scripts/publish_test_artifacts.py` 将当前轮最终 JSON 发布到 `test-docs/<版本号>/<requirement_id>/`，统一生成 `.json`、`.md`、`.xmind` 三件套；**默认同时写入 `.memory/generation-history`**（`record_from_publish`）；仅调试时加 `--skip-memory`；若无法使用统一脚本，再回退为分别调用 `scripts/generate_markdown_cases.py` 与 `scripts/generate_xmind.py`，并手动 `--action record-from-publish`

### Phase 3.5: 用例质检闭环（默认执行）

> **完整质检流程**加载并遵循：`.cursor/skills/qa-case-checker/SKILL.md`  
> **门禁标准**：[CASE-QUALITY-GATE.md](references/output/CASE-QUALITY-GATE.md)

1. **触发条件**：
   - 默认：Phase 3 发布成功后**立即**执行，无需用户再次下指令。
   - 跳过：用户在本轮明确说 **「跳过质检」** / **`skip-check`** → 直接进入 Phase 4，且 `generation-history` 记录 `checker_skipped: true`。
2. **输入**：
   - 刚发布的 `test-docs/<版本号>/<requirement_id>/*-测试用例.json`
   - 与 Phase 1 相同的 `requirements/<版本号>/<requirement_id>/` 资料（优先 `sources.json`）
3. **执行**（按 qa-case-checker 的 CHECK-WORKFLOW）：
   - G1–G10 审计 → 输出 `*-质检报告.md` 与 `*-质检报告.json`（模板见 qa-case-checker `REVIEW-OUTPUT.md`）
   - `verdict=fail`：在允许范围内自动修正 JSON → **再次** `publish_test_artifacts.py` → 复验（同轮最多 2 次）
   - 第 2 次仍为 `fail`：【检查点3】使用 AskUserQuestion，选项含「继续手动修正」「带警告交付（pass_with_warnings）」「终止并保留 fail 报告」
4. **通过条件**：
   - `verdict` 为 `pass` 或 `pass_with_warnings` 方可进入 Phase 4 并记为成功终态
   - `fail` 且用户未选择带警告交付时，**不得**将本轮记为成功终态
5. **交给 Phase 4 的字段**：`checker_verdict`、`checker_score`、`checker_report_json` 路径、`common_gaps` 摘要（来自质检 JSON 的 `suggestions`）

独立复检（用户只说「检测用例质量」而未走完整生成）时，仅加载 qa-case-checker，不执行 Phase 3；但仍须写质检报告到对应 `test-docs` 目录。

### Phase 4: 更新记忆（自学习闭环）

> 完整学习规则见 [LEARNING-RULES.md](references/memory/LEARNING-RULES.md)

1. **生成历史**：若 Phase 3 已走 `publish_test_artifacts.py`，则**基础字段已由脚本写入**；Phase 4 仅**补充** publish 未带的字段：覆盖率、解析后的资料清单、应用的功能/领域规则、Phase 3.5 的 `checker_*` / `common_gaps`（可用 `add-record` 追加一条补充记录，或 P1 使用 `merge-checker`）。禁止与 publish 重复写入相同快照的空记录。
2. **歧义决策**：将 Phase 2.6 中用户的歧义处理决策写入 `ambiguity-decisions.json`，后续相似歧义自动复用
3. **新术语**：如解析中发现新术语，更新 `terminology.json`
4. **用户偏好**：保存默认标签等到 `user-preferences.json`
5. **质量趋势**：与历史记录对比，生成趋势摘要（如覆盖率是否提升、用例数变化）

### Phase 5: 用户反馈学习（生成后可选）

用户对生成结果提出修改时，自动触发学习：

| 反馈类型 | 示例 | 学习动作 |
|----------|------|----------|
| 纠正错误 | “这条用例逻辑不对” | 重新生成 + 记录歧义模式到 `ambiguity-decisions.json` |
| 删减用例 | “P2 太多了” | 询问“是否调整优先级分布作为默认？”→ 写入 `user-preferences.json` |
| 补充场景 | “还缺并发场景” | 增补用例 + 记录为常见遗漏到 `generation-history.json` |
| 修改术语 | “这里应该叫 XXX” | 询问“是否记住？”→ 写入 `terminology.json` |
| 调整步骤 | “步骤太细了，合并一下” | 询问“是否记住这个粒度偏好？”→ 写入 `user-preferences.json` |

## 输出格式

### 测试用例 XMind

固定节点结构（符合 XMind 导入规范）：

```
根节点（项目名称）
  └── 模块（最多8层）
        └── tc-p0: 用例标题  /  tc: 用例标题（无优先级时）
              ├── pc: 前置条件（非必填）
              ├── 步骤1
              │     └── 预期结果1
              ├── 步骤2
              │     └── 预期结果2
              └── tag: 标签1,标签2（非必填）
```

AI 生成用例时输出的 JSON 字段：

| 字段 | 必填 | 说明 |
|------|------|------|
| `模块` | ✅ | 数组，最多8层，如 `["登录", "账号密码"]`。**末级目录按功能区域分组，不以单个功能点命名**，规则见下方「模块分组规则」 |
| `用例标题` | ✅ | 格式：`动作 + 对象 + 条件/场景`，如“输入正确账号密码登录成功” |
| `优先级` | ✅ | P0/P1/P2/P3，影响节点前缀 |
| `需求ID` | ✅ | 关联的需求标识，如 `REQ-001`、`MOD_LOGIN_001` |
| `设计方法` | ✅ | `EP`/`BVA`/`ST`/`EG` 之一或多个，如 `["EP", "BVA"]` |
| `前置条件` | ❌ | 生成 `pc:` 子节点 |
| `步骤` | ✅ | `[{"操作": "1. ...", "预期": "1. ..."}]`，操作与预期均以数字序号起始，同一步骤编号一致 |
| `标签` | ✅ | 测试端标识，多端用逗号+空格分隔，如 `PC`、`APP`、`PC, APP` |

对于首页、聚合页、多区块页面，优先按“场景模块 -> 测试维度”组织，例如：

```json
{"模块": ["Alpha首页", "Market Tabs", "主流程"], "用例标题": "首次进入默认激活US Market"}
{"模块": ["Alpha首页", "Ed's Picks For You", "异常处理"], "用例标题": "当前市场无匹配资产时展示空态"}
{"模块": ["Alpha首页", "技术联调", "/recommend"], "用例标题": "缓存未命中时回源OTS并回写Redis"}
```

不推荐在这类需求中仅使用：

```json
{"模块": ["Alpha首页", "列表"], "用例标题": "..."}
{"模块": ["Alpha首页", "详情"], "用例标题": "..."}
```

场景模块的拆分与维度选择规则见 [SCENARIO-MODULE-ORGANIZATION.md](references/analysis/SCENARIO-MODULE-ORGANIZATION.md)

**模块分组规则**：

末级目录必须按**功能区域**归类，而非按单个功能点各自建目录。同一功能区域的所有用例共用同一个末级目录节点。

| 功能区域 | 末级目录名 | 包含的用例范围 |
|----------|-----------|---------------|
| 列表展示、排序、标签、筛选、搜索 | `列表` | 列表页面上能看到的所有内容 |
| 新增/创建表单 | `新增` | 点击新增按钮后的页面/弹窗 |
| 编辑表单 | `编辑` | 编辑页面/弹窗相关用例 |
| 详情页 | `详情` | 查看详情页面相关用例 |
| 删除操作 | `删除` | 删除相关用例 |
| 导出功能 | `导出` | 导出相关用例 |
| 导入功能 | `导入` | 导入相关用例 |
| 权限控制 | `权限` | 权限相关用例 |

✅ **正确示例**（汇总表需求含标签展示+排序逻辑，全部归入「列表」）：
```json
{"模块": ["汇总表", "列表"], "用例标题": "系统报表展示【系统】标签"}
{"模块": ["汇总表", "列表"], "用例标题": "自定义报表不展示【系统】标签"}
{"模块": ["汇总表", "列表"], "用例标题": "系统汇总表排在上方自定义汇总表排在下方"}
```

❌ **错误示例**（为每个功能点各建一个目录，导致目录过多）：
```json
{"模块": ["汇总表", "系统报表标签"], "用例标题": "系统报表展示【系统】标签"}
{"模块": ["汇总表", "自定义报表标签"], "用例标题": "自定义报表不展示【系统】标签"}
{"模块": ["汇总表", "列表排序"], "用例标题": "系统汇总表排在上方自定义汇总表排在下方"}
```

**JSON 完整示例**：
```json
{
  "模块": ["用户登录", "账号密码登录"],
  "用例标题": "输入正确账号密码登录成功",
  "优先级": "P0",
  "需求ID": "REQ-001",
  "设计方法": ["ST"],
  "前置条件": "用户已注册账号，且处于未登录状态",
  "步骤": [
    {"操作": "1. 打开登录页面", "预期": "1. 显示账号、密码输入框和登录按钮"},
    {"操作": "2. 输入正确的账号和密码", "预期": "2. 输入内容正常显示，密码为密文"},
    {"操作": "3. 点击登录按钮", "预期": "3. 登录成功，跳转到首页"}
  ],
  "标签": "C端"
}
```

**标签取值规则**：
- **显式声明优先**：需求文档中若有明确的平台声明语句（如 `tag只适用于PC端`、`适用端：APP`），直接读取该值写入标签，**无需询问用户**。
- **禁止隐式推断**：需求中未显式声明平台时，不得根据功能描述（如"用户在PC端操作"、"移动端约课"等上下文）自动推断标签；必须在 Phase 2.5 询问用户。
- 在 Phase 2.5 解析确认阶段**统一处理一次**，**全程只处理一次，不得在 Phase 2.6、Phase 2.8 或生成阶段重复询问**。
- 将用户输入（包括编号对应的文字）**原样**写入每条用例的 `标签` 字段，**严禁**对用户答案做任何翻译、展开或同义替换（例如：用户填 `C端` 就写 `C端`，不得改为 `PC, APP`；用户填 `3` 就写 `C端`，不得改为别的）。
- 所有用例共用同一答案，除非某条用例有用户明确指定的例外。

## 脚本调用

### 发布正式产物
```bash
# 时间戳格式：YYYYmmddHHMMSS
TIMESTAMP=$(date +%Y%m%d%H%M%S)
mkdir -p "${SKILL_ROOT}/tmp"
# 先将用例 JSON 写入临时文件
cat > "${SKILL_ROOT}/tmp/cases_${TIMESTAMP}.json" << 'EOF'
[{...}]
EOF
# 若需要保留当前轮草稿，调用脚本归档到 tmp 历史目录
python3 "${SKILL_ROOT}/scripts/archive_cases.py" \
  --project "${SKILL_ROOT}" \
  --input "${SKILL_ROOT}/tmp/cases_${TIMESTAMP}.json" \
  --version "v2.6.3" \
  --requirement-id "alpha-home-redesign" \
  --requirement-name "alpha首页重构"
# 发布正式产物到 test-docs（自动写入 .memory）
python3 "${SKILL_ROOT}/scripts/publish_test_artifacts.py" \
  --project "${SKILL_ROOT}" \
  --input "${SKILL_ROOT}/tmp/cases_${TIMESTAMP}.json" \
  --version "v2.6.3" \
  --requirement-id "alpha-home-redesign" \
  --requirement-name "alpha首页重构" \
  --title "v2.6.3 Alpha 首页重构"

# Phase 2 开始前：加载记忆上下文
python3 "${SKILL_ROOT}/scripts/memory_manager.py" \
  --action load-context \
  --project "${SKILL_ROOT}" \
  --version "v2.6.3" \
  --requirement-id "alpha-home-redesign"
```

### 管理记忆

> 完整时机见 [MEMORY-INTEGRATION.md](references/memory/MEMORY-INTEGRATION.md)

```bash
# 初始化（Phase 0）
python3 "${SKILL_ROOT}/scripts/memory_manager.py" \
  --action init \
  --project "${SKILL_ROOT}"

# 仅当未走 publish 时补救记账
python3 "${SKILL_ROOT}/scripts/memory_manager.py" \
  --action record-from-publish \
  --project "${SKILL_ROOT}" \
  --version "v2.6.3" \
  --requirement-id "alpha-home-redesign" \
  --requirement-name "alpha首页重构" \
  --cases-json "test-docs/v2.6.3/alpha-home-redesign/v2.6.3-alpha首页重构-测试用例.json" \
  --outputs-json '{"json":"test-docs/.../xxx.json","markdown":"...","xmind":"..."}'
```

## 自学习闭环

> 完整学习规则见 [LEARNING-RULES.md](references/memory/LEARNING-RULES.md)

**越用越准的核心机制**：

```
写入端（Phase 4/5）                    读取端（Phase 2）
─────────────────────                ─────────────────────
生成历史 ───→ generation-history.json ──→ 优先级基线 + 遗漏场景补充
歧义决策 ───→ ambiguity-decisions.json ─→ 相似歧义自动复用
新术语   ───→ terminology.json ────────→ 术语统一 + 缩写展开
用户偏好 ───→ user-preferences.json ────→ 标签/粒度/风格自动应用
用户反馈 ───→ 分发到以上各文件 ──────────→ 下次生成自动避免相同问题
```

**记忆命令**：`"更新术语表"` / `"清除记忆"` / `"查看偏好"` → 调用 `memory_manager.py` 对应 action。

## 约束

### 质量底线
- **需求追溯**：所有用例必须关联需求ID，不允许悬空用例
- **方法标记**：所有用例必须标记至少 1 种设计方法
- **优先级分布**：P0: 10-15%, P1: 30-40%，P2 补足剩余，P3 ≤ 20%（异常时 Phase 2.8 拦截）
- **覆盖率**：≥ 95%（未达标时 Phase 2.8 高亮警告）
- **无编造**：不凭空编造需求中不存在的场景
- **无冗余**：不同设计方法产生的语义重复用例必须合并

### 标签规则
- 需求有显式平台声明时直接读取，**无需询问**
- 无显式声明时在 Phase 2.5 询问一次，**全程不再重复询问**
- 用户输入**原样写入**，禁止翻译、展开或同义替换

### 交互规则
- 仅在发现问题/异常时询问用户
- 无异常时自动继续执行

### 其他
- 遵循项目已有命名规范
- 文件命名中的 `<时间戳>` 必须使用 `YYYYmmddHHMMSS`（14 位），不得使用仅日期（8 位）格式
- 默认输出中文，除非项目配置为其他语言
- `.memory` 文件夹应加入 .gitignore
- **禁止复用 tmp/ 缓存**：每次生成均从 Phase 1 重新开始，不得读取 `tmp/` 中已有的 JSON 文件跳过生成步骤

## 参考文档

- [INTERACTION-PATTERNS.md](references/output/INTERACTION-PATTERNS.md) - 交互模式与问题模板
- [DOCS-INDEX.md](references/DOCS-INDEX.md) - 文档职责索引
- [PROJECT-BACKGROUND.md](../../../references/PROJECT-BACKGROUND.md) - 项目业务背景
- [TEST-DESIGN-METHODS.md](references/analysis/TEST-DESIGN-METHODS.md) - 核心4种测试设计方法详解
- [SCENARIO-MODULE-ORGANIZATION.md](references/analysis/SCENARIO-MODULE-ORGANIZATION.md) - 场景模块化组织规则
- [CASE-QUALITY-GATE.md](references/output/CASE-QUALITY-GATE.md) - 生成与质检共用门禁（G1–G10）
- [TRACEABILITY.md](references/output/TRACEABILITY.md) - 需求追溯矩阵规范
- [qa-case-checker/SKILL.md](../qa-case-checker/SKILL.md) - 发布后质检闭环（Phase 3.5）
- [TEST-PRIORITY.md](references/output/TEST-PRIORITY.md) - 优先级与回归分类
- [PARSING-RULES.md](references/analysis/PARSING-RULES.md) - 需求解析规则
- [DOCUMENT-SOURCE-ANALYSIS.md](references/analysis/DOCUMENT-SOURCE-ANALYSIS.md) - 多来源文档解析规则
- [REQUIREMENTS-STRUCTURE.md](../../../references/REQUIREMENTS-STRUCTURE.md) - 版本目录与资料清单规范
- [TESTING-PERSPECTIVE-ANALYSIS.md](references/analysis/TESTING-PERSPECTIVE-ANALYSIS.md) - 测试视角分析框架
- [GENERAL-CASE-RULES.md](references/rules/GENERAL-CASE-RULES.md) - 所有用例必须遵守的通用规则
- [GENERIC-FUNCTION-RULES.md](references/rules/GENERIC-FUNCTION-RULES.md) - 通用功能规则（列表、输入框、按钮等）
- [DOMAIN-RULES-INDEX.md](references/rules/DOMAIN-RULES-INDEX.md) - 领域规则索引与触发条件
- [OUTPUT-MODES.md](references/output/OUTPUT-MODES.md) - 输出模式与受众适配
- [MEMORY-INTEGRATION.md](references/memory/MEMORY-INTEGRATION.md) - 记忆脚本调用时机（P0）
- [MEMORY-SCHEMA.md](references/memory/MEMORY-SCHEMA.md) - 记忆文件结构
- [LEARNING-RULES.md](references/memory/LEARNING-RULES.md) - 学习规则
- [BUSINESS-RULES.md](references/rules/BUSINESS-RULES.md) - 兼容入口与规则导航