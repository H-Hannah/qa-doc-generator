# 可测性契约 — V2.7.1 Desk TAB

> 自 [`desk_tab_bdd_skill_run_2026_05_29.feature`](desk_tab_bdd_skill_run_2026_05_29.feature) 导出；核心 **73** 个 + Figma 刷新新增 **7** 个（DESK-075~077 / Delete 弹窗，待 FE 实现）。  
> **路由**：元素挂载所在页/层。`overlay://*` 为叠层；`popup://` / `tab://` / `deeplink://` / `global://` 为跨页能力。  
> **动作**：`查看` / `点击` / `打开`；点击/打开项在括号内注明目标路由。

| data-testid | 路由 | 动作 |
|-------------|------|------|
| `app-icon-badge-view` | `global://app-badge` | 查看 |
| `desk-catchup-click-to-view-click` | `overlay://catch-up` | 点击（→ `/desk`） |
| `desk-catchup-error-view` | `overlay://catch-up` | 查看 |
| `desk-catchup-greeting-view` | `overlay://catch-up` | 查看 |
| `desk-catchup-retry-click` | `overlay://catch-up` | 点击（→ `/desk`） |
| `desk-catchup-root-view` | `overlay://catch-up` | 查看 |
| `desk-catchup-screen-tap-click` | `overlay://catch-up` | 点击（→ `/desk`） |
| `desk-catchup-subtitle-view` | `overlay://catch-up` | 查看 |
| `desk-catchup-title-view` | `overlay://catch-up` | 查看 |
| `desk-cross-channel-read-sync-view` | `global://read-sync` | 查看 |
| `desk-delete-confirm-cancel-click` | `overlay://delete-dialog` | 点击（→ `overlay://manage-drawer`） |
| `desk-delete-confirm-confirm-click` | `overlay://delete-dialog` | 点击（→ `/desk/:id`） |
| `desk-delete-confirm-dialog-view` | `overlay://delete-dialog` | 查看 |
| `desk-delete-confirm-title-view` | `overlay://delete-dialog` | 查看 |
| `desk-list-search-input-view` | `/desk/list` | 查看 |
| `desk-list-sort-confirm-click` | `overlay://list-sort-drawer` | 点击（→ `/desk/list`） |
| `desk-list-sort-drawer-view` | `overlay://list-sort-drawer` | 打开 |
| `desk-list-sort-open-click` | `/desk/list` | 点击（→ `overlay://list-sort-drawer`） |
| `desk-list-sort-option-credit-click` | `overlay://list-sort-drawer` | 点击（停留 drawer） |
| `desk-main-skeleton-view` | `/desk` | 查看 |
| `desk-detail-archived-view` | `/desk/:id` | 查看 |
| `desk-detail-back-click` | `/desk/:id` | 点击（→ `/desk` 或 `/desk/list`） |
| `desk-detail-history-drawer-ask-ed-click` | `overlay://history-drawer` | 点击（→ `popup://chat-with-ed`） |
| `desk-detail-history-drawer-close-click` | `overlay://history-drawer` | 点击（→ `/desk/:id`） |
| `desk-detail-history-drawer-view` | `overlay://history-drawer` | 打开 |
| `desk-detail-history-item-click` | `/desk/:id` | 点击（→ `overlay://history-drawer`） |
| `desk-detail-history-title-view` | `/desk/:id` | 查看 |
| `desk-detail-latest-title-view` | `/desk/:id` | 查看 |
| `desk-detail-manage-open-click` | `/desk/:id` | 点击（→ `overlay://manage-drawer`） |
| `desk-detail-page-view` | `/desk/:id` | 查看 |
| `desk-detail-read-trigger-view` | `/desk/:id` | 查看 |
| `desk-detail-signal-anchor-view` | `/desk/:id` | 查看 |
| `desk-detail-signal-ask-ed-click` | `/desk/:id` | 点击（→ `popup://chat-with-ed`） |
| `desk-detail-signal-card-view` | `/desk/:id` | 查看 |
| `desk-detail-signal-dislike-click` | `/desk/:id` | 点击（停留 `/desk/:id`） |
| `desk-detail-status-line-view` | `/desk/:id` | 查看 |
| `desk-detail-support-goal-view` | `/desk/:id` | 查看 |
| `desk-detail-title-view` | `/desk/:id` | 查看 |
| `desk-empty-all-notes-click` | `/desk` | 点击（→ `/desk/list`） |
| `desk-empty-ask-ed-anything-click` | `/desk` | 点击（→ `popup://chat-with-ed`） |
| `desk-empty-explore-opportunities-click` | `/desk` | 点击（→ `tab://brief`） |
| `desk-empty-no-signal-eyebrow-view` | `/desk` | 查看 |
| `desk-empty-no-signal-subtitle-view` | `/desk` | 查看 |
| `desk-empty-no-signal-view` | `/desk` | 查看 |
| `desk-empty-no-trackers-eyebrow-view` | `/desk` | 查看 |
| `desk-empty-no-trackers-subtitle-view` | `/desk` | 查看 |
| `desk-empty-no-trackers-view` | `/desk` | 查看 |
| `desk-empty-rec-ai-sector-click` | `/desk` | 点击（→ `popup://chat-with-ed`） |
| `desk-empty-rec-nvda-click` | `/desk` | 点击（→ `popup://chat-with-ed`） |
| `desk-empty-see-moving-click` | `/desk` | 点击（→ `tab://invest`） |
| `desk-empty-sign-in-wall-view` | `/desk` | 查看 |
| `desk-empty-tell-ed-click` | `/desk` | 点击（→ `popup://chat-with-ed`） |
| `desk-list-active-chip-view` | `/desk/list` | 查看 |
| `desk-list-back-click` | `/desk/list` | 点击（→ `/desk`） |
| `desk-list-item-open-click` | `/desk/list` | 点击（→ `/desk/:id`） |
| `desk-list-page-view` | `/desk/list` | 查看 |
| `desk-list-paused-chip-view` | `/desk/list` | 查看 |
| `desk-list-title-view` | `/desk/list` | 查看 |
| `desk-main-all-notes-click` | `/desk` | 点击（→ `/desk/list`） |
| `desk-main-eyebrow-title-view` | `/desk` | 查看 |
| `desk-main-found-item-open-click` | `/desk` | 点击（→ `/desk/:id`） |
| `desk-main-found-title-view` | `/desk` | 查看 |
| `desk-main-quiet-copy-view` | `/desk` | 查看 |
| `desk-main-quiet-view-all-click` | `/desk` | 点击（→ `/desk/list`） |
| `desk-main-summary-error-view` | `/desk` | 查看 |
| `desk-main-summary-retry-click` | `/desk` | 点击（停留 `/desk`） |
| `desk-main-summary-stream-view` | `/desk` | 查看 |
| `desk-main-tell-ed-cta-click` | `/desk` | 点击（→ `popup://chat-with-ed`） |
| `desk-manage-delete-click` | `overlay://manage-drawer` | 点击（→ `overlay://delete-dialog`） |
| `desk-manage-drawer-close-click` | `overlay://manage-drawer` | 点击（→ `/desk/:id`） |
| `desk-manage-drawer-view` | `overlay://manage-drawer` | 打开 |
| `desk-manage-pause-click` | `overlay://manage-drawer` | 点击（停留 `overlay://manage-drawer`） |
| `desk-manage-restart-click` | `overlay://manage-drawer` | 点击（停留 `overlay://manage-drawer`） |
| `desk-manage-task-desc-view` | `overlay://manage-drawer` | 查看 |
| `desk-notification-bell-view` | `global://notification-bell` | 点击 |
| `desk-push-dont-show-again-confirm-view` | `overlay://push-pre-permission` | 点击（停留 `overlay://push-pre-permission`） |
| `desk-push-notification-view` | `deeplink://push` | 查看 |
| `desk-push-p1-aggregate-view` | `deeplink://push` | 查看 |
| `desk-push-pre-permission-dialog-view` | `overlay://push-pre-permission` | 查看 |
| `desk-read-status-sync-view` | `global://read-sync` | 查看 |
| `desk-tab-badge-view` | `global://tab-badge` | 查看 |

**Figma 待稿**（`node_id=TBD`）：`desk-empty-sign-in-wall-view`、`desk-main-summary-retry-click`、`desk-catchup-error-view`、`desk-catchup-retry-click`、`desk-detail-archived-view`、`desk-detail-history-drawer-ask-ed-click`、Push/铃铛/角标相关项。
