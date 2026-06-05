#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
记忆管理器 - 管理 .memory 文件夹

P0 集成：
- record_from_publish：由 publish_test_artifacts 在发布后自动调用
- load-context：Phase 2 前加载可读的上下文摘要
"""

from __future__ import annotations

import argparse
import json
import sys
from collections import Counter
from datetime import datetime
from pathlib import Path

MEMORY_DIR = ".memory"
FILES = {
    "project_context": "project-context.json",
    "terminology": "terminology.json",
    "generation_history": "generation-history.json",
    "user_preferences": "user-preferences.json",
    "ambiguity_decisions": "ambiguity-decisions.json"
}


def init_memory(project_path: str, template_dir: str = "templates",
                requirements_dir: str = "requirements"):
    """初始化 .memory 文件夹"""
    memory_path = Path(project_path) / MEMORY_DIR
    memory_path.mkdir(exist_ok=True)

    # 初始化 project-context.json
    context = {
        "project_name": Path(project_path).name,
        "initialized_at": datetime.now().isoformat(),
        "template_dir": template_dir,
        "requirements_dir": requirements_dir,
        "output_dir": "./test-docs"
    }

    with open(memory_path / FILES["project_context"], 'w', encoding='utf-8') as f:
        json.dump(context, f, ensure_ascii=False, indent=2)

    # 初始化其他文件
    defaults = {
        "terminology": {"domain_terms": {}, "module_abbreviations": {}},
        "generation_history": {"generations": []},
        "user_preferences": {
            "last_output_formats": ["excel", "traceability"],
            "default_output_dir": "./test-docs",
            "show_samples_in_preview": True,
            "show_applied_rules_in_preview": True,
            "auto_confirm_parsing": False,
            "ambiguity_handling": "ask",
            "default_output_mode": "business_review",
            "preferred_domain_rules": [],
            "priority_distribution": {
                "p0_min": 10,
                "p0_max": 15,
                "warn_on_imbalance": True
            },
            "updated_at": None
        },
        "ambiguity_decisions": {"decisions": []}
    }

    for key, default_value in defaults.items():
        file_path = memory_path / FILES[key]
        if not file_path.exists():
            with open(file_path, 'w', encoding='utf-8') as f:
                json.dump(default_value, f, ensure_ascii=False, indent=2)

    print(f"已初始化记忆: {memory_path}")
    return str(memory_path)


def read_memory(project_path: str, memory_type: str) -> dict:
    """读取记忆文件"""
    file_path = Path(project_path) / MEMORY_DIR / FILES.get(memory_type, "")
    if not file_path.exists():
        return {}
    with open(file_path, 'r', encoding='utf-8') as f:
        return json.load(f)


def update_memory(project_path: str, memory_type: str, data: dict, merge: bool = True):
    """更新记忆文件"""
    file_path = Path(project_path) / MEMORY_DIR / FILES.get(memory_type, "")

    if merge and file_path.exists():
        with open(file_path, 'r', encoding='utf-8') as f:
            existing = json.load(f)

        # 深度合并
        def deep_merge(base, updates):
            for key, value in updates.items():
                if key in base and isinstance(base[key], dict) and isinstance(value, dict):
                    deep_merge(base[key], value)
                else:
                    base[key] = value
            return base
        data = deep_merge(existing, data)

    with open(file_path, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)

    print(f"已更新: {file_path}")


def add_generation_record(project_path: str, record: dict):
    """添加生成记录"""
    history = read_memory(project_path, "generation_history")
    if "generations" not in history:
        history["generations"] = []

    record["date"] = datetime.now().isoformat()
    history["generations"].append(record)

    update_memory(project_path, "generation_history", history, merge=False)


def clear_memory(project_path: str):
    """清除所有记忆"""
    import shutil
    memory_path = Path(project_path) / MEMORY_DIR
    if memory_path.exists():
        shutil.rmtree(memory_path)
        print(f"已清除记忆: {memory_path}")
    else:
        print("记忆不存在")


def get_preferences(project_path: str) -> dict:
    """获取用户偏好设置"""
    return read_memory(project_path, "user_preferences")


def set_preference(project_path: str, key: str, value):
    """设置单个偏好项"""
    prefs = get_preferences(project_path)
    prefs[key] = value
    prefs["updated_at"] = datetime.now().isoformat()
    update_memory(project_path, "user_preferences", prefs, merge=False)


def save_output_formats(project_path: str, formats: list):
    """保存上次使用的输出格式"""
    set_preference(project_path, "last_output_formats", formats)


def add_ambiguity_decision(project_path: str, decision: dict):
    """添加歧义处理决策记录"""
    data = read_memory(project_path, "ambiguity_decisions")
    if "decisions" not in data:
        data["decisions"] = []

    decision["date"] = datetime.now().isoformat()
    data["decisions"].append(decision)

    update_memory(project_path, "ambiguity_decisions", data, merge=False)
    print(f"已记录歧义决策: {decision.get('context', 'unknown')}")


def ensure_memory(project_path: str) -> Path:
    """若 .memory 不存在则初始化。"""
    memory_path = Path(project_path).resolve() / MEMORY_DIR
    if not memory_path.exists():
        init_memory(project_path)
    return memory_path


def _rel_path(project_path: Path, absolute: str | Path) -> str:
    try:
        return str(Path(absolute).resolve().relative_to(project_path.resolve()))
    except ValueError:
        return str(absolute)


def analyze_cases(cases: list) -> dict:
    """从用例 JSON 数组提取统计信息。"""
    pri = Counter()
    methods = Counter()
    tags = Counter()
    modules: set[str] = set()

    for case in cases:
        if not isinstance(case, dict):
            continue
        pri[case.get("优先级", "P2")] += 1
        for m in case.get("设计方法") or []:
            methods[m] += 1
        tag = case.get("标签")
        if tag:
            tags[str(tag).strip()] += 1
        mod = case.get("模块")
        if isinstance(mod, list) and mod:
            modules.add("/".join(mod[:2]))

    total = len(cases) or 1
    priority_percent = {
        k: round(100 * pri.get(k, 0) / total, 1) for k in ("P0", "P1", "P2", "P3")
    }
    dominant_tag = tags.most_common(1)[0][0] if tags else None

    return {
        "case_count": len(cases),
        "priority_distribution": dict(pri),
        "priority_percent": priority_percent,
        "design_methods": dict(methods),
        "dominant_tag": dominant_tag,
        "modules_sample": sorted(modules)[:12],
    }


def _mark_superseded(history: dict, requirement_id: str) -> None:
    for gen in history.get("generations", []):
        if gen.get("requirement_id") == requirement_id and gen.get("active", True):
            gen["active"] = False
            gen["superseded"] = True


def record_from_publish(
    project_path: str,
    cases: list,
    version: str,
    requirement_id: str,
    requirement_name: str,
    outputs: dict,
    *,
    source_dir: str | None = None,
    coverage_rate: str | None = None,
    output_mode: str | None = None,
    applied_function_rules: list | None = None,
    applied_domain_rules: list | None = None,
) -> dict:
    """
    发布成功后写入 generation-history（同 requirement_id 旧记录标记 superseded）。
    返回写入的记录 dict。
    """
    project = Path(project_path).resolve()
    ensure_memory(str(project))

    stats = analyze_cases(cases)
    source_dir = source_dir or f"requirements/{version}/{requirement_id}"
    output_dir = f"test-docs/{version}/{requirement_id}"

    json_path = outputs.get("json", "")
    record = {
        "type": "test_case",
        "status": "published",
        "active": True,
        "superseded": False,
        "source_dir": source_dir,
        "requirement_version": version,
        "requirement_id": requirement_id,
        "requirement_name": requirement_name,
        "output_dir": output_dir,
        "output": _rel_path(project, json_path) if json_path else None,
        "json_snapshot": _rel_path(project, json_path) if json_path else None,
        "markdown_output": _rel_path(project, outputs["markdown"]) if outputs.get("markdown") else None,
        "xmind_output": _rel_path(project, outputs["xmind"]) if outputs.get("xmind") else None,
        "case_count": stats["case_count"],
        "priority_distribution": stats["priority_distribution"],
        "priority_percent": stats["priority_percent"],
        "design_methods": stats["design_methods"],
        "tag": stats["dominant_tag"],
        "modules_sample": stats["modules_sample"],
        "coverage_rate": coverage_rate,
        "output_mode": output_mode,
        "applied_function_rules": applied_function_rules or [],
        "applied_domain_rules": applied_domain_rules or [],
        "common_gaps": [],
    }

    history = read_memory(str(project), "generation_history")
    if "generations" not in history:
        history["generations"] = []
    _mark_superseded(history, requirement_id)
    record["date"] = datetime.now().isoformat()
    history["generations"].append(record)
    update_memory(str(project), "generation_history", history, merge=False)

    prefs = get_preferences(str(project))
    if stats["dominant_tag"] and not prefs.get("default_tag"):
        set_preference(str(project), "default_tag", stats["dominant_tag"])
    set_preference(str(project), "last_publish_at", record["date"])
    set_preference(
        str(project),
        "last_active_requirement",
        {"version": version, "requirement_id": requirement_id},
    )

    print(f"已记录发布记忆: {requirement_id} ({stats['case_count']} 条用例)")
    return record


def _find_active_generation(history: dict, requirement_id: str) -> dict | None:
    generations = history.get("generations", [])
    matched = [g for g in generations if g.get("requirement_id") == requirement_id]
    if not matched:
        return None
    active = [g for g in matched if g.get("active") and not g.get("superseded")]
    pool = active if active else matched
    return max(pool, key=lambda g: g.get("date", ""))


def _collect_common_gaps(history: dict, requirement_id: str, limit: int = 8) -> list[str]:
    gaps: list[str] = []
    seen: set[str] = set()
    for gen in reversed(history.get("generations", [])):
        if gen.get("requirement_id") != requirement_id:
            continue
        for gap in gen.get("common_gaps") or []:
            if gap and gap not in seen:
                seen.add(gap)
                gaps.append(gap)
            if len(gaps) >= limit:
                return gaps
    return gaps


def load_context(project_path: str, version: str, requirement_id: str) -> str:
    """生成 Phase 2 用的 Markdown 上下文摘要。"""
    project = Path(project_path).resolve()
    memory_exists = (project / MEMORY_DIR).exists()
    if not memory_exists:
        return (
            "## 记忆上下文\n\n"
            "`.memory/` 尚未初始化。请先执行：\n"
            f"`python3 scripts/memory_manager.py --action init --project {project}`\n"
        )

    prefs = get_preferences(str(project))
    history = read_memory(str(project), "generation_history")
    terminology = read_memory(str(project), "terminology")
    ambiguity = read_memory(str(project), "ambiguity_decisions")

    last = _find_active_generation(history, requirement_id)
    gaps = _collect_common_gaps(history, requirement_id)
    term_count = len(terminology.get("domain_terms") or {})
    recent_decisions = (ambiguity.get("decisions") or [])[-3:]

    lines = [
        "## 记忆上下文（load-context）",
        "",
        f"- **版本 / 需求包**：`{version}` / `{requirement_id}`",
        "",
        "### 用户偏好",
        f"- 默认输出模式：`{prefs.get('default_output_mode', 'business_review')}`",
        f"- 默认标签：`{prefs.get('default_tag', '（未设置）')}`",
        f"- 步骤粒度：`{prefs.get('step_granularity', 'normal')}`",
        f"- P0 占比警告：`{prefs.get('priority_distribution', {}).get('warn_on_imbalance', True)}`",
        "",
    ]

    if last:
        pp = last.get("priority_percent") or {}
        lines.extend([
            "### 本需求包上次发布",
            f"- 时间：`{last.get('date', '未知')}`",
            f"- 用例数：**{last.get('case_count', '?')}**",
            f"- 优先级占比：P0 {pp.get('P0', '?')}% · P1 {pp.get('P1', '?')}% · "
            f"P2 {pp.get('P2', '?')}% · P3 {pp.get('P3', '?')}%",
            f"- 主标签：`{last.get('tag', '未知')}`",
            f"- JSON：`{last.get('json_snapshot', last.get('output', '未知'))}`",
        ])
        if last.get("checker_verdict"):
            lines.append(
                f"- 上次质检：`{last.get('checker_verdict')}` "
                f"（{last.get('checker_score', '?')} 分）"
            )
        lines.append("")
    else:
        lines.extend([
            "### 本需求包上次发布",
            "- 无历史记录（首次生成或尚未 publish 记账）",
            "",
        ])

    if gaps:
        lines.append("### 历史常见遗漏（须主动补场景）")
        for g in gaps:
            lines.append(f"- {g}")
        lines.append("")

    if term_count:
        lines.append(f"### 术语库：已收录 **{term_count}** 条（见 terminology.json）")
        lines.append("")

    if recent_decisions:
        lines.append("### 近期歧义决策（可复用）")
        for d in recent_decisions:
            lines.append(
                f"- [{d.get('type', '?')}] {d.get('context', '')} → {d.get('user_decision', '')}"
            )
        lines.append("")

    lines.append(
        "> Phase 2 须结合以上偏好与缺口；发布后会自动 `record_from_publish`，无需手写 add-record。"
    )
    return "\n".join(lines)


def find_similar_ambiguity(project_path: str, ambiguity_type: str, context: str) -> dict:
    """查找类似的历史歧义决策"""
    data = read_memory(project_path, "ambiguity_decisions")
    decisions = data.get("decisions", [])

    for decision in reversed(decisions):  # 从最新的开始查找
        if decision.get("type") == ambiguity_type:
            # 简单的上下文匹配（可以优化为更智能的匹配）
            if context.lower() in decision.get("context", "").lower():
                return decision
    return None


def main():
    parser = argparse.ArgumentParser(description='管理 .memory 记忆文件夹')
    parser.add_argument('--action', required=True,
                       choices=['init', 'read', 'update', 'clear', 'add-record',
                                'get-prefs', 'set-pref',
                                'add-ambiguity', 'find-ambiguity',
                                'load-context', 'record-from-publish'],
                       help='操作类型')
    parser.add_argument('--project', default='.', help='项目路径')
    parser.add_argument('--version', help='版本号，如 v2.7.0（load-context / record-from-publish）')
    parser.add_argument('--requirement-id', help='需求包 ID')
    parser.add_argument('--requirement-name', help='需求名称（record-from-publish）')
    parser.add_argument('--cases-json', help='用例 JSON 路径（record-from-publish）')
    parser.add_argument('--outputs-json', help='publish 返回的 outputs JSON 字符串或文件路径')
    parser.add_argument('--type', help='记忆类型')
    parser.add_argument('--data', help='JSON 格式数据')
    parser.add_argument('--key', help='偏好设置键名')
    parser.add_argument('--value', help='偏好设置值')
    parser.add_argument('--context', help='歧义上下文')
    parser.add_argument('--template-dir', default='templates', help='模板目录')
    parser.add_argument('--requirements-dir', default='requirements', help='需求目录')
    args = parser.parse_args()

    try:
        if args.action == 'init':
            init_memory(args.project, args.template_dir, args.requirements_dir)

        elif args.action == 'read':
            if not args.type:
                print("错误：需要指定 --type", file=sys.stderr)
                sys.exit(1)
            data = read_memory(args.project, args.type)
            print(json.dumps(data, ensure_ascii=False, indent=2))

        elif args.action == 'update':
            if not args.type or not args.data:
                print("错误：需要指定 --type 和 --data", file=sys.stderr)
                sys.exit(1)
            update_memory(args.project, args.type, json.loads(args.data))

        elif args.action == 'clear':
            clear_memory(args.project)

        elif args.action == 'add-record':
            if not args.data:
                print("错误：需要指定 --data", file=sys.stderr)
                sys.exit(1)
            add_generation_record(args.project, json.loads(args.data))

        elif args.action == 'get-prefs':
            prefs = get_preferences(args.project)
            print(json.dumps(prefs, ensure_ascii=False, indent=2))

        elif args.action == 'set-pref':
            if not args.key or not args.value:
                print("错误：需要指定 --key 和 --value", file=sys.stderr)
                sys.exit(1)
            # 尝试解析 JSON，否则作为字符串
            try:
                value = json.loads(args.value)
            except json.JSONDecodeError:
                value = args.value
            set_preference(args.project, args.key, value)
            print(f"已设置 {args.key} = {value}")

        elif args.action == 'add-ambiguity':
            if not args.data:
                print("错误：需要指定 --data", file=sys.stderr)
                sys.exit(1)
            add_ambiguity_decision(args.project, json.loads(args.data))

        elif args.action == 'find-ambiguity':
            if not args.type or not args.context:
                print("错误：需要指定 --type 和 --context", file=sys.stderr)
                sys.exit(1)
            result = find_similar_ambiguity(args.project, args.type, args.context)
            if result:
                print(json.dumps(result, ensure_ascii=False, indent=2))
            else:
                print("未找到类似决策")

        elif args.action == 'load-context':
            if not args.version or not args.requirement_id:
                print("错误：load-context 需要 --version 与 --requirement-id", file=sys.stderr)
                sys.exit(1)
            print(load_context(args.project, args.version, args.requirement_id))

        elif args.action == 'record-from-publish':
            if not all([args.version, args.requirement_id, args.requirement_name, args.cases_json]):
                print(
                    "错误：record-from-publish 需要 --version --requirement-id "
                    "--requirement-name --cases-json",
                    file=sys.stderr,
                )
                sys.exit(1)
            cases_path = Path(args.cases_json)
            cases = json.loads(cases_path.read_text(encoding="utf-8"))
            if args.outputs_json:
                raw = args.outputs_json
                if Path(raw).exists():
                    outputs = json.loads(Path(raw).read_text(encoding="utf-8"))
                else:
                    outputs = json.loads(raw)
            else:
                outputs = {}
            record_from_publish(
                args.project,
                cases,
                args.version,
                args.requirement_id,
                args.requirement_name,
                outputs,
            )

    except Exception as e:
        print(f"操作失败: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
