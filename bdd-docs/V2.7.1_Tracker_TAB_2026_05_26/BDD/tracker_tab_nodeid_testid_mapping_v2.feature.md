# Tracker TAB Node ID 与 data-testid 映射 (v2)

## 1) 命名规则

- 统一格式: `页面-模块-元素-动作` (kebab-case)
- 页面建议:
  - `trackers-main` -> `/trackers`
  - `trackers-list` -> `/trackers/list`
  - `trackers-detail` -> `/trackers/:id`
  - `trackers-empty` -> `/trackers`(空态)
  - `trackers-manage-drawer` -> 管理抽屉

## 2) 跳转/弹窗关键映射


| 页面                                 | 元素                         | node_id                                                   | data-testid                                      | 动作               | 目标                                                                  |
| ---------------------------------- | -------------------------- | --------------------------------------------------------- | ------------------------------------------------ | ---------------- | ------------------------------------------------------------------- |
| `/trackers`                        | What Ed Watched for You 标题 | `87715:35623` (desktop), `87676:36481` (mobile)           | `trackers-main-summary-title-view`               | 查看摘要标题           | 停留 `/trackers`                                                      |
| `/trackers`                        | What Ed Found 标题           | `87715:35629` (desktop), `87676:36487` (mobile)           | `trackers-main-found-title-view`                 | 查看新信号区块          | 停留 `/trackers`                                                      |
| `/trackers`                        | View all 文本按钮              | `87715:35671` (desktop), `87676:36529` (mobile)           | `trackers-main-quiet-view-all-click`             | 点击跳转列表           | `/trackers/list`                                                    |
| `/trackers`                        | Tell Ed to watch something | `87715:35674` (desktop), `87676:36532` (mobile)           | `trackers-main-empty-cta-click`                  | 点击拉起引导/会话        | `popup://build-tracker-drawer` (`87676:37793`)                      |
| `/trackers/list`                   | 返回箭头                       | `87676:36623` (mobile)                                    | `trackers-list-back-click`                       | 点击返回主屏           | `/trackers`                                                         |
| `/trackers/list`                   | 列表首项卡片                     | `87676:36633` (mobile)                                    | `trackers-list-item-open-click`                  | 点击进入详情           | `/trackers/:id`                                                     |
| `/trackers/:id`                    | 返回按钮 (Back)                | `87765:40773` (desktop), `87676:36695` (mobile)           | `trackers-detail-back-click`                     | 点击返回来源或主屏        | 来源页 or `/trackers`                                                  |
| `/trackers/:id`                    | Manage Note 按钮             | `88125:5854` (desktop), `87676:36697` (mobile icon)       | `trackers-detail-manage-open-click`              | 打开管理抽屉           | `popup://manage-task-action-sheet` (`87676:38021` or `88109:39015`) |
| `/trackers/:id`                    | Latest signals 标题          | `87765:40800` (desktop), `87676:36718` (mobile)           | `trackers-detail-latest-signals-title-view`      | 查看未读模块           | 停留 `/trackers/:id`                                                  |
| `/trackers/:id`                    | Latest signals 未读数 Tag     | `87765:40801` (desktop), `87676:36719` (mobile)           | `trackers-detail-latest-signals-unread-tag-view` | 查看未读计数           | 停留 `/trackers/:id`                                                  |
| `/trackers/:id`                    | Ask Ed 按钮(卡片1)             | `88252:37152` (desktop), `88006:38508`(actions container) | `trackers-detail-signal-ask-ed-click`            | 点击提问             | `popup://chat-with-ed`                                              |
| `/trackers/:id`                    | Dislike 按钮(卡片1)            | `88006:38513` (desktop), `88328:6365` (desktop alt)       | `trackers-detail-signal-dislike-click`           | 反馈不感兴趣           | 停留 `/trackers/:id`                                                  |
| `/trackers/:id`                    | History 标题                 | `88328:6452` (desktop), `87676:36854` (mobile)            | `trackers-detail-history-title-view`             | 查看历史区            | 停留 `/trackers/:id`                                                  |
| `/trackers/:id`                    | History 首项                 | `88328:6454` (desktop)                                    | `trackers-detail-history-item-click`             | 打开历史详情抽屉         | `popup://signal-history-drawer` (待补 node)                           |
| `popup://manage-task-action-sheet` | Pause this desk            | `88109:39045`                                             | `trackers-manage-drawer-pause-click`             | Active -> Paused | 关闭弹窗并刷新 `/trackers/:id`                                             |
| `popup://manage-task-action-sheet` | Restart this desk          | `88125:5347`                                              | `trackers-manage-drawer-restart-click`           | Paused -> Active | 关闭弹窗并刷新 `/trackers/:id`                                             |
| `popup://manage-task-action-sheet` | Delete(垃圾桶按钮)              | `88109:39044` / `88125:5348`                              | `trackers-manage-drawer-delete-click`            | 进入停止确认           | `popup://stop-tracker-confirm` (待补 node)                            |
| `popup://manage-task-action-sheet` | Close(X)                   | `88109:39024` / `88100:38435`                             | `trackers-manage-drawer-close-click`             | 关闭管理抽屉           | 返回 `/trackers/:id`                                                  |
| `/trackers` 空态                     | 空态页根节点                     | `87995:38255`                                             | `trackers-empty-screen-view`                     | 展示空态引导           | 停留 `/trackers`                                                      |
| `/trackers` 空态                     | Tell Ed what to watch 建议项  | `87995:38417`                                             | `trackers-empty-suggestion-click`                | 点击跳转会话构建追踪       | `popup://chat-with-ed`                                              |


## 3) 待补节点

- `View Details` 在当前 MCP 上下文未返回明确文本节点, 建议在 Figma 中选中该按钮后再次调用 `get_design_context` 补充 node_id。
- `stop-tracker-confirm` 确认弹窗节点在当前 section 未给出明确文本标识, 建议补抓该弹窗节点后更新映射。

