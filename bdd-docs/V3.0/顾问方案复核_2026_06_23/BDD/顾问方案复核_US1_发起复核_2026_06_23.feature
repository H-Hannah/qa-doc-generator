Feature: US1_发起并完成一次顾问方案复核

Background:
  假如 用户已登录 "Edgen"
  而且 系统已知该用户是否有可复用的理财 profile (目标/风险/持仓)

@ui @function
Scenario Outline: S1.0_-_从不同入口进入复核
  假如 用户处于 "<所在界面>"
  当 用户点击 "<触发动作>"
  那么 页面应该进入 Edggy 复核对话首屏
  而且 携带了对应的 "<携带参数>"
  # 元素定位:
  # - <定位元素名称>: node_id=<Node ID>, data-testid=<Test ID>
  # PRD 来源: US1 S1.0

  Examples:
    | 所在界面 | 触发动作 | 携带参数 | 定位元素名称 | Node ID | Test ID |
    | Plan 页 | "Second opinion" 卡片 | 无 | Plan 页复核卡片 | 94255-159657 | plan-review-card-click |
    | Onboarding 追问 | "Yes" (有理财顾问) | onboarding 已采集 profile | 选项-有顾问 | 94211-159527 | onb-option-yes-click |
    | 连账户检测主动提示卡 | "Yes" (复核这个账户) | 检测到的账户与产品线索 | 选项-复核 | 94174-159283 | detect-option-yes-click |

@ui @function
场景: S1.0_-_从_AI_Tab_附件菜单进入复核并验证_Placeholder
  假如 用户处于 "AI Tab 对话输入框"
  当 用户点击 "+" 图标展开附件菜单
  而且 用户点击 "Second opinion" 菜单项
  那么 对话框应该进入复核态
  而且 输入框的提示文案应该变为 "告诉 Ed 需要帮你 review 文件内容"
  # 元素定位:
  # - 附件菜单按钮: node_id=94255-159802, data-testid=chat-plus-btn-click
  # - 菜单项-复核顾问方案: node_id=94255-159944, data-testid=chat-menu-review-click
  # - 输入框提示文案: node_id=94103-25107, data-testid=chat-input-placeholder-view
  # PRD 来源: US1 S1.0

@ui @function
场景: S1.1_-_提供方案并生成单方向复核
  假如 用户已进入复核对话
  当 用户提供一份仅包含 "投资配置" 的顾问方案
  而且 Edggy 解析方案并识别出方向为 "投资配置"
  而且 Edggy 结合已有 profile 获取了所需的 "持仓/配置明细" 和 "风险偏好"
  那么 Edggy 应该在对话里内联生成该方向的复核内容
  而且 报告末尾应该包含 "见顾问提问清单"
  而且 不应该打开独立的报告页
  # 元素定位:
  # - 复核内容块: node_id=TBD, data-testid=review-content-block-view, note=动态生成内容
  # PRD 来源: US1 S1.1

@ui @function
场景: S1.2_-_缺目标适配信息先出客观发现并追问
  假如 用户提供了一份顾问方案
  而且 方案已识别，但用户的 profile 中缺失 "目标 & 时间线 + 占比"
  当 Edggy 解析完成
  那么 页面应该先生成不依赖目标的客观发现 (如费率/利益冲突)
  而且 Edggy 应该在对话里继续追问用户的目标
  而且 在没有目标时，绝对不能生成 "适配/目标可行性" 相关的结论
  # 元素定位:
  # - 客观发现内容块: node_id=TBD, data-testid=objective-findings-view, note=动态生成内容
  # PRD 来源: US1 S1.2

@ui @function
场景: S1.3_-_综合方案逐方向点亮
  假如 用户提供了一份 "综合全面" 的顾问方案
  当 方案中 "投资配置" 方向的材料已齐，但 "税务策略" 方向缺失 "上年报税表"
  那么 页面应该先就 "投资配置" 方向生成复核内容
  而且 Edggy 应该在对话里继续追问 "税务策略" 缺失的材料
  # 元素定位:
  # - 投资配置复核块: node_id=TBD, data-testid=invest-review-block-view, note=动态生成内容
  # PRD 来源: US1 S1.3

@ui @function
场景: S1.4_-_方案解析失败转手填兜底
  假如 用户上传了一张模糊的方案截图
  当 解析置信度低于阈值导致解析失败
  那么 页面应该提示解析失败
  而且 应该引导用户手填方案关键字段
  而且 最终生成的复核中应该标注 "信息来自用户手填"
  # 元素定位:
  # - 解析失败提示: node_id=TBD, data-testid=parse-failed-toast-view, note=异常兜底UI待Figma补充
  # PRD 来源: US1 S1.4

@ui @function
场景: S1.5_-_采集中途退出中断恢复
  假如 用户在复核生成前 (如正在回答追问时) 退出了页面
  当 用户重新发起复核
  那么 已上传的方案文件应该保留
  而且 未完成的对话采集应该从头重新进行
  而且 页面不应该展示任何半成品的复核内容
  # 元素定位:
  # - 方案文件附件: node_id=TBD, data-testid=attached-file-view, note=动态保留状态
  # PRD 来源: US1 S1.5