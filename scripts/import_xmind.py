#!/usr/bin/env python3
"""从 XMind 文件反向导入测试用例 JSON（支持 XMind Zen content.json 与本项目 content.xml）。"""

from __future__ import annotations

import argparse
import json
import re
import sys
import zipfile
from difflib import SequenceMatcher
from pathlib import Path
from xml.etree import ElementTree as ET

TC_PREFIX_RE = re.compile(r"^tc(?:-p([0-3]))?:\s*", re.IGNORECASE)
STEP_RE = re.compile(r"^\d+\.\s*")


def get_topic_title(topic: dict) -> str:
    if attributed := topic.get("attributedTitle"):
        if isinstance(attributed, list):
            return "".join(part.get("text", "") for part in attributed)
    return str(topic.get("title", "")).strip()


def get_attached_children(topic: dict) -> list[dict]:
    children = topic.get("children") or {}
    return list(children.get("attached") or [])


def parse_tc_title(raw: str) -> tuple[str | None, str]:
    match = TC_PREFIX_RE.match(raw)
    if not match:
        return None, raw.strip()
    priority = f"P{match.group(1)}" if match.group(1) is not None else None
    title = raw[match.end() :].strip()
    return priority, title


def parse_case_node(topic: dict, module_path: list[str]) -> dict | None:
    raw_title = get_topic_title(topic)
    priority, title = parse_tc_title(raw_title)
    if not title:
        return None

    steps: list[dict[str, str]] = []
    tags = ""
    precondition = ""
    remark = ""

    for child in get_attached_children(topic):
        child_title = get_topic_title(child)
        lower = child_title.lower()
        if lower.startswith("tag:"):
            tags = child_title.split(":", 1)[1].strip()
            continue
        if lower.startswith("pc:"):
            precondition = child_title.split(":", 1)[1].strip()
            continue
        if lower.startswith("rc:"):
            remark = child_title.split(":", 1)[1].strip()
            continue
        if STEP_RE.match(child_title):
            expected = ""
            grandchildren = get_attached_children(child)
            if grandchildren:
                expected = get_topic_title(grandchildren[0])
            steps.append({"操作": child_title, "预期": expected})

    case: dict = {
        "模块": module_path,
        "用例标题": title,
        "优先级": priority or "P1",
        "步骤": steps,
    }
    if tags:
        case["标签"] = tags
    if precondition:
        case["前置条件"] = precondition
    if remark:
        case["备注"] = remark
    return case


def walk_json_topics(
    topic: dict,
    module_ancestors: list[str],
    cases: list[dict],
    product_module: str,
) -> None:
    title = get_topic_title(topic)
    if TC_PREFIX_RE.match(title):
        module_path = [product_module, *module_ancestors]
        case = parse_case_node(topic, module_path)
        if case:
            cases.append(case)
        return

    next_ancestors = module_ancestors + [title] if title else module_ancestors
    for child in get_attached_children(topic):
        walk_json_topics(child, next_ancestors, cases, product_module)


def infer_product_module(root_title: str, baseline: list[dict] | None) -> str:
    if baseline:
        first = baseline[0].get("模块", [])
        if first:
            return str(first[0])
    cleaned = re.sub(r"^v[\d.]+\s*", "", root_title, flags=re.IGNORECASE).strip()
    return cleaned or root_title


def load_xmind_json(xmind_path: Path, baseline: list[dict] | None = None) -> list[dict]:
    with zipfile.ZipFile(xmind_path) as zf:
        if "content.json" in zf.namelist():
            sheets = json.loads(zf.read("content.json").decode("utf-8"))
            if not sheets:
                raise ValueError("content.json 为空")
            root = sheets[0].get("rootTopic") or {}
            root_title = get_topic_title(root)
            cases: list[dict] = []
            product = infer_product_module(root_title, baseline)
            for child in get_attached_children(root):
                walk_json_topics(child, [], cases, product)
            return cases

        if "content.xml" in zf.namelist():
            return load_xmind_xml_content(zf.read("content.xml"))

    raise ValueError("XMind 文件中未找到 content.json 或 content.xml")


def load_xmind_xml_content(xml_bytes: bytes) -> list[dict]:
    ns = {"x": "urn:xmind:xmap:xmlns:content:2.0"}
    root = ET.fromstring(xml_bytes)
    sheet = root.find("x:sheet", ns)
    if sheet is None:
        raise ValueError("content.xml 中未找到 sheet")
    topic = sheet.find("x:topic", ns)
    if topic is None:
        raise ValueError("content.xml 中未找到 root topic")

    def xml_title(node) -> str:
        t = node.find("x:title", ns)
        return (t.text or "").strip() if t is not None else ""

    cases: list[dict] = []
    root_title = xml_title(topic)
    product = infer_product_module(root_title, None)

    def walk(node, ancestors: list[str]) -> None:
        title = xml_title(node)
        if TC_PREFIX_RE.match(title):
            module_path = [product, *ancestors] if ancestors else [product]
            fake = {"title": title, "children": {"attached": []}}
            for child in node.findall("x:children/x:topics/x:topic", ns):
                fake["children"]["attached"].append(
                    {"title": xml_title(child), "children": child.find("x:children", ns)}
                )
            # rebuild children for parse_case_node
            attached = []
            for child in node.findall("x:children/x:topics/x:topic", ns):
                ctitle = xml_title(child)
                entry: dict = {"title": ctitle}
                grandchildren = child.findall("x:children/x:topics/x:topic", ns)
                if grandchildren:
                    entry["children"] = {
                        "attached": [{"title": xml_title(gc)} for gc in grandchildren]
                    }
                attached.append(entry)
            case = parse_case_node({"title": title, "children": {"attached": attached}}, module_path)
            if case:
                cases.append(case)
            return
        new_ancestors = [title] if not ancestors else ancestors + [title]
        for child in node.findall("x:children/x:topics/x:topic", ns):
            walk(child, new_ancestors if ancestors else [title])

    for child in topic.findall("x:children/x:topics/x:topic", ns):
        walk(child, [])

    return cases


def normalize_title(title: str) -> str:
    return re.sub(r"[\s\W_]+", "", title.lower())


def find_baseline_case(case: dict, baseline: list[dict]) -> dict | None:
    mod = tuple(case.get("模块", []))
    nt = normalize_title(case.get("用例标题", ""))
    by_module_title = {
        (tuple(c.get("模块", [])), normalize_title(c.get("用例标题", ""))): c for c in baseline
    }
    exact = by_module_title.get((mod, nt))
    if exact:
        return exact

    by_title = {normalize_title(c.get("用例标题", "")): c for c in baseline}
    if nt in by_title:
        return by_title[nt]

    best: dict | None = None
    best_score = 0.0
    title = case.get("用例标题", "")
    for old in baseline:
        if tuple(old.get("模块", [])) != mod:
            continue
        score = SequenceMatcher(None, normalize_title(old.get("用例标题", "")), nt).ratio()
        if score > best_score:
            best_score = score
            best = old
    if best_score >= 0.72:
        return best
    return None


def merge_with_baseline(imported: list[dict], baseline: list[dict] | None) -> list[dict]:
    if not baseline:
        for case in imported:
            case.setdefault("设计方法", ["ST"])
        return imported

    merged: list[dict] = []
    for case in imported:
        old = find_baseline_case(case, baseline)
        if old:
            case["需求ID"] = old.get("需求ID", "")
            case["设计方法"] = old.get("设计方法", ["ST"])
            if not case.get("前置条件") and old.get("前置条件"):
                case["前置条件"] = old["前置条件"]
            if not case.get("备注") and old.get("备注"):
                case["备注"] = old["备注"]
        else:
            case.setdefault("需求ID", "")
            case.setdefault("设计方法", ["ST"])
        merged.append(case)
    return merged


def import_xmind(
    xmind_path: Path,
    output_json: Path,
    baseline_json: Path | None = None,
    markdown_path: Path | None = None,
    markdown_title: str | None = None,
) -> list[dict]:
    baseline = None
    if baseline_json and baseline_json.exists():
        baseline = json.loads(baseline_json.read_text(encoding="utf-8"))

    cases = load_xmind_json(xmind_path, baseline)
    cases = merge_with_baseline(cases, baseline)

    output_json.parent.mkdir(parents=True, exist_ok=True)
    output_json.write_text(json.dumps(cases, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"已导入 {len(cases)} 条用例 → {output_json}")

    if markdown_path:
        from generate_markdown_cases import generate_markdown

        title = markdown_title or output_json.stem.replace("-测试用例", "")
        generate_markdown(cases, str(markdown_path), title)

    return cases


def main() -> None:
    parser = argparse.ArgumentParser(description="从 XMind 反向导入测试用例 JSON")
    parser.add_argument("-i", "--input", required=True, help="输入 .xmind 文件")
    parser.add_argument("-o", "--output", required=True, help="输出 .json 文件")
    parser.add_argument("-b", "--baseline", help="原 JSON，用于保留需求ID/设计方法")
    parser.add_argument("--markdown", help="同时生成 Markdown 路径")
    parser.add_argument("--title", help="Markdown 标题")
    args = parser.parse_args()

    try:
        import_xmind(
            Path(args.input),
            Path(args.output),
            Path(args.baseline) if args.baseline else None,
            Path(args.markdown) if args.markdown else None,
            args.title,
        )
    except Exception as exc:
        print(f"导入失败: {exc}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
