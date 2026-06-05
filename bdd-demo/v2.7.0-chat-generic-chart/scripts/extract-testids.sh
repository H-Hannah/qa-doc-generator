#!/usr/bin/env bash
# 从 React 源码提取 data-testid / TEST_IDS 常量，与契约对照
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CONTRACT="$ROOT/bdd/testability-contract.md"
SRC="$ROOT/frontend/src"

echo "==> 契约文件: $CONTRACT"
echo "==> 扫描目录: $SRC"
echo

echo "--- 源码中的 data-testid / TEST_IDS 值 ---"
rg -o "data-testid=\{TEST_IDS\.[a-zA-Z]+\}|data-testid=['\"][^'\"]+['\"]|['\"]chat-[a-z0-9-]+['\"]" "$SRC" \
  | sed -E "s/.*['\"](chat-[a-z0-9-]+)['\"].*/\1/" \
  | sort -u

echo
echo "--- 契约中声明的 chat-* testid ---"
rg -o '`chat-[a-z0-9-]+`' "$CONTRACT" | tr -d '`' | sort -u

echo
echo "提示: 两边列表应基本一致；契约中「待主仓补全」项可在实现后消除 WARN。"
