#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Markdown 测试用例生成器
根据 JSON 数据生成适合直接在代码仓库中阅读的 .md 文件。
"""

import argparse
import json
import sys
from collections import OrderedDict
from pathlib import Path


def build_case_tree(cases: list) -> OrderedDict:
    """按 模块 -> 维度 组织用例树。"""
    tree = OrderedDict()
    for idx, case in enumerate(cases, 1):
        module_path = case.get("模块") or []
        module_name = module_path[1] if len(module_path) > 1 else "未分类模块"
        dimension = module_path[2] if len(module_path) > 2 else "未分类维度"

        tree.setdefault(module_name, OrderedDict())
        tree[module_name].setdefault(dimension, [])
        tree[module_name][dimension].append((idx, case))
    return tree


def render_markdown(cases: list, title: str = "测试用例") -> str:
    if not isinstance(cases, list):
        raise ValueError("输入数据必须是 JSON 数组")

    tree = build_case_tree(cases)
    priority_counts = OrderedDict(
        (p, sum(1 for case in cases if case.get("优先级") == p))
        for p in ("P0", "P1", "P2", "P3")
    )
    req_ids = sorted({case.get("需求ID", "") for case in cases if case.get("需求ID")})

    lines = [
        f"# {title}",
        "",
        "## 概览",
        "",
        f"- 测试用例总数：`{len(cases)}`",
        (
            f"- 优先级分布：`P0 {priority_counts['P0']} / "
            f"P1 {priority_counts['P1']} / "
            f"P2 {priority_counts['P2']} / "
            f"P3 {priority_counts['P3']}`"
        ),
    ]

    if req_ids:
        lines.append(f"- 覆盖需求：`{', '.join(req_ids)}`")

    lines.extend(["", "## 目录结构", ""])
    for module_name, dimensions in tree.items():
        lines.append(f"- `{module_name}`：{' / '.join(dimensions.keys())}")

    lines.append("")

    for module_name, dimensions in tree.items():
        lines.extend([f"## {module_name}", ""])
        for dimension, dim_cases in dimensions.items():
            lines.extend([f"### {dimension}", ""])
            for idx, case in dim_cases:
                priority = case.get("优先级", "")
                title = case.get("用例标题", "").strip() or f"未命名用例 {idx}"
                req_id = case.get("需求ID", "")
                methods = ", ".join(case.get("设计方法", []))
                tag = case.get("标签", "")
                precondition = case.get("前置条件", "")

                lines.extend([f"#### TC{idx:03d} [{priority}] {title}", ""])
                if req_id:
                    lines.append(f"- 需求ID：`{req_id}`")
                if methods:
                    lines.append(f"- 设计方法：`{methods}`")
                if tag:
                    lines.append(f"- 标签：`{tag}`")
                if precondition:
                    lines.append(f"- 前置条件：{precondition}")

                lines.extend(["", "| 步骤 | 预期结果 |", "|------|----------|"])
                for step in case.get("步骤", []):
                    action = str(step.get("操作", "")).replace("\n", " ").strip()
                    expected = str(step.get("预期", "")).replace("\n", " ").strip()
                    lines.append(f"| {action} | {expected} |")
                lines.append("")

    return "\n".join(lines) + "\n"


def generate_markdown(cases: list, output_path: str, title: str = "测试用例"):
    content = render_markdown(cases, title)
    output = Path(output_path)
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(content, encoding="utf-8")
    print(f"已生成: {output}")


def main():
    parser = argparse.ArgumentParser(description="Markdown 测试用例生成器")
    parser.add_argument("-o", "--output", required=True, help="输出 .md 文件路径")
    parser.add_argument("-d", "--data", help="JSON 格式测试用例数据（字符串）")
    parser.add_argument("-f", "--file", help="JSON 文件路径")
    parser.add_argument("--title", default="测试用例", help="Markdown 标题（默认：测试用例）")
    args = parser.parse_args()

    try:
        if args.file:
            cases = json.loads(Path(args.file).read_text(encoding="utf-8"))
        elif args.data:
            cases = json.loads(args.data)
        else:
            cases = json.loads(sys.stdin.read())

        generate_markdown(cases, args.output, args.title)
    except json.JSONDecodeError as exc:
        print(f"JSON 解析错误: {exc}", file=sys.stderr)
        sys.exit(1)
    except ValueError as exc:
        print(f"数据错误: {exc}", file=sys.stderr)
        sys.exit(1)
    except Exception as exc:
        print(f"生成失败: {exc}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
