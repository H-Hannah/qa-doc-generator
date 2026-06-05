import json

file_path = "tmp/cases_20260512135400.json"
with open(file_path, "r") as f:
    cases = json.load(f)

new_cases = [
  {
    "模块": ["Thinking Process", "思考详情展开页 (Figma隐藏特性)"],
    "用例标题": "点击进行中或完成态状态条展开思考步骤详情",
    "优先级": "P0",
    "需求ID": "REQ-V2.7.0-THINK-05",
    "设计方法": ["ST", "EP"],
    "步骤": [
      {"操作": "1. 触发回答生成，点击进行中或完成态的 thinking row 状态条", "预期": "1. 唤起底部半屏或弹窗(Bottom Sheet/Modal)展示详细思考过程"},
      {"操作": "2. 观察详情页标题与内容", "预期": "2. 顶部展示标题“Thinking steps”，下方以列表或时间轴形式展示多个具体的思考节点（如“Charting Data Updates”、“I've begun data consolidation...”等）"}
    ],
    "标签": "App"
  },
  {
    "模块": ["Thinking Process", "思考详情展开页 (Figma隐藏特性)"],
    "用例标题": "详情展开页内包含收起交互与Done按钮",
    "优先级": "P1",
    "需求ID": "REQ-V2.7.0-THINK-05",
    "设计方法": ["ST"],
    "步骤": [
      {"操作": "1. 展开 Thinking steps 详情页", "预期": "1. 详情页底部包含明确的“Done”按钮"},
      {"操作": "2. 点击“Done”按钮，或者点击遮罩层/下滑手势收起", "预期": "2. 详情弹窗收起，回到 Chat 对话页，不影响回答结果的正常展示"}
    ],
    "标签": "App"
  }
]

cases.extend(new_cases)

with open(file_path, "w") as f:
    json.dump(cases, f, indent=2, ensure_ascii=False)
