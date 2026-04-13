# 业务规则导航

项目业务背景已独立到：

- `../../../../../references/PROJECT-BACKGROUND.md`

---

## 规则导航

本项目已将原有“业务测试规则”拆分为三层结构：

1. `GENERAL-CASE-RULES.md`
   - 所有测试用例必须遵守的通用编写与质量规则
2. `GENERIC-FUNCTION-RULES.md`
   - 列表、输入框、按钮、上传、导入导出等通用功能规则
3. `DOMAIN-RULES-INDEX.md`
   - 按业务特征自动触发的领域专项规则索引

---

## 如何使用

- 生成时始终先应用 `GENERAL-CASE-RULES.md`
- 再按需求涉及的功能类型应用 `GENERIC-FUNCTION-RULES.md`
- 再按业务关键词与语义信号扫描 `DOMAIN-RULES-INDEX.md`
- 若命中领域规则，再加载对应 `domain-rules/*.md`

---

## 当前已支持的领域规则

- `membership-payment`：会员 / 支付 / 退款

---

## 兼容说明

为兼容旧引用路径，`SKILL.md` 仍会保留对本文件的引用说明；但新增规则请优先维护到以下文件：

- `GENERAL-CASE-RULES.md`
- `GENERIC-FUNCTION-RULES.md`
- `DOMAIN-RULES-INDEX.md`
- `domain-rules/*.md`
