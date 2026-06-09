# 记忆数据结构

定义 `.memory` 目录中各文件的数据结构，支撑跨会话自学习。

## .memory 目录结构

```
.memory/
├── project-context.json      # 项目上下文信息
├── terminology.json          # 领域术语库（自动学习 + 手动添加）
├── generation-history.json   # 生成历史（质量趋势分析）
├── user-preferences.json     # 用户偏好（自动记忆）
└── ambiguity-decisions.json  # 歧义决策记录（避免重复询问）
```

## 各文件 Schema

### project-context.json

项目基本信息，首次 `init` 时创建。

```json
{
  "project_name": "string",
  "initialized_at": "ISO datetime",
  "requirements_dir": "requirements/",
  "output_dir": "test-docs/"
}
```

### terminology.json

领域术语和模块缩写，解析需求时自动提取 + 用户手动补充。

```json
{
  "domain_terms": {
    "GMV": "商品交易总额",
    "SKU": "库存单位"
  },
  "module_abbreviations": {
    "登录": "LOGIN",
    "订单": "ORDER"
  }
}
```

**自学习规则**：
- 解析需求时自动识别 `术语（解释）`、`缩写：全称` 等模式
- 用户修正术语时询问是否记住
- 跨会话复用，减少重复提取

### generation-history.json

生成历史，用于质量趋势分析和生成策略优化。

```json
{
  "generations": [
    {
      "date": "ISO datetime",
      "type": "test_case",
      "source": "requirements/用户登录模块_PRD.md",
      "source_dir": "requirements/v1.2.0",
      "requirement_version": "v1.2.0",
      "requirement_id": "login-feature",
      "requirement_name": "用户登录",
      "resolved_sources": [
        "requirements/v1.2.0/product/prd.md",
        "/Users/nancy/local_project/other-project/docs/v1.2.0/tech/tech-design.md"
      ],
      "output_dir": "test-docs/v1.2.0/login-feature",
      "output": "test-docs/v1.2.0/login-feature/v1.2.0-用户登录-测试用例.xmind",
      "case_count": 42,
      "coverage_rate": "100%",
      "priority_distribution": { "P0": 5, "P1": 16, "P2": 17, "P3": 4 },
      "modules": ["用户名密码登录", "手机号验证码登录", "第三方登录"],
      "tag": "C端",
      "output_mode": "business_review",
      "applied_function_rules": ["列表", "按钮"],
      "applied_domain_rules": ["membership-payment"],
      "checker_skipped": false,
      "checker_verdict": "pass_with_warnings",
      "checker_score": 86,
      "checker_report": "test-docs/v1.2.0/login-feature/v1.2.0-用户登录-质检报告.json",
      "common_gaps": [
        "Android 麦克风权限永久拒绝后的设置引导"
      ]
    }
  ]
}
```

**质检相关字段**（Phase 3.5 / Phase 4，可选）：

| 字段 | 说明 |
|------|------|
| `checker_skipped` | 用户跳过 Phase 3.5 时为 `true` |
| `checker_verdict` | `pass` / `pass_with_warnings` / `fail` |
| `checker_score` | 0–100 |
| `checker_report` | `*-质检报告.json` 相对项目根路径 |
| `common_gaps` | 字符串数组，可复现遗漏场景，供下次生成参考 |

**P0 写入方式**：优先由 `publish_test_artifacts.py` → `record_from_publish` 自动追加；同 `requirement_id` 的旧记录设 `active: false`、`superseded: true`。

**自学习规则**：
- 每次发布后自动写入，积累质量基线
- 下次生成同类需求时参考历史分布（如 P0 占比偏高则自动提示）
- 统计常见模块，优化场景覆盖模式
- 记录本次使用的版本目录、需求包、输出目录和外部资料清单，确保输入输出都可追溯

### user-preferences.json

用户交互偏好，自动记忆操作习惯。

```json
{
  "default_output_dir": "./test-docs",
  "show_samples_in_preview": true,
  "show_applied_rules_in_preview": true,
  "auto_confirm_parsing": false,
  "ambiguity_handling": "ask | skip | mark",
  "priority_distribution": {
    "p0_min": 10,
    "p0_max": 15,
    "warn_on_imbalance": true
  },
  "default_output_mode": "business_review | qa_execution",
  "preferred_domain_rules": [],
  "default_tag": "C端",
  "step_granularity": "fine | normal | coarse",
  "title_style": null,
  "updated_at": "ISO datetime"
}
```

**字段说明**：
| 字段 | 说明 |
|------|------|
| `default_output_dir` | XMind 输出目录 |
| `show_samples_in_preview` | 预览时展示样例 |
| `show_applied_rules_in_preview` | 预览时展示本次命中的功能规则和领域规则 |
| `auto_confirm_parsing` | 自动确认解析结果 |
| `ambiguity_handling` | 歧义处理策略：`ask` 询问 / `skip` 跳过 / `mark` 标记 |
| `priority_distribution` | P0 占比偏好 + 失衡警告开关 |
| `default_output_mode` | 默认输出模式：`business_review` 业务评审 / `qa_execution` QA 执行 |
| `preferred_domain_rules` | 用户常用或偏好的领域规则列表，仅作优先提示，不强制触发 |
| `default_tag` | 上次选择的标签值，下次可作为默认建议 |
| `step_granularity` | 用例步骤粒度：`fine` 细化 / `normal` 默认 / `coarse` 粗略 |
| `title_style` | 用户偏好的用例标题风格（如“输入X，结果Y”），null 表示未设置 |

### ambiguity-decisions.json

歧义决策记录，避免相同歧义反复询问用户。

```json
{
  "decisions": [
    {
      "date": "2026-02-25",
      "type": "BOUNDARY_UNCLEAR",
      "context": "密码复杂度",
      "original_text": "密码应有足够的复杂度",
      "user_decision": "长度8-20位，必须包含大小写字母和数字",
      "applied_to": ["REQ_001"]
    }
  ]
}
```

**自学习规则**：
- 每次歧义决策自动存入
- 后续遇到相似歧义时自动复用历史决策

---

## 记忆更新规则

| 时机 | 更新操作 | 脚本调用 |
|------|---------|---------|
| 首次使用 | 创建所有文件 | `memory_manager.py --action init` |
| 解析需求 | 提取新术语 | `memory_manager.py --action update --type terminology --data '{...}'` |
| 处理歧义 | 记录决策 | `memory_manager.py --action add-ambiguity --data '{...}'` |
| 生成完成 | 写入历史 | `memory_manager.py --action add-record --data '{...}'` |
| 用户反馈 | 更新偏好 | `memory_manager.py --action set-pref --key <键> --value <值>` |
| 用户要求 | 清除所有 | `memory_manager.py --action clear` |

## 使用示例

```bash
# 初始化记忆
python3 memory_manager.py --action init --project "${SKILL_ROOT}"

# 读取记忆
python3 memory_manager.py --action read --project "${SKILL_ROOT}" --type user_preferences

# 更新术语
python3 memory_manager.py --action update --project "${SKILL_ROOT}" --type terminology \
  --data '{"domain_terms": {"SKU": "库存单位"}}'

# 添加生成记录
python3 memory_manager.py --action add-record --project "${SKILL_ROOT}" \
  --data '{"type":"test_case","source":"requirements/用户登录模块_PRD.md","output":"test-docs/testcases_20260225143022.xmind","case_count":42,"coverage_rate":"100%"}'

# 记录歧义决策
python3 memory_manager.py --action add-ambiguity --project "${SKILL_ROOT}" \
  --data '{"type":"BOUNDARY_UNCLEAR","context":"密码复杂度","user_decision":"8-20位含大小写字母和数字"}'

# 查找历史歧义
python3 memory_manager.py --action find-ambiguity --project "${SKILL_ROOT}" \
  --type "BOUNDARY_UNCLEAR" --context "密码"

# 设置用户偏好
python3 memory_manager.py --action set-pref --project "${SKILL_ROOT}" \
  --key "default_tag" --value '"C端"'

# 清除记忆
python3 memory_manager.py --action clear --project "${SKILL_ROOT}"
```
