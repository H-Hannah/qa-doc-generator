# 在业务仓根目录执行: source .qa/env.sh
export REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export QA_SKILLS_ROOT="$REPO/qa-skills"

# BDD 工作根（本仓使用 bdd-docs，非 qa-skills 默认的 test_bdd_case/）
export BDD_WORK_ROOT="$REPO/bdd-docs"

# PRD 输入根（Agent Step 0 须写明具体 requirements 子包）
export REQUIREMENTS_ROOT="$REPO/requirements"

# Playwright（暂未启用时可忽略）
export PLAYWRIGHT_SKILL_DIR="$QA_SKILLS_ROOT/test_playwright_skill/skills/playwright-skill"
export PLAYWRIGHT_CONFIG="$REPO/.qa/playwright.config.json"
