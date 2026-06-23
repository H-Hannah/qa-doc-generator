#!/usr/bin/env bash
# qa-skills 一键初始化 / 同步（新人 clone 后只需跑这一条）
#
#   ./setup-qa-skills.sh          # 默认：按 .qa/qa-skills.lock 拉取并注册 Cursor 技能
#   ./setup-qa-skills.sh --bump   # 维护者：升到 origin/master 最新并更新 lock 文件
#
set -euo pipefail

APP="$(cd "$(dirname "$0")" && pwd)"
cd "$APP"

LOCK_FILE=".qa/qa-skills.lock"
# lock 缺失时的兜底（与 lock 文件保持同步；维护者 bump 后会写回 lock）
DEFAULT_PIN="e98cf7e514f43675f97a4947e7d030e52465bdae"
QA_SKILLS_URL="https://gitlab.com/Keccak256-evg/qa/qa-skills.git"
MODE="${1:-}"

read_lock() {
  if [[ -n "${QA_SKILLS_PIN:-}" ]]; then
    echo "$QA_SKILLS_PIN"
    return
  fi
  if [[ -f "${LOCK_FILE}" ]]; then
    tr -d '[:space:]' < "${LOCK_FILE}"
    return
  fi
  echo "WARN: 缺少 ${LOCK_FILE}，使用内置默认 pin" >&2
  echo "$DEFAULT_PIN"
}

write_lock() {
  mkdir -p .qa
  echo "$1" > "${LOCK_FILE}"
}

link_skills() {
  mkdir -p .cursor/skills
  link_skill() {
    ln -sfn "$1" ".cursor/skills/$2"
    echo "  link .cursor/skills/$2"
  }
  link_skill "../../qa-skills/test_bdd_generation/skills/prd" "test-bdd-prd"
  link_skill "../../qa-skills/test_bdd_generation/skills/case" "test-bdd-case"
  link_skill "../../qa-skills/test_bdd_generation/skills/bdd" "test-bdd-bdd"
  link_skill "../../qa-skills/test_playwright_skill" "test-playwright-skill"
  link_skill "../../qa-skills/test_tools/get_FigmaInfo" "get-figma-info"
  link_skill "../../qa-skills/test_tools/get_dataTestId" "get-data-testid"
  link_skill "../../qa-skills/test_tools/match_testid_to_feature" "match-testid-to-feature"
  link_skill "../../qa-skills/code-audit" "code-audit"
}

ensure_dirs() {
  mkdir -p bdd-docs
  mkdir -p test_ui_autotest/edgen/{features,generated,report,screenshot}
  mkdir -p .qa
}

verify() {
  local pin_short
  pin_short="$(cd qa-skills && git rev-parse --short HEAD)"
  if [[ ! -f .cursor/skills/test-bdd-prd/SKILL.md ]]; then
    echo "ERROR: 技能 symlink 未就绪" >&2
    exit 1
  fi
  echo ""
  echo "✓ qa-skills @ ${pin_short}"
  echo "✓ Cursor 技能已注册 (test-bdd-prd / case / bdd ...)"
  echo "✓ BDD 产出目录: bdd-docs/"
  echo ""
  echo "下一步: 重开 Cursor (打开本仓库根目录)，即可 @ test-bdd-prd 或 qa-doc-generator"
}

echo "==> ${APP}"

# --- 1. 拉取 submodule ---
if [[ -f .gitmodules ]]; then
  echo "-> git submodule update --init --recursive"
  git submodule update --init --recursive
else
  echo "-> 首次添加 submodule"
  git submodule add "$QA_SKILLS_URL" qa-skills
fi

# --- 2. 解析目标 commit ---
if [[ "$MODE" == "--bump" ]]; then
  echo "-> 升级到 origin/master 最新"
  (cd qa-skills && git fetch origin && git checkout origin/master)
  PIN="$(cd qa-skills && git rev-parse HEAD)"
  write_lock "$PIN"
  echo "-> 已更新 ${LOCK_FILE} = ${PIN:0:7}"
elif [[ "$MODE" == "--help" || "$MODE" == "-h" ]]; then
  sed -n '2,6p' "$0"
  exit 0
elif [[ -n "$MODE" ]]; then
  echo "未知参数: $MODE (支持 --bump)" >&2
  exit 1
else
  PIN="$(read_lock)"
  pin_short="$(echo "$PIN" | cut -c1-7)"
  echo "-> checkout ${pin_short} from ${LOCK_FILE}"
  (cd qa-skills && git fetch origin 2>/dev/null || true && git checkout "$PIN")
fi

# --- 3. symlink + 目录 ---
link_skills
ensure_dirs

verify
