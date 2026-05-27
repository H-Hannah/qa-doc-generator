# language: zh-CN
功能: V2.7.1 APP 结构调整
  为了让用户在新版 App 中更清楚地找到 Invest、Explore、Tracker 和 Ed
  作为 App 用户
  我希望顶部 Bar、底部 Tab、Chat 入口和上传能力按 V2.7.1 PRD 生效

@ui @function @smoke
场景: APP-STRUCT-001 - 主 Tab 页面显示统一简洁顶部 Bar
  假如 用户已使用有效账号登录 App
  而且 用户进入 "/invest"、"/explore" 或 "/trackers" 任一主 Tab 页面
  当 用户查看页面顶部 Bar
  那么 应该显示左侧"☰"汉堡菜单按钮
  而且 应该显示右侧"Upgrade"按钮或按用户身份显示"Renew"按钮
  而且 不应该显示顶部搜索入口
  而且 不应该显示顶部全局铃铛入口
  # UI 元素: APP_TOP_BAR_CONTAINER, APP_TOP_BAR_HAMBURGER_BTN, APP_TOP_BAR_UPGRADE_BTN, APP_TOP_BAR_SEARCH_REMOVED, APP_TOP_BAR_BELL_REMOVED
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42577:3581
  # PRD 来源: 第 3.2 章 逐流程详述 - F1 顶部 Bar 调整

@ui @function @smoke
场景: APP-STRUCT-002 - 非主 Tab 页面不显示统一顶部 Bar
  假如 用户已使用有效账号登录 App
  而且 用户进入 Chat 页、My 页、详情页或二级页
  当 用户查看页面顶部区域
  那么 不应该显示统一顶部 Bar
  而且 页面顶部应该由当前页面自身控制
  # UI 元素: APP_TOP_BAR_CONTAINER
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42577:3581
  # PRD 来源: 第 3.2 章 逐流程详述 - F1 顶部 Bar 显示规则

@ui @function @smoke
场景: APP-STRUCT-003 - 底部主入口顺序为 Invest Explore Tracker 和 ed 按钮
  假如 用户已使用有效账号登录 App
  而且 用户位于主 Tab 页面
  当 用户查看底部 Tab Bar
  那么 应该从左到右显示"Invest"、"Explore"、"Tracker"三个主 Tab
  而且 应该在右侧显示独立"ed:"按钮
  而且 "ed:"按钮应该是独立 action 而不是 Tab
  # UI 元素: APP_BOTTOM_NAV_CONTAINER, APP_BOTTOM_NAV_INVEST_TAB, APP_BOTTOM_NAV_EXPLORE_TAB, APP_BOTTOM_NAV_TRACKER_TAB, APP_BOTTOM_NAV_ED_BUTTON
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42970:7577
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42970:7592
  # PRD 来源: 第 3.2 章 逐流程详述 - F2 底部 Tab Bar 重组

@ui @function @smoke
场景: APP-STRUCT-004 - 底部 Tab 点击后进入对应路由
  假如 用户已使用有效账号登录 App
  而且 用户正在查看底部 Tab Bar
  当 用户点击"Invest"Tab
  那么 应该进入"/invest"页面
  当 用户点击"Explore"Tab
  那么 应该进入"/explore"页面
  当 用户点击"Tracker"Tab
  那么 应该进入"/trackers"页面
  # UI 元素: APP_BOTTOM_NAV_INVEST_TAB, APP_BOTTOM_NAV_EXPLORE_TAB, APP_BOTTOM_NAV_TRACKER_TAB
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42970:7577
  # PRD 来源: 第 3.2 章 逐流程详述 - F2 底部 Tab 路由规则

@ui @function @edge-case
场景: APP-STRUCT-005 - Tracker Tab 未读红点与其他红点源独立显示
  假如 用户存在未读 Tracker Signal
  而且 用户同时存在未读 chat 消息
  当 用户查看底部导航和 App 角标
  那么 "Tracker"Tab 应该显示未读红点
  而且 "ed:"按钮应该显示未读动画或未读标识
  而且 App 角标应该按所有 Active 任务未读 Signal 总数独立显示
  而且 三个红点源不应该合并或叠层展示
  # UI 元素: APP_BOTTOM_NAV_TRACKER_UNREAD_DOT, APP_BOTTOM_NAV_ED_UNREAD_ANIMATION
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42970:7577
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42970:7592
  # PRD 来源: 第 3.2 章 逐流程详述 - F2 三个红点源相互独立

@ui @function @smoke
场景: APP-STRUCT-006 - ed 按钮在主 Tab 常驻并在 Chat 页面隐藏
  假如 用户已使用有效账号登录 App
  而且 用户位于"/invest"、"/explore"或"/trackers"页面
  当 用户查看底部右侧区域
  那么 应该显示"ed:"按钮
  当 用户点击"ed:"按钮
  那么 应该进入最近 active 的 chat thread
  当 用户进入"/chat"页面
  那么 不应该显示"ed:"按钮
  # UI 元素: APP_BOTTOM_NAV_ED_BUTTON, APP_BOTTOM_NAV_HIDDEN_ON_CHAT
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42970:7592
  # PRD 来源: 第 3.2 章 逐流程详述 - F2 ed: 按钮规则

@ui @function @smoke
场景: APP-STRUCT-007 - Chat 头部显示独立 New Chat icon 和更多菜单
  假如 用户已使用有效账号登录 App
  而且 用户进入 Chat 页面
  当 用户查看 Chat 头部右侧
  那么 应该显示"✏️"New Chat icon
  而且 应该显示"⋯"菜单 icon
  当 用户点击"✏️"New Chat icon
  那么 应该立即创建新 thread
  而且 应该进入新 thread 的空白 chat
  # UI 元素: CHAT_HEADER_CONTAINER, CHAT_HEADER_NEW_CHAT_ICON, CHAT_HEADER_MORE_MENU_ICON
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42499:18144
  # PRD 来源: 第 3.2 章 逐流程详述 - F3 Chat 头部布局

@ui @function @smoke
场景: APP-STRUCT-008 - Chat 更多菜单只显示四个管理项
  假如 用户已使用有效账号登录 App
  而且 用户位于 Chat 页面
  当 用户点击"⋯"菜单 icon
  那么 应该展开 Chat 管理菜单
  而且 应该显示"Bookmark"菜单项
  而且 应该显示"Share"菜单项
  而且 应该显示"Rename"菜单项
  而且 应该显示"History"菜单项
  而且 不应该显示"New Chat"菜单项
  # UI 元素: CHAT_HEADER_MORE_MENU_ICON, CHAT_MORE_MENU_CONTAINER, CHAT_MORE_MENU_BOOKMARK_ITEM, CHAT_MORE_MENU_SHARE_ITEM, CHAT_MORE_MENU_RENAME_ITEM, CHAT_MORE_MENU_HISTORY_ITEM, CHAT_MORE_MENU_NEW_CHAT_REMOVED
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42877:14632
  # PRD 来源: 第 3.2 章 逐流程详述 - F3 Chat ⋯ 菜单

@ui @function @edge-case
场景: APP-STRUCT-009 - New Chat 创建失败时显示英文 Toast 并保留当前会话
  假如 用户已使用有效账号登录 App
  而且 用户位于当前 active chat thread
  当 用户点击"✏️"New Chat icon
  而且 后端创建新 thread 失败
  那么 应该显示 Toast 文案"Failed to create new chat, try again"
  而且 用户应该保留在当前 active chat thread
  # UI 元素: CHAT_HEADER_NEW_CHAT_ICON, CHAT_HEADER_NEW_CHAT_TOAST
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42499:18144
  # PRD 来源: 第 3.2 章 逐流程详述 - F3 异常态

@ui @function @smoke
场景: APP-STRUCT-010 - 带问题内容入口拉起 Chat 后直接发送问题
  假如 用户已使用有效账号登录 App
  而且 用户存在最近 active 的 chat thread
  当 用户从带问题内容的卡片 CTA 拉起 Chat
  那么 应该进入最近 active 的 chat thread
  而且 问题内容应该直接作为用户消息发送到当前 thread
  而且 不应该将问题内容预置在输入框中等待用户确认
  而且 应该显示 Ed 正在 thinking 或回答中状态
  # UI 元素: CHAT_AUTO_SEND_USER_MESSAGE, CHAT_INPUT_TEXT_FIELD, CHAT_THINKING_INDICATOR
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42499:18144
  # PRD 来源: 第 3.2 章 逐流程详述 - F3 Chat 入口全局规则

@ui @function @edge-case
场景: APP-STRUCT-011 - 自动发送失败时展示失败消息和 Retry 按钮
  假如 用户已使用有效账号登录 App
  而且 用户从带问题内容的入口拉起 Chat
  当 chat_auto_send 网络失败
  那么 应该进入 Chat 页面
  而且 应该显示用户消息和发送失败状态
  而且 应该显示"Retry"按钮
  而且 用户可以继续使用 Chat 其他交互
  # UI 元素: CHAT_AUTO_SEND_USER_MESSAGE, CHAT_AUTO_SEND_FAILURE_RETRY_BTN
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42499:18144
  # PRD 来源: 第 3.2 章 逐流程详述 - F3 异常态

@ui @function @smoke
场景: APP-STRUCT-012 - Chat 输入框上传入口展开三种选项
  假如 用户已使用有效账号登录 App
  而且 用户进入 Chat 页面
  当 用户查看 Chat 输入框默认态
  那么 应该显示"+"上传 icon
  当 用户点击"+"上传 icon
  那么 应该展开上传 dropdown
  而且 应该显示"Photo"选项
  而且 应该显示"Camera"选项
  而且 应该显示"Files"选项
  # UI 元素: CHAT_INPUT_DEFAULT_CONTAINER, CHAT_INPUT_UPLOAD_PLUS_ICON, CHAT_UPLOAD_DROPDOWN_CONTAINER, CHAT_UPLOAD_DROPDOWN_PHOTO_OPTION, CHAT_UPLOAD_DROPDOWN_CAMERA_OPTION, CHAT_UPLOAD_DROPDOWN_FILES_OPTION
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42783:15295
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42499:18144
  # PRD 来源: 第 3.2 章 逐流程详述 - F4 Chat 上传图片和文件能力

@ui @function @smoke
场景: APP-STRUCT-013 - 附件在输入框中展示上传中成功失败和通用文件态
  假如 用户已使用有效账号登录 App
  而且 用户位于 Chat 输入框
  当 用户添加图片或文件附件
  那么 上传中附件应该显示半透明缩略图或占位、spinner、文件名和删除按钮
  当 附件上传成功
  那么 应该显示缩略图或文件 icon、文件名和删除按钮
  当 附件上传失败
  那么 应该显示红色边框、红色错误标识、文件名和删除按钮
  当 附件是 PDF、DOCX、XLSX、CSV 或 TXT 等通用文件
  那么 应该显示文件类型 icon、文件名和删除按钮
  # UI 元素: CHAT_ATTACHMENT_LOADING_CONTAINER, CHAT_ATTACHMENT_LOADING_THUMBNAIL, CHAT_ATTACHMENT_LOADING_SPINNER, CHAT_ATTACHMENT_LOADING_FILENAME, CHAT_ATTACHMENT_LOADING_DELETE_BTN, CHAT_ATTACHMENT_SUCCESS_CONTAINER, CHAT_ATTACHMENT_SUCCESS_THUMBNAIL, CHAT_ATTACHMENT_SUCCESS_FILENAME, CHAT_ATTACHMENT_SUCCESS_DELETE_BTN, CHAT_ATTACHMENT_FAIL_CONTAINER, CHAT_ATTACHMENT_FAIL_RED_BORDER, CHAT_ATTACHMENT_FAIL_ERROR_ICON, CHAT_ATTACHMENT_FAIL_FILENAME, CHAT_ATTACHMENT_FAIL_DELETE_BTN, CHAT_ATTACHMENT_GENERIC_FILE_CONTAINER, CHAT_ATTACHMENT_GENERIC_FILE_ICON, CHAT_ATTACHMENT_GENERIC_FILENAME, CHAT_ATTACHMENT_GENERIC_DELETE_BTN
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42783:15294
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42925:14697
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42783:15358
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42960:4913
  # PRD 来源: 第 3.2 章 逐流程详述 - F4 输入框附件态

@ui @function @edge-case
场景: APP-STRUCT-014 - 上传附件超限和解析失败时展示明确反馈
  假如 用户已使用有效账号登录 App
  而且 用户位于 Chat 输入框
  当 用户上传第 6 个附件
  那么 应该显示提示文案"Some of your files could not be uploaded because you can only upload 5 attachments at a time"
  而且 应该拒绝继续添加附件
  当 用户上传单个图片大于 10MB 或单个文件大于 25MB
  那么 应该显示 Toast 文案"File too large (image <= 10MB / file <= 25MB)"
  当 用户上传不支持的文件格式
  那么 应该显示 Toast 文案"Format not supported"
  当 Ed 解析附件失败或超时
  那么 Chat 内应该显示"Ed 暂时无法解析这个文件，请描述一下内容我帮你看"
  # UI 元素: CHAT_UPLOAD_COUNT_LIMIT_SNACKBAR, CHAT_UPLOAD_COUNT_LIMIT_TEXT, CHAT_UPLOAD_SIZE_LIMIT_TOAST, CHAT_UPLOAD_FORMAT_ERROR_TOAST, CHAT_PARSE_ERROR_MESSAGE
  # 设计参考 LINK: https://www.figma.com/design/1zC2JgkRbQzt1bBM3BmWQw?node-id=42930:14778
  # PRD 来源: 第 3.2 章 逐流程详述 - F4 异常态处理

