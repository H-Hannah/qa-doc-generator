# 记忆库脚本集成（P0）

本文档定义 **何时必须调用** `scripts/memory_manager.py`，避免仅依赖 Agent 手写 JSON。

---

## 调用时机

| 阶段 | 动作 | 命令 |
|------|------|------|
| **Phase 0** | 无 `.memory/` | `memory_manager.py --action init --project <根>` |
| **Phase 2 开始前** | 加载上下文（**必做**） | `memory_manager.py --action load-context --version <v> --requirement-id <id> --project <根>` |
| **Phase 3 发布后** | 自动记账 | `publish_test_artifacts.py` 默认调用 `record_from_publish`；无需再 `add-record` |
| **Phase 4** | 补充字段 | 仅当 publish 未覆盖时用手动 `add-record`；质检字段 P1 用 `merge-checker`（待实现） |
| **Phase 5** | 用户确认记住 | `set-pref` / `add-ambiguity` / `update --type terminology` |

---

## 发布正式产物（推荐）

```bash
python3 scripts/publish_test_artifacts.py \
  --project . \
  --input "tmp/cases_<时间戳>.json" \
  --version "v2.7.0" \
  --requirement-id "chat-voice-input" \
  --requirement-name "Chat支持语音输入"
```

成功后自动：

1. 写入 `test-docs/...` 三件套  
2. 调用 `record_from_publish` → 更新 `generation-history.json`（同 `requirement_id` 旧记录标 `superseded`）  
3. 若尚无 `default_tag`，用本次用例主标签写入 `user-preferences.json`  

调试时可加 `--skip-memory` 跳过记账。

---

## Phase 2 加载上下文

```bash
python3 scripts/memory_manager.py \
  --action load-context \
  --project . \
  --version v2.7.0 \
  --requirement-id chat-voice-input
```

将终端输出的 Markdown **完整纳入** Phase 2 推理，并据此：

- 应用 `default_tag`、步骤粒度、输出模式  
- 对 `common_gaps` 列表主动补场景  
- 参考上次 `priority_percent`，避免 P1 堆积（见 TEST-PRIORITY.md）  

---

## 与 Phase 4 的分工

| 方式 | 适用 |
|------|------|
| **publish 自动记账** | 常规发布；含 case_count、priority_distribution、json_snapshot |
| **add-record 手动** | 仅发布旧流程、或未走 publish 时补救 |
| **set-pref / add-ambiguity** | 用户反馈后 Phase 5 |

**禁止**：publish 成功后仍用空数据的 `add-record` 重复追加一条（除非明确是「非 publish」草稿记录）。

---

## generation-history 字段（P0）

| 字段 | 说明 |
|------|------|
| `active` | 当前有效记录为 `true` |
| `superseded` | 同需求包被新 publish 覆盖的旧记录 |
| `status` | `published`（P0 仅 publish 写入） |
| `priority_percent` | 脚本从用例 JSON 统计 |
| `json_snapshot` | 正式 JSON 相对路径 |

---

## 相关文档

- [MEMORY-SCHEMA.md](MEMORY-SCHEMA.md)
- [LEARNING-RULES.md](LEARNING-RULES.md)
