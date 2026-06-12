# -*- coding: utf-8 -*-
"""V2.8 Onboarding / Plan 用例优先级校准。

原则：
- **P0**：核心主路径 + 已确认的严重体验（如付费后会员态刷新）
- **P1**：必测回归面（备选路径、严重体验、联调抽测）
- **P2**：可接受异常、非严重体验、埋点、发版后补测

逐条覆盖见 `PRIORITY_OVERRIDES`（2026-06-11 确认稿）。
"""

from __future__ import annotations

# ── Onboarding P0 基线（主路径产品步骤）──
ONBOARDING_P0_REQ_IDS = frozenset(
    {
        "OB28_BE_GATE_INACTIVE",
        "MOD_OB28_F1_001",
        "MOD_OB28_F1_004",
        "MOD_OB28_F1_005",
        "MOD_OB28_F2_001",
        "MOD_OB28_F2_MAP",
        "MOD_OB28_F3_CASH3",
        "OB28_US1_S1_1",
        "MOD_OB28_F4_002",
        "MOD_OB28_F5_002",
        "MOD_OB28_F5_003",
        "MOD_OB28_F7_001",
        "MOD_OB28_F7_003",
        "MOD_OB28_F8_001",
        "MOD_OB28_F8_003",
        "OB28_V28_GS_SETUP",
        "OB28_BE_CHAT_NEW",
        "MOD_OB28_GS_001",
        "OB28_BE_ACCEPT_DRAFT",
        "OB28_V28_GS_CARD",
        "OB28_BE_CONFIRM_SAVE",
        "MOD_OB28_GS_002",
        "OB28_V28_GOAL_NOCredits",
        "OB28_V28_GATE_BEFORE",
        "OB28_V28_GATE_AFTER",
    }
)

# 骨架源文件中原为 P2、且未在确认稿中升级的条目
ONBOARDING_LEGACY_P2_REQ_IDS = frozenset(
    {
        "MOD_OB28_F5_009",
        "MOD_OB28_F3_UI_004",
        "MOD_OB28_F3_UI_005",
        "MOD_OB28_F6_005",
        "MOD_OB28_F6_004",
        "MOD_OB28_F6_006",
        "MOD_OB28_F6_007",
        "MOD_OB28_F8_010",
        "MOD_OB28_FG_004",
    }
)

# 需求 ID → 强制优先级（覆盖基线）
ONBOARDING_PRIORITY_OVERRIDES: dict[str, str] = {
    # A 埋点
    "MOD_OB28_FUN_001": "P2",
    # B 可接受异常
    "OB28_US1_S1_5": "P2",
    "MOD_OB28_F5_005": "P2",
    "MOD_OB28_F5_008": "P2",
    "OB28_BE_UPLOAD_PDF_LIMIT": "P2",
    "OB28_BE_CONFIRM_ERROR": "P2",
    "MOD_OB28_F1_006": "P2",
    # C1 非严重体验 P1→P2
    "MOD_OB28_F1_007": "P2",
    "MOD_OB28_FG_003": "P2",
    "MOD_OB28_FG_002": "P2",
    "MOD_OB28_F3_UI_001": "P2",
    "MOD_OB28_F3_UI_002": "P2",
    "MOD_OB28_F3_UI_003": "P2",
    "MOD_OB28_F8_002": "P2",
    "OB28_US2_PAYWALL_001": "P2",
    "MOD_OB28_DEV_001": "P2",
    "MOD_OB28_FG_005": "P2",
    "MOD_OB28_FG_007": "P2",
    "OB28_LK_004": "P2",
    "OB28_LK_005": "P2",
    "OB28_BE_PORTFOLIO_MSG": "P2",
    "OB28_BE_GOALID_CHAIN": "P2",
    "OB28_BE_NO_DIAGNOSE_API": "P2",
    "MOD_OB28_F6_003": "P2",
    "MOD_OB28_F1_003": "P2",
    # C2 非严重体验 P0→P2
    "MOD_OB28_F4_001": "P2",
    "MOD_OB28_F5_001": "P2",
    "MOD_OB28_FG_006": "P2",
    # D 后端原子 P0→P1（自 P0 集移除，显式标 P1）
    "OB28_BE_NICK_GET": "P1",
    "OB28_BE_ASK_QUESTION": "P1",
    "OB28_V28_GS_CHAT": "P1",
    "OB28_BE_PRESENT_RISK": "P1",
    "OB28_BE_INACTIVE_DRAFT": "P1",
    "OB28_BE_MANAGE_SAVE": "P1",
    "OB28_BE_ONBOARDING_AFTER": "P1",
    # E 严重体验 P2→P1
    "MOD_OB28_F5_007": "P1",
}

# ── Plan P0 规则（含 F-3：PLAN_LK_005 升 P0）──
PLAN_P0_RULES: list[tuple[str, str | None]] = [
    ("PLAN_ROUTE_001", None),
    ("PLAN_ROUTE_002", None),
    ("PLAN_ROUTE_003", None),
    ("PLAN_ROUTE_004", None),
    ("US1_S1_1", None),
    ("US1_S1_3", "已体检拦截遮罩"),
    ("US1_S1_3", "拦截弹窗无关闭"),
    ("US1_S1_3", "Unlock full plan"),
    ("US3_S3_1", "默认进入 Next step"),
    ("US3_S3_1", "待激活目标卡展示"),
    ("US3_S3_1", "点击 Set this goal"),
    ("US3_S3_2", None),
    ("US4_S4_1", "Diagnosis 页展示"),
    ("US4_S4_1", "check-ups 列表"),
    ("US4_S4_2", None),
    ("US4_S4_3", None),
    ("US5_S5_1", None),
    ("US5_S5_2", "完整路径为四页"),
    ("US5_S5_2", "付费成功后进入 Set goal"),
    ("US5_S5_2", "报告页 4 点击 Set this goal"),
    ("US5_S5_3", "已付费报告仅两页"),
    ("PLAN_BE_001", None),
    ("PLAN_BE_002", None),
    ("PLAN_LK_005", None),
]

# Plan：(需求ID, 标题子串|None) → 强制优先级
PLAN_PRIORITY_OVERRIDES: list[tuple[str, str | None, str]] = [
    # A 埋点
    ("PLAN_EVT_001", None, "P2"),
    # B 可接受异常
    ("US1_S1_5", None, "P2"),
    ("US3_S3_4", "加载失败", "P2"),
    ("US3_S3_4", "骨架卡", "P2"),
    ("US4_S4_5", None, "P2"),
    ("US5_S5_4", None, "P2"),
    ("US1_RESUME", None, "P2"),
    ("US3_RESUME", None, "P2"),
    ("US5_RESUME", None, "P2"),
    # C3 非严重体验
    ("US4_S4_1", "领域环本期不可点击", "P2"),
    ("US2_S2_3", None, "P2"),
    ("US2_S2_1", "toast", "P2"),
    ("PLAN_LK_004", None, "P2"),
    ("PLAN_LK_006", None, "P2"),
    ("PLAN_LK_007", None, "P2"),
    ("PLAN_LK_008", None, "P2"),
    # F-1/F-2 保持 P1（LK_001 不在 P0 规则中即为 P1）
]


def _match_plan_override(req: str, title: str) -> str | None:
    for rule_req, title_substr, pri in PLAN_PRIORITY_OVERRIDES:
        if req != rule_req:
            continue
        if title_substr is None or title_substr in title:
            return pri
    return None


def _match_plan_p0(req: str, title: str) -> bool:
    for rule_req, title_substr in PLAN_P0_RULES:
        if req != rule_req:
            continue
        if title_substr is None or title_substr in title:
            return True
    return False


def onboarding_priority(case: dict) -> str:
    req = case.get("需求ID", "")
    if req in ONBOARDING_PRIORITY_OVERRIDES:
        return ONBOARDING_PRIORITY_OVERRIDES[req]
    if req in ONBOARDING_P0_REQ_IDS:
        return "P0"
    if req in ONBOARDING_LEGACY_P2_REQ_IDS:
        return "P2"
    return "P1"


def plan_priority(case: dict) -> str:
    req = case.get("需求ID", "")
    title = case.get("用例标题", "")
    override = _match_plan_override(req, title)
    if override:
        return override
    if _match_plan_p0(req, title):
        return "P0"
    return "P1"


def apply_onboarding_priority(cases: list[dict]) -> list[dict]:
    for case in cases:
        case["优先级"] = onboarding_priority(case)
    return cases


def apply_plan_priority(cases: list[dict]) -> list[dict]:
    for case in cases:
        case["优先级"] = plan_priority(case)
    return cases
