# qa-doc-generator - Claude CLI 入口

本项目对外名称为 `qa-doc-generator`，定位为自主学习型 QA 文档生成器。请完整加载并严格遵循以下项目 Skill 入口中定义的工作流程和行为规范：

@.cursor/skills/qa-doc-generator/SKILL.md

---

## 启动行为（每次对话开始时必须执行）

1. **检测 `.memory/` 是否存在**：
   - 存在 → 读取 `.memory/user-preferences.json` 恢复用户偏好（标签、步骤粒度等）
   - 不存在 → 执行 **Phase 0 首次初始化**：`python3 scripts/memory_manager.py --action init --project $(pwd)`
2. **生成用例前**（已确定版本与需求包后）：执行 `memory_manager.py --action load-context`，见 `.cursor/skills/qa-doc-generator/references/memory/MEMORY-INTEGRATION.md`
3. **发布后**：`publish_test_artifacts.py` 会自动写入 `generation-history`，无需重复 `add-record`
4. **等待用户指令**，先按以下默认路由判断工作流：
   - 用户提到 **BDD / Gherkin / feature / `.feature` / bdd文件 / BDD用例** 等相关词，且未明确指定 skill 时，默认走 `qa-skills` 链路：`test-bdd-prd` → `test-bdd-case` → `test-bdd-bdd`，产出到 `bdd-docs/<版本号>/<需求包或任务目录>/`
   - 用户提到 **生成测试用例 / 完整测试用例 / 测试计划 / 测试报告 / 根据需求生成测试 / 分析这个PRD** 等完整测试设计相关词，且未明确指定 skill 时，默认走本仓库 `qa-doc-generator`，产出到 `test-docs/`，并在发布后进入 `qa-case-checker` 质检闭环
   - 若用户明确指定 skill、产物格式或输出目录，则以用户显式指定为准；若同一句同时出现 BDD 与完整测试用例且目标不清，先澄清再执行

## 项目结构

- `.cursor/skills/qa-doc-generator/` - 项目级 Skill 本体目录（含 `SKILL.md` 与分层后的 `references/analysis|rules|output|memory/`）
- `.cursor/skills/qa-case-checker/` - 用例质检 Skill；生成发布后在 Phase 3.5 默认执行，标准见 `qa-doc-generator/references/output/CASE-QUALITY-GATE.md`
- `scripts/` - 工具脚本（publish_test_artifacts.py / generate_markdown_cases.py / generate_xmind.py / archive_cases.py / memory_manager.py）
- `references/` - 项目共享文档目录（仅保留可被多个 skill 复用的资料）
- `.memory/` - 持久化记忆（自动生成，勿手动修改）
- `requirements/` - 按「版本 / 需求包」组织需求资料；默认骨架见 `references/REQUIREMENTS-STRUCTURE.md`，可复制 `references/templates/requirement-package/`
- `test-docs/` - 输出目录（生成的测试用例 XMind 等）
