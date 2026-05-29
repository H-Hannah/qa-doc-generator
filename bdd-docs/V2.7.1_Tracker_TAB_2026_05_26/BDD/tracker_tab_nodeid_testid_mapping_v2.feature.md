# Desk TAB Node ID 与 data-testid 映射 (v2 · 路由 `/desk*`)

## 1) 命名规则

- 统一格式: `页面-模块-元素-动作` (kebab-case)
- 页面前缀:
  - `desk-main` → `/desk`
  - `desk-list` → `/desk/list`
  - `desk-detail` → `/desk/:id`
  - `desk-empty` → `/desk` 空态
  - `desk-manage-drawer` → Manage Note 抽屉
  - `desk-delete-dialog` → Delete 确认弹窗

## 2) 主屏 `/desk`

| 元素 | node_id | data-testid | 动作 | 目标 |
|---|---|---|---|---|
| Eyebrow 标题 What I've Watched for You | `87715:35623` / `87676:36481` | `desk-main-eyebrow-title-view` | 查看 | 停留 |
| Summary 流式正文 | `87676:36482` | `desk-main-summary-stream-view` | 查看 | 停留 |
| What Ed Found 标题 | `87715:35629` / `87676:36487` | `desk-main-found-title-view` | 查看 | 停留 |
| What Ed Found 任务卡 | `87676:36489` (样例) | `desk-main-found-item-open-click` | 点击 | `/desk/:id` |
| Quiet 文案 | `87676:36528` | `desk-main-quiet-copy-view` | 查看 | 停留 |
| View all | `87715:35671` / `87676:36529` | `desk-main-quiet-view-all-click` | 点击 | `/desk/list` |
| 右上 All Notes | `87676:36471` / `87922:37565` | `desk-main-all-notes-click` | 点击 | `/desk/list` |
| Tell Ed to watch something | `87715:35674` / `87676:36532` | `desk-main-tell-ed-cta-click` | 点击 | `popup://chat-with-ed` |

> **文案**: Figma 主屏/No Signal 右上为 **All Notes**; PRD E2 目标 **My Trackers** — 自动化以实现稿为准。

## 3) No Trackers 空态 `87995:38255`

| 元素 | node_id | data-testid | 动作 | 目标 |
|---|---|---|---|---|
| 页面根 | `87995:38255` | `desk-empty-no-trackers-view` | 查看 | 停留 |
| Eyebrow Give me something to watch | `87995:38276` | `desk-empty-no-trackers-eyebrow-view` | 查看 | 停留 |
| 副文案 | `87995:38277` | `desk-empty-no-trackers-subtitle-view` | 查看 | 停留 |
| Help me track NVDA | `87995:38408` / `87995:38409` | `desk-empty-rec-nvda-click` | 点击 | 后端推荐/Offer |
| Help me track AI sector | `87995:38412` / `87995:38413` | `desk-empty-rec-ai-sector-click` | 点击 | 后端推荐/Offer |
| Tell Ed what to watch | `87995:38416` / `87995:38417` | `desk-empty-tell-ed-click` | 点击 | `popup://chat-with-ed` |

## 4) No Signal 空态 `87922:37554`

| 元素 | node_id | data-testid | 动作 | 目标 |
|---|---|---|---|---|
| 页面根 | `87922:37554` | `desk-empty-no-signal-view` | 查看 | 停留 |
| Eyebrow Nothing worth pulling you away | `87987:38249` | `desk-empty-no-signal-eyebrow-view` | 查看 | 停留 |
| 副文案 | `87987:38250` | `desk-empty-no-signal-subtitle-view` | 查看 | 停留 |
| All Notes | `87922:37565` | `desk-empty-all-notes-click` | 点击 | `/desk/list` |
| See what's moving / Catch up on the latest moves in Invest. | `87959:37817` / `87959:37821` / `87959:37823` | `desk-empty-see-moving-click` | 点击 | Invest Tab |
| Explore opportunities / Browse new ideas... | `88006:38430` / `88006:38434` / `88006:38435` | `desk-empty-explore-opportunities-click` | 点击 | Brief Tab |
| Ask Ed anything / Talk market... | `88006:38439` / `88006:38443` / `88006:38444` | `desk-empty-ask-ed-anything-click` | 点击 | `popup://chat-with-ed` |

Figma 卡片: [87959-37817](https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja?node-id=87959-37817)

## 5) 列表 `/desk/list` `87676:36618`

| 元素 | node_id | data-testid | 动作 | 目标 |
|---|---|---|---|---|
| 列表标题 All Notes | `87676:36625` | `desk-list-title-view` | 查看 | 停留 |
| 返回 | `87676:36623` | `desk-list-back-click` | 点击 | `/desk` |
| 任务卡 | `87676:36633` | `desk-list-item-open-click` | 点击 | `/desk/:id` |
| Active chip | `88035:37670` | `desk-list-active-chip-view` | 查看 | 停留 |
| Paused 行 | `87676:36687` | `desk-list-paused-chip-view` | 查看 | 停留 |

## 6) 详情 `/desk/:id` `87676:36690`

| 元素 | node_id | data-testid | 动作 | 目标 |
|---|---|---|---|---|
| 返回 | `87676:36695` / `87765:40773` | `desk-detail-back-click` | 点击 | 来源页 or `/desk` |
| Manage Note | `88125:5398` / `87676:36697` | `desk-detail-manage-open-click` | 点击 | Manage drawer |
| 任务名 | `87676:36706` / `87765:40788` | `desk-detail-title-view` | 查看 | 停留 |
| 状态行 Active · Total... | `87676:36708` | `desk-detail-status-line-view` | 查看 | 停留 |
| Support Goal | `87676:36714` / `87676:36715` | `desk-detail-support-goal-view` | 查看 | 停留 |
| Latest signals | `87676:36718` / `87765:40800` | `desk-detail-latest-title-view` | 查看 | 停留 |
| Ask Ed | `88252:37141` / `88252:37152` | `desk-detail-signal-ask-ed-click` | 点击 | `popup://chat-with-ed` |
| Dislike | `88006:38494` / `88006:38513` | `desk-detail-signal-dislike-click` | 点击 | 反馈 |
| History · N | `87676:36854` / `88328:6452` | `desk-detail-history-title-view` | 查看 | 停留 |
| History 项 | `87676:36860` | `desk-detail-history-item-click` | 点击 | History drawer (TBD) |

## 7) Manage drawer & Delete

| 元素 | node_id | data-testid | 动作 | 目标 |
|---|---|---|---|---|
| Drawer Active | `88109:39015` | `desk-manage-drawer-view` | 打开 | — |
| Drawer Paused | `87676:38021` | `desk-manage-drawer-view` | 打开 | — |
| 任务描述 | `88109:39030` | `desk-manage-task-desc-view` | 查看 | 停留 |
| Pause this desk | `88109:39045` | `desk-manage-pause-click` | 点击 | Paused |
| Restart this desk | `88125:5347` | `desk-manage-restart-click` | 点击 | Active |
| Delete trash | `88109:39044` / `88125:5348` | `desk-manage-delete-click` | 点击 | Delete dialog |
| Close X | `88109:39024` | `desk-manage-drawer-close-click` | 点击 | 关闭 |
| Delete 弹窗 | `87676:38564` | `desk-delete-confirm-dialog-view` | 查看 | — |
| 标题 Delete this note? | `I87676:38564;41:6506` | `desk-delete-confirm-title-view` | 查看 | — |
| Cancel | `I87676:38564;125:7269` | `desk-delete-confirm-cancel-click` | 点击 | 关闭 |
| Confirm | `I87676:38564;125:7278` | `desk-delete-confirm-confirm-click` | 点击 | Deleted |

## 8) Catch-up 全屏汇报 `88215:37163` (2026-05-29 MCP)

| 元素 | node_id | data-testid |
|------|---------|-------------|
| 根 | 88215:37163 | desk-catchup-root-view |
| Hi | 88215:37173 | desk-catchup-greeting-view |
| Layer2 | 88215:37174 | desk-catchup-title-view |
| Layer3 | 88215:37175 | desk-catchup-subtitle-view |
| Click to view | 88215:37167 | desk-catchup-click-to-view-click |

## 9) History Signal drawer

| 元素 | node_id | data-testid |
|------|---------|-------------|
| Drawer mobile | 87676:37793 | desk-detail-history-drawer-view |
| Sheet desktop | 88328:6237 | desk-detail-history-drawer-view |
| Close | 88149:5880 / 88328:6254 | desk-detail-history-drawer-close-click |

## 10) 仍待补

- Sign-in wall（87763:40559 区段无 Frame）
- History drawer 内 Ask Ed 按钮层
- Deleted archived 占位页
- Push 弹窗/系统通知、Summary/Catch-up 错误态、Tab 角标
