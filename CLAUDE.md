# qa-doc-generator - Claude CLI 入口

本项目对外名称为 `qa-doc-generator`，定位为自主学习型 QA 文档生成器。请完整加载并严格遵循以下项目 Skill 入口中定义的工作流程和行为规范：

@.cursor/skills/qa-doc-generator/SKILL.md

---

## 启动行为（每次对话开始时必须执行）

1. **检测 `.memory/` 是否存在**：
   - 存在 → 读取 `.memory/user-preferences.json` 恢复用户偏好（标签、步骤粒度等）
   - 不存在 → 执行 **Phase 0 首次初始化**流程

2. **Phase 0 首次初始化**：
   - 运行 `python3 scripts/memory_manager.py --action init --project $(pwd)`
   - 初始化用户偏好，保存到 `.memory/user-preferences.json`

3. **等待用户指令**，常见触发词：
   - "生成测试用例" / "测试计划" / "测试报告"
   - "根据需求生成测试" / "分析这个PRD"

## 项目结构

- `.cursor/skills/qa-doc-generator/` - 项目级 Skill 本体目录（含 `SKILL.md` 与分层后的 `references/analysis|rules|output|memory/`）
- `scripts/` - 工具脚本（publish_test_artifacts.py / generate_markdown_cases.py / generate_xmind.py / archive_cases.py / memory_manager.py）
- `references/` - 项目共享文档目录（仅保留可被多个 skill 复用的资料）
- `.memory/` - 持久化记忆（自动生成，勿手动修改）
- `requirements/` - 按「版本 / 需求包」组织需求资料；默认骨架见 `references/REQUIREMENTS-STRUCTURE.md`，可复制 `references/templates/requirement-package/`
- `test-docs/` - 输出目录（生成的测试用例 XMind 等）
