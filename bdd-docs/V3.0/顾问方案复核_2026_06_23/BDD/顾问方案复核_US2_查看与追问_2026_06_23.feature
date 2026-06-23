Feature: US2_查看与追问复核报告

Background:
  假如 用户已登录 "Edgen"
  而且 复核由 US1 在 Ed 对话里内联生成完成

@ui @function
场景: S2.1_-_在对话里查看复核及提问清单
  当 Edggy 生成完整的复核内容
  那么 复核应该作为内容块内联呈现在对话里
  而且 顶部应该包含一句话总评
  而且 中间应该按命中方向组织发现 (带 🔴/🟡/🟢 标注)
  而且 末尾应该汇总 "见顾问提问清单"
  而且 页面不应该提供导出、下载或分享按钮
  # 元素定位:
  # - 复核内容块: node_id=TBD, data-testid=review-content-block-view, note=动态生成内容
  # PRD 来源: US2 S2.1

@ui @function
场景: S2.2_-_就复核继续追问且不违背合规红线
  假如 用户正在查看复核内容
  当 用户在对话里就某条发现继续追问 (例如："什么是A类份额？")
  那么 Edggy 应该在对话里继续解答
  而且 Edggy 绝对不能下达 "该换/该买" 的指令结论
  而且 建议的落点必须是 "建议你问顾问 X"
  # 元素定位:
  # - 追问输入框: node_id=TBD, data-testid=followup-input-fill, note=复用通用对话输入框
  # PRD 来源: US2 S2.2

@ui @function
场景: S2.3_-_复核内容生成或加载失败
  假如 对话里复核内容正在生成或拉取
  当 生成超时或出错
  那么 对话内应该展示失败态
  而且 应该提供重试按钮
  而且 重试操作不应该影响已上传的方案与已采集的材料
  # 元素定位:
  # - 失败重试按钮: node_id=TBD, data-testid=generate-retry-btn-click, note=异常兜底UI待Figma补充
  # PRD 来源: US2 S2.3