#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Generate V2.8 Onboarding BDDv2 test cases JSON."""

import json
from datetime import datetime
from pathlib import Path

TAG = "APP"


def step(ops, exps):
    return [{"操作": f"{i + 1}. {o}", "预期": f"{i + 1}. {e}"} for i, (o, e) in enumerate(zip(ops, exps))]


def case(module, title, priority, req_id, methods, steps, pre=None, note=None):
    item = {
        "模块": module,
        "用例标题": title,
        "优先级": priority,
        "需求ID": req_id,
        "设计方法": methods if isinstance(methods, list) else [methods],
        "步骤": steps,
        "标签": TAG,
    }
    if pre:
        item["前置条件"] = pre
    if note:
        item["备注"] = note
    return item


def m(*parts):
    return ["Onboarding", *parts]


HOOKS = [
    ("Cash-3闲钱偷懒", "The cash I've got sitting around", "OB28_US1_HOOK_CASH3"),
    ("Tax-1免税空间", "Whether I'm overpaying on taxes", "OB28_US1_HOOK_TAX1"),
    ("Invest-1持仓集中度", "Whether one stock is running my future", "OB28_US1_HOOK_INV1"),
    ("Housing-1买房可负担", "Whether I can actually buy a home", "OB28_US1_HOOK_HOU1"),
    ("Cash-1失业撑多久", "If income stopped tomorrow, how long could I last", "OB28_US1_HOOK_CASH1"),
]


def build_cases():
    cases = []

    # -- 进入分流 --
    cases.append(case(
        m("进入分流"), "新注册用户进入 onboarding 落到 US1 首屏 Sign in", "P0", "OB28_ROUTE_001", "ST",
        step(["以首次会话用户启动 App（is_first_session=true）"],
             ["进入 Onboarding Sign in 首屏而非 Chat"]),
        note="BDDv2 §4 引言分流表",
    ))
    cases.append(case(
        m("进入分流"), "非首次用户不再进入 onboarding 直接落 Chat 稳态", "P0", "OB28_ROUTE_002", "ST",
        step(["以非首次用户启动 App（is_first_session=false）"],
             ["直接进入 Chat，不触发 onboarding 流程"]),
        note="BDDv2 §4 引言分流表",
    ))

    # -- US1: 注册到首份报告 --
    cases.append(case(
        m("US1-注册到报告"), "S1.1 主路径可在 5 分钟内完成并进入 L3 报告", "P0", "OB28_US1_S1_1", "ST",
        step(["完成 Auth 成功并输入名字", "完成钩子选择与问诊全答", "Plaid 一次授权成功并至少 1 个机构 Synced", "点击 See my read 进入加载页并完成 4 步进度"],
             ["写入 display_name 与 selected_checkup_item", "问诊答案写入 survey_answers", "进入 L3 verified 报告入口（交棒 Plan F5）", "报告出口进入 US2 付费决策"]),
        note="Figma：Sign in 90772:39587；名字 90772:39472；过渡 90772:39485；Paywall section 91735:122996",
    ))
    cases.append(case(
        m("US1-注册到报告"), "S1.1 问诊为必答流程，不展示 Skip 入口", "P0", "OB28_US1_S1_1", "EG",
        step(["进入问诊步骤并逐题观察底部操作区"],
             ["无 Skip 按钮与 skip confirm sheet", "用户需作答后才能进入下一题"]),
        note="BDDv2 2026-06-09 更新：问诊不允许跳过",
    ))
    cases.append(case(
        m("US1-注册到报告"), "S1.1 返回键规则：问诊中返回需二次确认，加载页返回不响应", "P1", "OB28_US1_S1_1", "EG",
        step(["在问诊中触发系统返回", "在加载页触发系统返回"],
             ["弹出 Leave? Your answers won't be saved. 的确认框", "加载页不响应返回，避免链路中断"]),
    ))
    cases.append(case(
        m("US1-注册到报告"), "S1.2 拒绝 Plaid 后改走上传并进入 L2 lite 报告", "P0", "OB28_US1_S1_2", "ST",
        step(["在 Plaid 引导页进入 Or other ways", "选择 Upload a statement 或 Snap a photo 并 Analyze 成功"],
             ["生成上传识别字段并进入 L2 lite 报告", "finding 文案使用软化口吻"]),
    ))
    cases.append(case(
        m("US1-注册到报告"), "S1.3 Plaid 同步超过 30 秒可慢降级进入 L2 并后台自动升级 L3", "P1", "OB28_US1_S1_3", "ST",
        step(["Plaid 授权后单机构同步 >30 秒", "点击 Still syncing 慢降级入口"],
             ["先进入 L2 lite 报告", "后台数据回来后同步状态条触发自动升级 L3（由 Plan 接管）"]),
    ))
    cases.append(case(
        m("US1-注册到报告"), "S1.4 拒绝所有数据连接后进入 L1 No-data Demo 报告", "P0", "OB28_US1_S1_4", "ST",
        step(["拒绝 Plaid 后进入 Or other ways", "选择 Maybe later 不上传任何数据"],
             ["进入 L1 No-data Demo 报告", "不展示 dollar impact 数字，避免无数据误导"]),
    ))
    cases.append(case(
        m("US1-注册到报告"), "S1.5 上传识别失败仅展示 inline 错误并支持不限次重试", "P1", "OB28_US1_S1_5", "EG",
        step(["在上传路径模拟 OCR/抽取失败"],
             ["展示 Hmm, I couldn't read that clearly... inline 错误卡", "可换文件继续 Analyze 或返回 Plaid；不出现 contact support 兜底"]),
        note="BDDv2 已删除 contact support 兜底",
    ))
    cases.append(case(
        m("US1-注册到报告"), "S1.6 中断恢复保留已落定字段并从最近未完成 UI 续进", "P1", "OB28_US1_S1_6", "ST",
        step(["在名字/钩子/问诊/Plaid 任一步骤杀进程", "重新打开 App"],
             ["display_name、primary_hook、已答问诊、已连机构保留", "从最近未完成页面续进", "问诊临时未提交输入不恢复"]),
    ))
    cases.append(case(
        m("US1-注册到报告"), "Sign in 页面 Email 格式非法时阻断继续并提示错误", "P1", "OB28_US1_SIGNIN_001", "BVA",
        step(["输入非法邮箱如 abc@", "点击 Continue with Email"],
             ["显示 Please enter a valid email 红字", "不进入下一步"]),
        note="Figma 90772:39587",
    ))
    cases.append(case(
        m("US1-注册到报告"), "iOS 展示 Apple 登录，Android 不展示 Apple 登录按钮", "P1", "OB28_US1_SIGNIN_002", "EP",
        step(["分别在 iOS 和 Android 打开 Sign in"],
             ["iOS 显示 Apple 登录", "Android 不显示 Apple 登录入口"]),
    ))
    cases.append(case(
        m("US1-注册到报告"), "OAuth 成功后仍需用户确认称呼，不直接跳过名字页", "P1", "OB28_US1_SIGNIN_003", "ST",
        step(["通过 Apple/Google/X 登录成功"],
             ["进入名字输入页", "需点 Continue 后才进入过渡页"]),
    ))

    # 5 hooks
    for hook_name, hook_label, req_id in HOOKS:
        cases.append(case(
            m("US1-问诊路径", hook_name),
            f"{hook_name} 路径按题序完成问诊并进入体检准备页",
            "P0" if "Cash-3" in hook_name else "P1",
            req_id,
            "ST",
            step([f"在钩子页选择 {hook_label}", "按当前钩子题序完成作答直到末题"],
                 ["写入 selected_checkup_item 与 primary_hook", "每题提交后出现 Ed 承接气泡，末题后进入体检准备页"]),
            note="问诊必答；Core 题在跨钩子复用时可按已答跳过",
        ))

    # -- US2: 付费决策 --
    cases.append(case(
        m("US2-付费决策"), "S2.1 报告点 Unlock to see 进入 Paywall 并可成功订阅", "P0", "OB28_US2_S2_1", "ST",
        step(["从报告页点击 Unlock to see", "完成 StoreKit/Billing 支付授权与 webhook 确认"],
             ["进入 Paywall 并显示 trial 权益", "进入付费成功过渡页", "点击 Setup plan 交棒 Goal 设立流程"]),
        note="Figma：Paywall 90772:39406 / 91729:121384",
    ))
    cases.append(case(
        m("US2-付费决策"), "S2.1 付费后立即刷新会员态并恢复正确用户意图", "P0", "OB28_US2_S2_1", "ST",
        step(["在任一入口完成付费（首次报告或 US3 回流）"],
             ["会员态即时刷新", "页面恢复到 Setup plan 引导而非留在未付费壳"]),
    ))
    cases.append(case(
        m("US2-付费决策"), "S2.2 点 Maybe later 后进入未付费 Chat 循环态", "P0", "OB28_US2_S2_2", "ST",
        step(["在 Paywall 点击 Maybe later", "在确认弹窗选择 Keep it"],
             ["进入 Chat 未付费稳态", "展示 Diagnosis artifact 回流入口（交棒 US3）"]),
    ))
    cases.append(case(
        m("US2-付费决策"), "S2.3 支付失败只 toast 提示并支持不限次重试", "P1", "OB28_US2_S2_3", "EG",
        step(["在支付过程中模拟失败", "重复点击主 CTA 重试 3 次以上"],
             ["每次失败仅 toast 提示", "用户停留 Paywall 可继续重试，不出现 contact support 兜底"]),
        note="BDDv2 已删除 3 次失败兜底与联系支持",
    ))
    cases.append(case(
        m("US2-付费决策"), "Paywall 倒计时仅视觉装饰，归零不影响 trial offer", "P1", "OB28_US2_PAYWALL_001", "EG",
        step(["观察倒计时显示并等待归零场景"],
             ["主 CTA 始终可点击", "trial offer 不因倒计时归零失效"]),
        note="BDDv2 已删除倒计时归零场景 S2.4",
    ))
    cases.append(case(
        m("US2-付费决策"), "支付流程中断恢复：已确认订阅进成功页，未确认回 Paywall", "P1", "OB28_US2_RECOVERY_001", "ST",
        step(["在系统支付弹窗阶段杀进程", "重启 App"],
             ["若 webhook 已确认则进入付费成功过渡页", "若未确认则回到 Paywall"]),
    ))

    # -- US3: 未付费循环 --
    cases.append(case(
        m("US3-未付费循环"), "S3.1 Chat 展示 artifact 卡，点击后可回报告模糊版", "P0", "OB28_US3_S3_1", "ST",
        step(["通过 Maybe later 或支付失败进入 Chat", "点击 Diagnosis artifact 卡"],
             ["进入报告模糊版（数字模糊、finding 标题可见）", "展示 Unlock to see 入口"]),
    ))
    cases.append(case(
        m("US3-未付费循环"), "S3.1 从模糊报告点 Unlock to see 回到 US2 Paywall", "P0", "OB28_US3_S3_1", "ST",
        step(["在模糊报告页点击 Unlock to see"],
             ["返回 Paywall 决策页", "不需要重走 onboarding"]),
    ))
    cases.append(case(
        m("US3-未付费循环"), "US3 不再展示 Ed 跟进气泡与 Invest/Brief 文本链路", "P1", "OB28_US3_S3_1", "EG",
        step(["进入 US3 Chat 稳态并检查首屏内容"],
             ["仅保留 artifact 卡 + 输入框", "不出现 While you're here / Invest / Brief 跟进文案"]),
        note="BDDv2 已删除 S3.2",
    ))
    cases.append(case(
        m("US3-未付费循环"), "US3 中断后回稳态：artifact 入口仍可用", "P1", "OB28_US3_RECOVERY_001", "ST",
        step(["在 US3 中杀进程后重启 App"],
             ["返回 Chat 稳态", "artifact 卡入口仍可点击并回 Paywall"]),
    ))

    # -- 跨 US 一致性与交棒 --
    cases.append(case(
        m("链路一致性"), "display_name 在 Plan 报告与 Goal 流程中的称呼一致", "P0", "OB28_LK_001", "ST",
        step(["US1 输入名字后走到报告再到 Setup plan"],
             ["Plan 报告与 Goal 设立流程称呼一致使用 display_name"]),
    ))
    cases.append(case(
        m("链路一致性"), "primary_hook 与 selected_checkup_item 贯通到报告主题", "P0", "OB28_LK_002", "ST",
        step(["在 US1 选择任一钩子并完成流程至报告"],
             ["报告主题与已选钩子一致", "不出现跨钩子串数据"]),
    ))
    cases.append(case(
        m("链路一致性"), "L1/L2/L3 路径口吻分层正确且不越级", "P1", "OB28_LK_003", "EP",
        step(["分别执行 L1 No-data、L2 lite、L3 verified 三条路径"],
             ["L1 不展示硬数字", "L2 使用软化口吻", "L3 展示完整强口吻内容"]),
    ))
    cases.append(case(
        m("链路一致性"), "W1 未闭合前 Paywall Hero 不渲染 total_value 子句", "P1", "OB28_LK_004", "EG",
        step(["在当前环境打开 Paywall Hero 文案"],
             ["显示 Ed found {N} things worth doing.", "不拼接 ${total_value} 子句"]),
        note="[BLOCKED: W1] 裁定前临时方案",
    ))
    cases.append(case(
        m("链路一致性"), "W2 未闭合前报告总结论按 Plan 口径执行并标 BLOCKED", "P1", "OB28_LK_005", "EG",
        step(["对比 onboarding 出口报告标题与 Plan 报告标题口径"],
             ["两处保持同一口径", "冲突字段标记 BLOCKED，不做错误判定"]),
        note="[BLOCKED: W2] 跨文档口径冲突",
    ))

    # -- 可观测性 --
    cases.append(case(
        m("可观测性"), "US1→US2→US3 主漏斗关键事件按序采集", "P1", "OB28_EVT_001", "ST",
        step(["执行主路径与降级路径各一轮"],
             ["ob_signin_success、ob_hook_selected、ob_plaid_connected、ob_paywall_view、ob_paywall_maybe_later、ob_artifact_unlock_tap 等关键事件可追踪"]),
    ))

    return cases


def main():
    cases = build_cases()
    out = Path(__file__).resolve().parent.parent / "tmp" / f"cases_onboarding_{datetime.now().strftime('%Y%m%d%H%M%S')}.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(cases, ensure_ascii=False, indent=2), encoding="utf-8")
    print(out)
    print(f"count={len(cases)}")


if __name__ == "__main__":
    main()
