#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""将 US 骨架细节版用例重排为用户旅程顺序，并润色为业务可读语言。"""

from __future__ import annotations

import argparse
import copy
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

from generate_markdown_cases import generate_markdown
from generate_xmind import generate_xmind
from v28_priority_policy import apply_onboarding_priority
from backend_onboarding_cases import (
    BACKEND_CASES,
    BACKEND_FLOW_OVERVIEW,
    BACKEND_MODULE_BY_REQ,
    BACKEND_PHASE_MODULE,
    BACKEND_REQ_PHASE,
)

PRIORITY_ORDER = {"P0": 0, "P1": 1, "P2": 2, "P3": 3}

# 模块分支排序：同模块用例在 JSON / XMind / MD 中连续出现
MODULE_BRANCH_ORDER: list[tuple[str, ...]] = [
    ("前置准备", "Goal门禁与路由"),
    ("前置准备", "用户登录"),
    ("前置准备", "输入昵称"),
    ("健康体检流程", "选择Goal方向", "通用"),
    ("健康体检流程", "选择Goal方向", "场景"),
    ("健康体检流程", "多轮问答"),
    ("健康体检流程", "问诊与连账户"),
    ("健康体检流程", "持仓绑定"),
    ("健康体检流程", "体检报告"),
    ("健康体检流程", "Plan与会员解锁"),
    ("健康体检流程", "未付费分支"),
    ("健康体检流程", "Chat创建与恢复"),
    ("健康体检流程", "诊断与Goal草稿"),
    ("创建Goals流程", "Chat对话采集"),
    ("创建Goals流程", "Goal卡片与Tracker"),
    ("创建Goals流程", "Goal弹窗与Plan"),
    ("创建Goals流程", "字段补全与激活"),
    ("创建Goals流程", "欢迎引导"),
    ("全局规则", "中断恢复与埋点"),
    ("全局规则", "体检完成门禁"),
]
MODULE_BRANCH_RANK = {path: i for i, path in enumerate(MODULE_BRANCH_ORDER)}

# phase → (一级模块, 二级模块)
PHASE_MODULE: dict[int, tuple[str, str]] = {
    1: ("前置准备", "用户登录"),
    2: ("前置准备", "输入昵称"),
    3: ("健康体检流程", "选择Goal方向"),
    4: ("健康体检流程", "问诊与连账户"),
    5: ("健康体检流程", "问诊与连账户"),
    6: ("健康体检流程", "体检报告"),
    7: ("健康体检流程", "Plan与会员解锁"),
    8: ("创建Goals流程", "Chat对话采集"),
    9: ("创建Goals流程", "Goal卡片与Tracker"),
    10: ("健康体检流程", "未付费分支"),
    11: ("全局规则", "中断恢复与埋点"),
    12: ("全局规则", "体检完成门禁"),
    **BACKEND_PHASE_MODULE,
}

MODULE_BY_REQ: dict[str, tuple[str, str]] = {
    **BACKEND_MODULE_BY_REQ,
    "OB28_V28_GS_POPUP": ("创建Goals流程", "Goal弹窗与Plan"),
    "MOD_OB28_GS_004": ("创建Goals流程", "Goal卡片与Tracker"),
    "OB28_V28_GATE_BEFORE": ("全局规则", "体检完成门禁"),
    "OB28_V28_GATE_AFTER": ("全局规则", "体检完成门禁"),
    "OB28_V28_GOAL_NOCredits": ("创建Goals流程", "Goal卡片与Tracker"),
    "OB28_V28_PLAN_MEMBER": ("健康体检流程", "Plan与会员解锁"),
    "OB28_V28_PLAN_TAB": ("健康体检流程", "Plan与会员解锁"),
}

FLOW_OVERVIEW = """## 完整用户流程

### 一、前置准备
用户登录 → 输入昵称

### 二、健康体检流程（所有用户必走）
选择 Goal 方向 → 完成健康体检（问诊采集基础信息 → 连接 Plaid / 上传截图或 PDF / Maybe later 等备选）→ 产出体检报告 → 产出 Plan（**完整 Plan 需会员解锁**）

> **门禁规则**：健康体检走完之前，用户**不可**切换 Tab、不可自由对话。走完后**未付费用户也可自由活动**（Chat 自由对话、其他 Tab 等）；**仅进入 Plan 页时校验会员**，非会员看到模糊/锁定态并引导解锁。

### 三、创建 Goals 流程（均在 Chat 对话中逐步完成）
会员解锁后进入 Chat → AI 采集设立 Goal 所需信息 → 对话完成展示 **Goal 卡片** → 确认 Goal（**不消耗 Credits**）→ 创建 **Tracker**（**消耗 Credits**）→ 点击 Goal 卡片弹出详情（**Goal + 具体 Plan**）

### 关键业务规则
| 事项 | 规则 |
|------|------|
| 健康体检 | 所有新用户必须先完成；完成前不可切 Tab / 不可自由对话 |
| 体检后（未付费） | 可自由活动（Chat 对话、Invest 等 Tab）；**仅 Plan 页校验会员** |
| Goal 创建 | 全程在 Chat 对话流中由 AI 引导，**不消耗 Credits** |
| Tracker 创建 | **消耗 Credits**（通常 3 至 5 个） |
| Plan 页面 | **进入时检查会员**；非会员见模糊/锁定内容并引导付费 |

> 未付费用户在付费页选择「稍后再说」时，走「健康体检流程 → 未付费分支」。

{backend_overview}
"""

# (phase, order_within_phase) — 对齐：登录 → 昵称 → Goal方向 → 健康体检 → 报告 → Plan解锁 → Chat设Goal → Goal卡片
REQ_PHASE: dict[str, tuple[int, int]] = {
    "MOD_OB28_F1_002": (1, 10),
    "MOD_OB28_F1_001": (1, 20),
    "MOD_OB28_F1_007": (1, 30),
    "MOD_OB28_F1_006": (1, 40),
    "MOD_OB28_F1_008": (1, 50),
    "MOD_OB28_F1_003": (2, 10),
    "MOD_OB28_F1_004": (2, 20),
    "MOD_OB28_F1_005": (2, 30),
    "MOD_OB28_FG_001": (2, 40),
    "MOD_OB28_F2_001": (3, 10),
    "MOD_OB28_F2_003": (3, 20),
    "MOD_OB28_F2_004": (3, 30),
    "MOD_OB28_FG_003": (3, 40),
    "MOD_OB28_FG_002": (3, 50),
    "MOD_OB28_F2_MAP": (3, 60),
    "OB28_F2_MAP_OTHERS": (3, 70),
    "OB28_US1_S1_1": (4, 5),
    "MOD_OB28_F3_UI_001": (4, 10),
    "MOD_OB28_F3_UI_002": (4, 20),
    "MOD_OB28_F3_UI_003": (4, 30),
    "MOD_OB28_F3_CORE_001": (4, 40),
    "MOD_OB28_F3_CORE_002": (4, 50),
    "MOD_OB28_F3_CASH3": (4, 60),
    "MOD_OB28_F3_CASH1": (4, 70),
    "MOD_OB28_F3_HOU1": (4, 80),
    "MOD_OB28_F3_INV1": (4, 90),
    "MOD_OB28_F3_TAX1": (4, 100),
    "MOD_OB28_F3_UI_004": (4, 110),
    "MOD_OB28_F3_UI_005": (4, 120),
    "MOD_OB28_F4_001": (4, 130),
    "MOD_OB28_F4_002": (4, 140),
    "MOD_OB28_F5_001": (5, 10),
    "MOD_OB28_F5_002": (5, 20),
    "MOD_OB28_F5_003": (5, 30),
    "MOD_OB28_F5_004": (5, 40),
    "MOD_OB28_F5_005": (5, 50),
    "MOD_OB28_F5_008": (5, 60),
    "MOD_OB28_F5_009": (5, 70),
    "MOD_OB28_F5_006": (5, 80),
    "MOD_OB28_F5_007": (5, 90),
    "MOD_OB28_F6_003": (5, 100),
    "MOD_OB28_F6_002": (5, 110),
    "MOD_OB28_F6_001": (5, 120),
    "MOD_OB28_F7_002": (5, 130),
    "MOD_OB28_F6_005": (5, 140),
    "MOD_OB28_F6_004": (5, 150),
    "MOD_OB28_F6_006": (5, 160),
    "MOD_OB28_F6_007": (5, 170),
    "OB28_US1_S1_5": (5, 180),
    "MOD_OB28_FG_004": (6, 10),
    "MOD_OB28_F7_001": (6, 20),
    "MOD_OB28_F7_004": (6, 30),
    "MOD_OB28_FG_005": (6, 40),
    "OB28_LK_004": (6, 50),
    "OB28_LK_005": (6, 60),
    "MOD_OB28_F7_003": (7, 10),
    "MOD_OB28_F8_001": (7, 20),
    "MOD_OB28_F8_002": (7, 30),
    "OB28_US2_PAYWALL_001": (7, 40),
    "MOD_OB28_FG_006": (7, 50),
    "MOD_OB28_DEV_001": (7, 60),
    "OB28_US2_S2_3": (7, 70),
    "MOD_OB28_F8_003": (7, 80),
    "OB28_V28_GS_SETUP": (7, 90),
    "MOD_OB28_F8_010": (7, 100),
    "OB28_V28_GS_CHAT": (8, 10),
    "MOD_OB28_GS_001": (8, 20),
    "OB28_V28_GS_CARD": (9, 10),
    "MOD_OB28_GS_004": (9, 15),
    "MOD_OB28_GS_002": (9, 20),
    "OB28_V28_GS_CREDITS": (9, 30),
    "OB28_V28_GS_POPUP": (9, 40),
    "MOD_OB28_GS_003": (9, 50),
    "MOD_OB28_FG_007": (9, 60),
    "MOD_OB28_F8_004": (10, 10),
    "MOD_OB28_F7_005": (10, 20),
    "MOD_OB28_F8_011": (10, 30),
    "OB28_US3_S3_1": (10, 40),
    "MOD_OB28_F8_005": (10, 50),
    "MOD_OB28_F1_009": (11, 10),
    "MOD_OB28_INT_001": (11, 20),
    "MOD_OB28_FUN_001": (11, 30),
    "OB28_V28_GATE_BEFORE": (12, 10),
    "OB28_V28_GATE_AFTER": (12, 20),
    "OB28_V28_GOAL_NOCredits": (9, 15),
    "OB28_V28_PLAN_MEMBER": (7, 5),
    "OB28_V28_PLAN_TAB": (7, 15),
    **BACKEND_REQ_PHASE,
}

EXTRA_CASES: list[dict] = [
    {
        "模块": ["Onboarding", "全局规则", "体检完成门禁"],
        "用例标题": "健康体检未完成前，不可切换其他 Tab 或自由对话",
        "优先级": "P0",
        "需求ID": "OB28_V28_GATE_BEFORE",
        "设计方法": ["ST"],
        "步骤": [
            {
                "操作": "1. 首次用户停留在健康体检流程中途（如问诊页或连账户页）",
                "预期": "1. 底部 Plan、Invest 等其他 Tab 不可进入，或点击后被拦截回当前引导",
            },
            {
                "操作": "2. 尝试发起与引导无关的自由对话",
                "预期": "2. 不可进入正常自由对话态，须先完成健康体检流程",
            },
        ],
        "标签": "APP",
        "备注": "产品规则：所有用户必须先走完健康体检流程",
    },
    {
        "模块": ["Onboarding", "全局规则", "体检完成门禁"],
        "用例标题": "健康体检完成后，未付费用户可在 Chat 自由对话并进入非 Plan 的 Tab",
        "优先级": "P0",
        "需求ID": "OB28_V28_GATE_AFTER",
        "设计方法": ["ST"],
        "步骤": [
            {
                "操作": "1. 未付费用户完成健康体检并产出体检报告（如选择「稍后再说」跳过付费）",
                "预期": "1. 系统标记健康体检流程已完成，用户进入可自由活动态",
            },
            {
                "操作": "2. 在 Chat 发起自由对话",
                "预期": "2. 可正常与 Ed 对话，不再强制停留在引导流程",
            },
            {
                "操作": "3. 点击底部非 Plan 的 Tab（如 Invest、Chat 等）",
                "预期": "3. 可正常进入，不因未付费被全局拦截",
            },
        ],
        "标签": "APP",
        "备注": "未付费但走完体检的用户可自由活动；Plan 页单独校验会员",
    },
    {
        "模块": ["Onboarding", "健康体检流程", "Plan与会员解锁"],
        "用例标题": "未付费用户进入 Plan 页时校验会员，非会员见模糊内容",
        "优先级": "P0",
        "需求ID": "OB28_V28_PLAN_TAB",
        "设计方法": ["ST"],
        "步骤": [
            {
                "操作": "1. 未付费且已完成健康体检的用户，点击底部 Plan Tab",
                "预期": "1. 系统校验会员身份，判定为非会员",
            },
            {
                "操作": "2. 查看 Plan 页内容",
                "预期": "2. 展示模糊或锁定态的 Plan / 体检报告，并提供「解锁」等引导付费入口",
            },
        ],
        "标签": "APP",
        "备注": "仅 Plan 页入口做会员校验；其他 Tab 不拦截",
    },
    {
        "模块": ["Onboarding", "健康体检流程", "Plan与会员解锁"],
        "用例标题": "会员用户进入 Plan 页可查看完整内容",
        "优先级": "P0",
        "需求ID": "OB28_V28_PLAN_MEMBER",
        "设计方法": ["ST"],
        "步骤": [
            {
                "操作": "1. 已完成健康体检且已付费解锁的会员用户，点击 Plan Tab",
                "预期": "1. 会员校验通过，进入 Plan 页",
            },
            {
                "操作": "2. 查看 Plan 页内容",
                "预期": "2. Plan 与体检报告完整内容可见，无模糊遮挡",
            },
        ],
        "标签": "APP",
    },
    {
        "模块": ["Onboarding", "健康体检流程", "Plan与会员解锁"],
        "用例标题": "付费成功后展示过渡页，点击开始制定计划进入聊天",
        "优先级": "P0",
        "需求ID": "OB28_V28_GS_SETUP",
        "设计方法": ["ST"],
        "步骤": [
            {
                "操作": "1. 在付费引导页完成试用或订阅支付",
                "预期": "1. 进入「You're all set」付费成功过渡页",
            },
            {
                "操作": "2. 点击「Setup plan」",
                "预期": "2. 进入聊天页，开始 Goal 设立对话流（不直接展示终态 Goal 卡片）",
            },
        ],
        "标签": "APP",
        "备注": "BDDv2 US2·S2.1 UI14；交棒 V2.7.1 Chat Goal Flow",
    },
    {
        "模块": ["Onboarding", "创建Goals流程", "Chat对话采集"],
        "用例标题": "Chat 对话中通过 ask_user_question 逐步采集 Goal 所需信息",
        "优先级": "P0",
        "需求ID": "OB28_V28_GS_CHAT",
        "设计方法": ["ST"],
        "步骤": [
            {
                "操作": "1. 进入 Onboarding Chat（onboarding_guide）",
                "预期": "1. Agent 通过 ask_user_question 下发选项卡片，Chat 挂起等待用户选择",
            },
            {
                "操作": "2. 逐轮作答投资意图、风险偏好及动态追问",
                "预期": "2. 每轮 tool_message 后 save_onboarding_progress；直至可进入持仓或诊断阶段",
            },
        ],
        "标签": "APP,API",
        "备注": "对齐 backend §⑤；与 OB28_BE_ASK_QUESTION 互补（产品+接口）",
    },
    {
        "模块": ["Onboarding", "创建Goals流程", "Goal卡片与Tracker"],
        "用例标题": "诊断阶段展示 Goal 草稿，字段齐备后展示 save_goal 确认卡片",
        "优先级": "P0",
        "需求ID": "OB28_V28_GS_CARD",
        "设计方法": ["ST"],
        "步骤": [
            {
                "操作": "1. Agent 下发 present_risk_and_goals",
                "预期": "1. 展示检测总结、风险项与 Goal 草稿（含 Tracker 标题预览，仅展示）",
            },
            {
                "操作": "2. 接受草稿并补全字段后，manage_goal(save) 触发 save_goal 卡片",
                "预期": "2. 展示 Goal Card V3：标题、目标摘要、核心指标与确认入口",
            },
        ],
        "标签": "APP",
        "备注": "§⑩ 草稿展示 + §⑬ save_goal 卡片；对齐 V2.7.1 Goal Card V3",
    },
    {
        "模块": ["Onboarding", "创建Goals流程", "Goal卡片与Tracker"],
        "用例标题": "确认 Goal 本身不消耗 Credits",
        "优先级": "P0",
        "需求ID": "OB28_V28_GOAL_NOCredits",
        "设计方法": ["ST"],
        "步骤": [
            {
                "操作": "1. 在 Chat 中完成 Goal 对话，展示 Goal 确认卡片",
                "预期": "1. 卡片展示 Goal 草案与「Sounds right」等确认入口",
            },
            {
                "操作": "2. 点击「Sounds right」确认 Goal，记录确认前 Credits 余额",
                "预期": "2. Goal 保存成功，Credits 余额**不变**",
            },
        ],
        "标签": "APP",
        "备注": "产品规则：创建 Goal 不扣 Credits；仅创建 Tracker 时扣减",
    },
    {
        "模块": ["Onboarding", "创建Goals流程", "Goal卡片与Tracker"],
        "用例标题": "创建跟踪项时消耗 Credits 并生成 3 至 5 项",
        "优先级": "P0",
        "需求ID": "OB28_V28_GS_CREDITS",
        "设计方法": ["ST"],
        "步骤": [
            {
                "操作": "1. Goal 确认成功后，系统开始创建 Tracker",
                "预期": "1. 按规则扣减 Credits（创建 Goal 本身不扣费）",
            },
            {
                "操作": "2. 观察 Tracker 创建结果",
                "预期": "2. 成功生成 3 至 5 个跟踪项，并展示 Tracker 列表",
            },
        ],
        "标签": "APP",
        "备注": "Credits 扣减规则继承 V2.7.1；细则见 Pricing PRD",
    },
    {
        "模块": ["Onboarding", "创建Goals流程", "Goal弹窗与Plan"],
        "用例标题": "点击 Goal 卡片弹出详情，展示 Goal 与具体 Plan",
        "优先级": "P0",
        "需求ID": "OB28_V28_GS_POPUP",
        "设计方法": ["ST"],
        "步骤": [
            {
                "操作": "1. Goal 确认完成后，在聊天页点击 Goal 卡片",
                "预期": "1. 弹出 Goal 详情弹窗（或进入 Goal 详情页）",
            },
            {
                "操作": "2. 查看弹窗内容",
                "预期": "2. 同时展示 Goal 摘要与对应的具体 Plan（行动项 / 跟踪说明）",
            },
        ],
        "标签": "APP",
        "备注": "弹窗内 Plan 为会员可见的完整方案；对齐 V2.7.1 Goal+Plan 呈现",
    },
]

# Hook 选择页：通用规则 vs 分场景映射
GOAL_DIR_GENERAL_REQS = frozenset(
    {
        "MOD_OB28_F2_001",
        "MOD_OB28_F2_003",
        "MOD_OB28_F2_004",
        "MOD_OB28_FG_003",
        "MOD_OB28_FG_002",
    }
)

GOAL_DIRECTION_SCENARIO_CASES: list[dict] = [
    {
        "用例标题": "选择 💰 The cash I've got sitting around 进入 Cash-3 问诊路径",
        "优先级": "P0",
        "需求ID": "MOD_OB28_F2_MAP",
        "设计方法": ["ST"],
        "步骤": [
            {
                "操作": "1. 在 Hook 选择页点击 💰 The cash I've got sitting around",
                "预期": "1. primary_hook=idle_cash，selected_checkup_item=Cash-3；约 1s 后进入 Cash-3 问诊",
            }
        ],
        "标签": "APP",
        "备注": "PRD 默认推荐 hook；Metric=idle_cash_deployed_pct",
    },
    {
        "用例标题": "其余四个 hook 选项各进入对应 checkup 问诊路径",
        "优先级": "P1",
        "需求ID": "OB28_F2_MAP_OTHERS",
        "设计方法": ["EP"],
        "步骤": [
            {
                "操作": "1. 在 Hook 选择页依次点击其余四个选项",
                "预期": (
                    "1. 🧾 Whether I'm overpaying on taxes → Tax-1；"
                    "📈 Whether one stock is running my future → Invest-1；"
                    "🏠 Whether I can actually buy a home → Housing-1；"
                    "🛡 If income stopped tomorrow, how long could I last → Cash-1；"
                    "各选项约 1s 后进入对应问诊"
                ),
            }
        ],
        "标签": "APP",
        "备注": "PRD 钩子→体检映射表；合并验证 tax_room / concentration / affordability / runway",
    },
]

TITLE_OVERRIDES: dict[str, str] = {
    "5.3至少1机构Synced时See my read可点击并进入流程七": "至少一家机构同步成功后，可点击查看体检报告",
    "Cash-3 闲钱偷懒钩子路径按序完成3题问诊并进入流程四": "选择 The cash I've got sitting around 后，按顺序完成全部问诊并进入体检准备页",
    "Connect with Plaid经弹窗Continue启动SDK授权成功后进5.3已连接页": "通过 Plaid 弹窗完成授权后，进入账户同步页",
    "Plaid完整数据handoff字段齐全供Plan F5渲染对应小体检": "连接账户后，报告页能正确展示所选体检项内容",
    "Plaid引导页展示3个信任点icon加粗标题与描述行": "Plaid 引导页展示三项安全说明（图标、标题与描述）",
    "Plan F5未付费态全模糊Unlock to see点击进入流程八Paywall": "体检报告产出后 Plan 需会员解锁，未付费时模糊展示并引导付费",
    "S1.1 问诊为必答流程，不展示 Skip 入口": "问诊须逐题作答，不展示跳过入口",
    "Welcome过渡屏1.5秒后自动fade进入流程二且无CTA": "欢迎过渡页约 1.5 秒后自动进入 Goal 方向选择，无需手动点击",
    "上传PDF方式Analyze成功后进入流程七L2lite路径": "上传 PDF 账单分析成功后，进入基础版体检报告",
    "历史用户is_first_session为false时跳过整套Onboarding直达Chat": "已有 Goal 或 onboarding 已完成时，跳过 Onboarding 进入主页",
    "流程二展示5个财务钩子且默认高亮推荐Cash钩子": "Hook 选择页展示 5 个选项，默认高亮 The cash I've got sitting around",
    "流程四展示Ed头像呼吸动画与I'm ready主CTA": "体检准备页展示 Ed 头像动画与「I'm ready」主按钮",
    "点I'm ready进入流程五Plaid引导": "点击「I'm ready」后进入连接账户引导页",
    "输入名字并Continue后写入display_name并进入Welcome过渡屏": "输入称呼并确认后，进入欢迎过渡页",
    "首次会话Auth成功后进入输入名字屏而非直接进入钩子选择": "首次登录成功后，先进入输入昵称页面",
    "上传降级路径handoff为L2lite且文案软化": "走上传备选路径时，生成基础版报告且结论表述更保守",
    "Goal确认OK后生成3至5个Tracker": "Goal 确认后创建 Tracker 时生成 3 至 5 个跟踪项",
    "Paywall展示Ed Complete套餐299年付与1.99七天Trial主CTA": "付费引导页展示 Complete 套餐与 7 天试用入口",
    "付费成功后按体检项映射进入Goal确认卡片流程": "会员解锁后，按体检结果在 Chat 中启动 Goal 设立流程",
    "Maybe later确认后进入Chat未付费落地页含Diagnosis artifact卡": "选择「稍后再说」后，进入未付费聊天页并展示体检报告卡片",
    "Trial支付成功webhook确认后进入Goal设立流程而非直接Chat": "试用支付成功后先进入过渡页，再进入 Chat 设立 Goal（不直接终态聊天）",
    "Onboarding中途退出后下次冷启动从Nice to meet you重新开始并保留first_name": "引导中途退出后，再次打开从输入名字页重新开始，但保留已填称呼",
    "5.3全部机构未同步时主CTA灰态不可点": "账户均未同步完成时，「查看报告」按钮置灰不可点",
    "60秒未全部同步时主CTA文案变为Continue with what's ready": "等待 60 秒仍有账户未同步时，主按钮文案改为「先用已就绪的数据继续」",
    "Cash-1 失业撑多久钩子路径按序完成4题问诊并进入流程四": "选择 If income stopped tomorrow, how long could I last 后，完成全部问诊并进入体检准备页",
    "Core池已有cash_balance时Housing问诊跳过该题仅问未答字段": "此前已答过的通用题，在买房问诊中不再重复出现",
    "Housing-1 能不能买得起钩子路径按序完成6题问诊并进入流程四": "选择 Whether I can actually buy a home 后，完成全部问诊并进入体检准备页",
    "Invest-1 持仓集中度钩子路径按序完成5题问诊并进入流程四": "选择 Whether one stock is running my future 后，完成全部问诊并进入体检准备页",
    "Just tell me方式为Coming soon灰态不可点": "上传页的「直接告诉我」方式为即将上线状态，不可点击",
    "OAuth成功仍进入1.2让用户确认称呼而非直接使用系统名": "第三方登录成功后，仍需用户确认称呼，不自动跳过",
    "Paywall 倒计时仅视觉装饰，归零不影响 trial offer": "付费页倒计时仅为视觉展示，归零后试用入口仍可点击",
    "Plaid同步慢30至60秒时展示预览链接可携L2lite先跳Plan F5": "账户同步较慢时，可先预览基础版报告",
    "Snap a photo方式可拍照上传并Analyze": "支持拍照或选图上传账单并分析",
    "Tax-1 免税空间钩子路径按序完成7题问诊并进入流程四": "选择 Whether I'm overpaying on taxes 后，完成全部问诊并进入体检准备页",
    "US3 不再展示 Ed 跟进气泡与 Invest/Brief 文本链路": "未付费聊天页不展示 Invest、Brief 等跳转链接",
    "W1 未闭合前 Paywall Hero 不渲染 total_value 子句": "【待产品确认】付费页主文案暂不展示年度节省金额子句",
    "W2 未闭合前报告总结论按 Plan 口径执行并标 BLOCKED": "【待产品确认】引导报告与 Plan 报告结论口径需保持一致",
    "Welcome二屏出现Click to continue并手动进入问答引导文案": "欢迎页第二屏需手动点击继续，再进入问诊引导",
    "iOS显示Apple登录Android不显示Apple登录入口": "iOS 展示 Apple 登录，Android 不展示",
    "iOS流程八走StoreKit Android走Google Billing": "iOS 走 App Store 支付，Android 走 Google 支付，界面一致",
    "偏好题单选chip点选后0.3s自动下一题无需Continue": "偏好类单选题点选后约 0.3 秒自动进入下一题",
    "偏好题多选需选1项以上后点Continue才进入下一题": "多选题须至少选一项并点击继续，才进入下一题",
    "名字输入为空时Continue按钮保持禁用灰色": "未输入名字时，「继续」按钮保持灰色不可点",
    "支付页Figma稿展示Free Trial for 7 Days与Trial Offer Ends In计时器": "付费页展示 7 天试用说明与试用截止倒计时",
    "数据题金额输入需点Continue后Ed承接气泡再出下一题": "金额类题目须点击继续后，Ed 才给出承接语并进入下一题",
    "流程二无自由输入入口且钩子必选5选1": "Hook 选择页无自由输入，须五选一",
    "用户在Plan F5点关闭进入未付费Chat并保留Diagnosis卡入口": "在报告页点关闭后，回到未付费聊天页，仍可打开体检卡片",
    "计划预览页展示Here's the plan I'd start with与What we'll do/What I'll watch for you": "计划预览页展示初步方案标题与行动说明",
    "选定钩子后不可中途返回修改钩子选项": "选定 hook 进入问诊后，不可返回修改",
    "钩子页展示5个英文选项文案与PRD钩子一一对应": "Hook 选择页 5 个选项英文文案与 PRD 一致",
    "问答入口页显示双层问题引导含Pick all that fit or type your own": "问诊入口展示双层引导文案（含多选或自行输入提示）",
    "问诊答案写入survey_answers且Core字段同步入Core池": "问诊作答会保存记录，通用题答案可在后续体检中复用",
    "首份报告卡开场文案为体检报告版本而非旧goal版本": "聊天页首份报告卡片使用体检报告话术，而非旧版 Goal 话术",
    "5.1底部降级小字链接跳转流程六上传页": "Plaid 引导页底部小字链接可跳转上传账单页",
    "Email格式错误时显示Please enter a valid email红字": "邮箱格式错误时，输入框下方显示红色提示",
    "Plaid慢降级时Plan F5顶部展示同步中状态条且数据回来后自动升级": "先预览报告时顶部显示同步中，数据就绪后自动升级为完整版",
    "S1.5 上传识别失败仅展示 inline 错误并支持不限次重试": "账单识别失败时，页面内提示错误，可不限次数重试",
    "S2.3 支付失败只 toast 提示并支持不限次重试": "支付失败仅弹出轻提示，可不限次数重试，无联系客服兜底",
    "Goal设立完成标记onboarding完成且二次冷启动不再强制走流程": "完成 Goal 设立后标记引导已完成，再次打开不再强制走流程",
    "Goal设立不太对时可按V2.7.1回退重问": "Goal 卡片行内输入自定义反馈后重新生成 Goal",
    "Goal卡片行内输入自定义反馈后重新生成Goal": "Goal 卡片行内输入自定义反馈后重新生成 Goal",
    "Paywall Hero句动态展示finding数与total_value": "付费页主文案根据发现项数量与预估价值动态展示",
    "未付费用户直接点Plan tab进入Plan F5模糊版并可Unlock回Paywall": "未付费用户点 Plan Tab 时校验会员，进入模糊版并可引导回付费页",
    "付费失败时Chat展示No worries开场且诊断卡仍可点回Paywall循环": "支付失败后回到聊天页，Ed 安抚开场，仍可通过报告卡片回到付费页",
    "Onboarding进行中杀进程后已采字段保留": "引导过程中强退应用，已采集信息应保留",
    "完整主路径漏斗事件可按序触发": "完整主路径各关键节点埋点可按序观测",
    "5.3点Add more可再次触发Plaid SDK叠加连接": "账户同步页可继续添加更多机构账户",
    "不支持格式时toast提示仅支持PDF或截图": "上传不支持格式时，提示仅支持 PDF 或截图",
    "加载页展示五段进度文案含Connected to Schwab与Drafting your guardrail plan": "报告生成加载页按顺序展示五段进度文案",
    "单文件超过10MB时toast提示文件过大": "上传文件超过 10MB 时，提示文件过大",
    "抽取全部confidence低于0.7时Hero显示Working with约30%且finding加est角标": "识别置信度较低时，报告主文案标注为估算，发现项带估算标记",
    "LLM承接超时2秒时展示fallback且不阻塞下一题": "Ed 承接语生成超时时，展示兜底文案且不阻塞下一题",
    "LLM承接违规时降级为fallback文案": "Ed 承接语含违规内容时，降级为安全兜底文案",
    "OCR整页失败时提示换文件且允许重传": "图片无法识别时提示更换文件，允许重新上传",
    "Plaid SDK启动超过10秒toast提示并可跳转上传降级": "Plaid 启动超 10 秒时提示失败，可改走上传备选路径",
    "Maybe later confirm sheet点No则留在Paywall": "点「稍后再说」后在确认弹窗选「否」，仍留在付费引导页",
}


def module_branch_key(case: dict) -> tuple[str, ...]:
    return tuple((case.get("模块") or [])[1:])


def sort_key(case: dict) -> tuple:
    req = case.get("需求ID", "")
    _, order = REQ_PHASE.get(req, (99, 999))
    branch = module_branch_key(case)
    return (
        MODULE_BRANCH_RANK.get(branch, 999),
        PRIORITY_ORDER.get(case.get("优先级", "P3"), 9),
        order,
        case.get("用例标题", ""),
    )


def humanize_text(text: str) -> str:
    if not text:
        return text
    t = text.strip()
    t = re.sub(r"^(\d+)\.\s*", r"\1. ", t)
    replacements = [
        (r"流程一[～~]八", "整套引导流程"),
        (r"流程一", "登录页"),
        (r"流程二", "Goal 方向选择页"),
        (r"钩子选择页", "Goal 方向选择页"),
        (r"财务钩子", "Goal 方向"),
        (r"在钩子", "在 Goal 方向"),
        (r"选定钩子", "选定 Goal 方向"),
        (r"改选钩子", "改选 Goal 方向"),
        (r"钩子选择页", "Goal 方向选择页"),
        (r"在Goal", "在 Goal"),
        (r"流程三", "问诊页"),
        (r"流程四", "体检准备页"),
        (r"流程五", "连接账户引导"),
        (r"流程六", "上传账单页"),
        (r"流程七", "首份体检报告页"),
        (r"流程八", "付费引导页"),
        (r"\b5\.1\b", "Plaid 引导页"),
        (r"\b5\.2\b", "Plaid 授权弹窗"),
        (r"\b5\.3\b", "账户同步页"),
        (r"\b1\.1\b", "登录页"),
        (r"\b1\.2\b", "输入名字页"),
        (r"\b1\.3\b", "欢迎过渡页"),
        (r"Plan F5", "Plan 页体检报告"),
        (r"\bhandoff\b", "传递给报告页的数据"),
        (r"L2\s*lite", "基础版报告"),
        (r"\bL3\b", "完整版报告"),
        (r"Synced ✓", "已同步"),
        (r"Syncing ⏳", "同步中"),
        (r"Failed ✗", "同步失败"),
        (r"See my read →", "「查看我的解读」"),
        (r"See my read", "「查看我的解读」"),
        (r"→", "，"),
        (r"disabled", "置灰不可点"),
        (r"autofocus", "自动聚焦"),
        (r"is_first_session=true", "首次会话"),
        (r"is_first_session=false", "非首次会话"),
        (r"is_first_session 仍为 true", "仍为首次会话"),
        (r"user\.is_first_session=true", "为首次使用"),
        (r"user\.首次会话", "为首次使用"),
        (r"display_name", "用户称呼"),
        (r"first_name", "已填称呼"),
        (r"Continue 按钮为 置灰不可点 灰色不可点击", "「继续」按钮为灰色，不可点击"),
        (r"Continue 按钮保持 置灰不可点", "「继续」按钮保持灰色，不可点击"),
        (r"Continue 按钮为 置灰不可点", "「继续」按钮为灰色，不可点击"),
        (r"点击 Continue", "点击「继续」"),
        (r"点 Continue", "点「继续」"),
        (r"进入问诊采集/[^；;]+", "进入对应问诊流程"),
        (r"1s 后进入对应问诊流程", "约 1 秒后进入对应问诊流程"),
        (r"OAuth", "第三方账号"),
        (r"given_name", "系统昵称"),
        (r"loading dots", "加载动画"),
        (r"fade out", "淡出"),
        (r"无手动 CTA", "无需用户手动点击"),
        (r"Hook-Selection", "Goal 方向选择页"),
        (r"Plan 页体检报告", "体检报告页"),
        (r"Chat 主界面", "聊天主界面"),
        (r"onboarding", "引导流程"),
        (r"Onboarding/", "（设计稿："),
        (r"进入钩子选择页 钩子选择页", "进入钩子选择页"),
        (r"整套 引导流程 重走", "整套引导流程后重走"),
        (r"后端 后端确认支付成功", "后端确认支付成功"),
        (r"按 Engine §3\+§7\.2 映射 Goal", "按规则生成对应的 Goal 确认内容"),
        (r"Sounds right / OK", "「Sounds right」或「OK」"),
        (r"\bTracker\b", "跟踪项"),
        (r"无 Skip 按钮", "无「跳过」按钮"),
        (r"顶部 chip 倒计时 Offer ends in", "顶部展示试用截止倒计时"),
        (r"不直接落 Chat 首份报告", "不直接回到聊天页的首份报告"),
        (r"Unlock", "「解锁」"),
        (r"skip confirm sheet", "跳过确认弹窗"),
        (r"artifact 卡", "体检报告卡片"),
        (r"toast", "轻提示"),
        (r"inline", "页面内"),
        (r"webhook success", "后端确认支付成功"),
        (r"StoreKit/Billing", "应用商店支付"),
        (r"Demo mode", "未付费演示模式"),
    ]
    for pat, rep in replacements:
        t = re.sub(pat, rep, t, flags=re.IGNORECASE)
    t = re.sub(r"hook_id=\w+[，,]?\s*", "", t)
    t = re.sub(r"primary_hook=\w+[，,]?\s*", "", t)
    t = re.sub(r"selected_checkup_item=[^；;]+[；;]?\s*", "", t)
    t = re.sub(r"checkup_item=[^；;]+[；;]?\s*", "", t)
    t = re.sub(r"写入 survey_answers[^；;]*", "记录作答结果", t)
    t = re.sub(r"survey_answers[^；;]*", "问诊作答记录", t)
    t = re.sub(r"【Core】", "（通用题）", t)
    t = re.sub(r"（采集目的：[^）]+）", "", t)
    t = re.sub(r"展示 PRD 题干；提交方式符合[^；;]+；", "正确展示题干与作答方式；", t)
    t = re.sub(r"；Ed 承接气泡含答案关键词；记录作答结果", "；Ed 根据答案给出承接语并记录", t)
    t = re.sub(r"置灰不可点\s*灰色不可点击", "灰色，不可点击", t)
    t = re.sub(r"\s{2,}", " ", t)
    t = re.sub(r"[；;]\s*[；;]+", "；", t)
    return t.strip(" ；,")


STEP_OVERRIDES: dict[str, list[dict]] = {
    "MOD_OB28_F1_001": [
        {
            "操作": "1. 使用 Apple、Google、X 或邮箱任一方式完成登录（首次使用账号）",
            "预期": "1. 进入输入名字页，标题为 Nice to meet you，副标题询问希望如何称呼，输入框自动聚焦",
        }
    ],
    "MOD_OB28_F1_002": [
        {
            "操作": "1. 登录后存在 ACTIVE 或 COMPLETED 的 Goal，或 onboarding-status=completed",
            "预期": "1. 不进入 Onboarding Chat 流程",
        },
        {
            "操作": "2. 冷启动应用",
            "预期": "2. 直接进入主页 / 聊天主界面",
        },
    ],
    "MOD_OB28_F1_004": [
        {
            "操作": "1. 在输入名字页输入称呼（如 Alex Ch），点击「继续」",
            "预期": "1. 短暂显示保存中后，进入欢迎过渡页",
        },
        {
            "操作": "2. 观察欢迎页文案",
            "预期": "2. 大标题显示 Welcome, Alex Ch.，副标题包含 Ed 的自我介绍",
        },
    ],
    "MOD_OB28_F1_005": [
        {
            "操作": "1. 进入欢迎过渡页",
            "预期": "1. 展示加载动画（三个圆点）",
        },
        {
            "操作": "2. 等待约 1.5 秒",
            "预期": "2. 页面自动淡出并进入 Goal 方向选择页，全程无需用户点击",
        },
    ],
    "MOD_OB28_GS_001": [
        {
            "操作": "1. 完成会员解锁并点击「Setup plan」进入聊天页",
            "预期": "1. 按所选体检项启动 Chat 中的 Goal 设立对话流",
        }
    ],
    "MOD_OB28_GS_002": [
        {
            "操作": "1. Goal 确认成功后，查看 Tracker 创建结果",
            "预期": "1. 生成 3 至 5 个跟踪项，并可在卡片或列表中查看",
        }
    ],
    "MOD_OB28_GS_004": [
        {
            "操作": "1. Chat 展示 Goal 确认卡片，查看 How does this sit with you? 区域",
            "预期": "1. 展示 Sounds right 选项与行内输入框（Or tell me in your words...）",
        },
        {
            "操作": "2. 在行内输入框填写自定义调整内容（如目标方向或参数不对）并点 Send",
            "预期": "2. AI 基于反馈重新生成 Goal 卡片（onboarding-重新生成目标 态），目标描述与上一版有更新",
        },
    ],
    "MOD_OB28_F8_001": [
        {
            "操作": "1. 从报告页点击「解锁」进入付费引导页",
            "预期": "1. 展示 Complete 年付套餐、7 天试用价格与顶部试用截止倒计时",
        }
    ],
    "MOD_OB28_F2_001": [
        {
            "操作": "1. 进入 Hook 选择页",
            "预期": (
                "1. Ed 开场询问 what should we look at first；"
                "页面展示 5 个 hook 选项，默认高亮 💰 The cash I've got sitting around"
            ),
        }
    ],
    "MOD_OB28_FG_003": [
        {
            "操作": "1. 进入 Hook 选择页",
            "预期": (
                "1. 5 个选项英文文案可见："
                "The cash I've got sitting around / "
                "Whether I'm overpaying on taxes / "
                "Whether one stock is running my future / "
                "Whether I can actually buy a home / "
                "If income stopped tomorrow, how long could I last"
            ),
        }
    ],
    "MOD_OB28_F2_MAP": [
        {
            "操作": "1. 在 Hook 选择页点击 💰 The cash I've got sitting around",
            "预期": "1. primary_hook=idle_cash，selected_checkup_item=Cash-3；约 1s 后进入 Cash-3 问诊",
        }
    ],
    "OB28_F2_MAP_OTHERS": [
        {
            "操作": "1. 在 Hook 选择页依次点击其余四个选项",
            "预期": (
                "1. 🧾 Whether I'm overpaying on taxes → Tax-1；"
                "📈 Whether one stock is running my future → Invest-1；"
                "🏠 Whether I can actually buy a home → Housing-1；"
                "🛡 If income stopped tomorrow, how long could I last → Cash-1；"
                "各选项约 1s 后进入对应问诊"
            ),
        }
    ],
    "MOD_OB28_F8_003": [
        {
            "操作": "1. 在付费引导页点击试用或订阅主按钮发起支付",
            "预期": "1. 拉起应用商店支付，完成前不直接进入 Chat 终态",
        },
        {
            "操作": "2. 在应用商店完成支付授权，且后端确认成功",
            "预期": "2. 进入付费成功过渡页（见「Setup plan」用例）",
        }
    ],
    "MOD_OB28_F7_003": [
        {
            "操作": "1. 完成健康体检并进入体检报告页",
            "预期": "1. 展示免费诊断结论与发现项，关键数字等内容模糊处理",
        },
        {
            "操作": "2. 点击「Unlock to see」或等价解锁入口",
            "预期": "2. 进入付费引导页，提示需会员解锁完整 Plan",
        },
    ],
    "MOD_OB28_F8_011": [
        {
            "操作": "1. 未付费且已完成健康体检的用户，从 Chat 点击 Plan Tab",
            "预期": "1. 触发会员校验，进入 Plan 页模糊版（非会员不可看完整 Plan）",
        },
        {
            "操作": "2. 点击「解锁」或等价入口",
            "预期": "2. 跳转付费引导页，可完成会员解锁",
        },
    ],
}


def simplify_survey_steps(case: dict) -> list[dict]:
    """将逐题技术描述简化为业务步骤。"""
    req = case.get("需求ID", "")
    if not req.startswith("MOD_OB28_F3_") or req in {
        "MOD_OB28_F3_UI_001",
        "MOD_OB28_F3_UI_002",
        "MOD_OB28_F3_UI_003",
        "MOD_OB28_F3_UI_004",
        "MOD_OB28_F3_UI_005",
        "MOD_OB28_F3_CORE_001",
        "MOD_OB28_F3_CORE_002",
    }:
        return case.get("步骤", [])

    hook_labels = {
        "MOD_OB28_F3_CASH3": "💰 The cash I've got sitting around",
        "MOD_OB28_F3_CASH1": "🛡 If income stopped tomorrow, how long could I last",
        "MOD_OB28_F3_HOU1": "🏠 Whether I can actually buy a home",
        "MOD_OB28_F3_INV1": "📈 Whether one stock is running my future",
        "MOD_OB28_F3_TAX1": "🧾 Whether I'm overpaying on taxes",
    }
    hook = hook_labels.get(req, "所选 hook")
    steps = case.get("步骤", [])
    if not steps:
        return steps

    new_steps = [
        {
            "操作": f"1. 在 Hook 选择页选择 {hook}",
            "预期": "1. 进入对应问诊流程",
        }
    ]
    q_idx = 2
    for step in steps[1:-1]:
        op = step.get("操作", "")
        m = re.search(r"第(\d+)题", op)
        if not m:
            continue
        qn = m.group(1)
        topic = re.sub(r"第\d+题\s*\w+[^：]*：", "", op)
        topic = re.sub(r"作答.*", "", topic).strip("「」 ")
        if len(topic) > 40:
            topic = topic[:40] + "…"
        new_steps.append(
            {
                "操作": f"{q_idx}. 回答第 {qn} 题并按要求提交",
                "预期": f"{q_idx}. 展示正确题干与作答方式；Ed 给出承接语并记录答案",
            }
        )
        q_idx += 1
    new_steps.append(
        {
            "操作": f"{q_idx}. 完成最后一题，等待结束",
            "预期": f"{q_idx}. Ed 给出总结语，约 1.5 秒后进入体检准备页",
        }
    )
    return new_steps


def resolve_module(req: str, phase: int) -> list[str]:
    if req in MODULE_BY_REQ:
        section, subsection = MODULE_BY_REQ[req]
    else:
        section, subsection = PHASE_MODULE.get(phase, ("全局规则", "其他"))
    if subsection == "选择Goal方向":
        if req in GOAL_DIR_GENERAL_REQS:
            return ["Onboarding", section, "选择Goal方向", "通用"]
        if req in {"MOD_OB28_F2_MAP", "OB28_F2_MAP_OTHERS"}:
            return ["Onboarding", section, "选择Goal方向", "场景"]
    return ["Onboarding", section, subsection]


def transform_case(case: dict) -> dict:
    out = copy.deepcopy(case)
    req = out.get("需求ID", "")
    old_title = out.get("用例标题", "")
    if old_title in TITLE_OVERRIDES:
        out["用例标题"] = TITLE_OVERRIDES[old_title]
    elif req.startswith("OB28_V28_") or req.startswith("OB28_BE_"):
        out["用例标题"] = old_title  # 新增用例标题已为业务可读文案
    else:
        out["用例标题"] = humanize_text(old_title)
    phase, _ = REQ_PHASE.get(req, (11, 999))
    out["模块"] = resolve_module(req, phase)

    if out.get("前置条件"):
        out["前置条件"] = humanize_text(out["前置条件"])

    if req in STEP_OVERRIDES:
        out["步骤"] = STEP_OVERRIDES[req]
    elif req.startswith("MOD_OB28_F3_") and req not in {
        "MOD_OB28_F3_UI_001",
        "MOD_OB28_F3_UI_002",
        "MOD_OB28_F3_UI_003",
        "MOD_OB28_F3_UI_004",
        "MOD_OB28_F3_UI_005",
        "MOD_OB28_F3_CORE_001",
        "MOD_OB28_F3_CORE_002",
    }:
        out["步骤"] = simplify_survey_steps(out)
    else:
        out["步骤"] = [
            {"操作": humanize_text(s.get("操作", "")), "预期": humanize_text(s.get("预期", ""))}
            for s in out.get("步骤", [])
        ]

    # 技术字段保留在备注，步骤中已剥离
    return out


def refine_cases(cases: list[dict]) -> list[dict]:
    # 源 JSON 含 5 条 F2_MAP 逐 hook 用例；业务流版合并为 1 详细 + 1 EP
    filtered = [c for c in cases if c.get("需求ID") != "MOD_OB28_F2_MAP"]
    transformed = [transform_case(c) for c in filtered]
    transformed.extend(transform_case(c) for c in GOAL_DIRECTION_SCENARIO_CASES)
    transformed.extend(transform_case(c) for c in EXTRA_CASES)
    transformed.extend(transform_case(c) for c in BACKEND_CASES)
    return apply_onboarding_priority(sorted(transformed, key=sort_key))


def write_markdown_with_overview(cases: list[dict], md_path: Path, title: str) -> None:
    generate_markdown(cases, str(md_path), title=title)
    content = md_path.read_text(encoding="utf-8")
    marker = "## 概览"
    overview = FLOW_OVERVIEW.format(backend_overview=BACKEND_FLOW_OVERVIEW)
    if marker in content:
        content = content.replace(marker, overview + "\n" + marker, 1)
    md_path.write_text(content, encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser(description="重排并润色 Onboarding 用例为业务流可读版")
    parser.add_argument(
        "--input",
        default=str(
            ROOT
            / "test-docs/v2.8.0/goal-driven-onboarding/v2.8.0-Onboarding增加理财相关-测试用例-US骨架细节版.json"
        ),
    )
    parser.add_argument(
        "--output-dir",
        default=str(ROOT / "test-docs/v2.8.0/goal-driven-onboarding"),
    )
    parser.add_argument(
        "--basename",
        default="v2.8.0-Onboarding增加理财相关-测试用例-业务流可读版",
    )
    args = parser.parse_args()

    src = Path(args.input)
    out_dir = Path(args.output_dir)
    cases = json.loads(src.read_text(encoding="utf-8"))
    refined = refine_cases(cases)

    json_path = out_dir / f"{args.basename}.json"
    md_path = out_dir / f"{args.basename}.md"
    xmind_path = out_dir / f"{args.basename}.xmind"

    json_path.write_text(json.dumps(refined, ensure_ascii=False, indent=2), encoding="utf-8")
    write_markdown_with_overview(
        refined, md_path, title="v2.8.0 Onboarding增加理财相关 测试用例（业务流可读版）"
    )
    generate_xmind(refined, str(xmind_path), root_title="Onboarding业务流")

    print(f"已生成 {len(refined)} 条用例")
    print(f"  JSON:  {json_path}")
    print(f"  MD:    {md_path}")
    print(f"  XMind: {xmind_path}")


if __name__ == "__main__":
    main()
