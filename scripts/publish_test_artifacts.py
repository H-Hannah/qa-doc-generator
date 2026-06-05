#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
发布测试产物到 test-docs。

输入一份测试用例 JSON，生成并更新：
- test-docs/<版本号>/<requirement_id>/v版本号-需求名称-测试用例.json
- test-docs/<版本号>/<requirement_id>/v版本号-需求名称-测试用例.md
- test-docs/<版本号>/<requirement_id>/v版本号-需求名称-测试用例.xmind

可选：
- 将当前输入文件归档为 tmp 下的历史草稿
"""

import argparse
import json
import shutil
import sys
from pathlib import Path

from generate_markdown_cases import generate_markdown
from generate_xmind import generate_xmind
from archive_cases import archive_cases, sanitize_filename
from memory_manager import ensure_memory, record_from_publish


def build_output_dir(project: Path, version: str, requirement_id: str) -> Path:
    return project / "test-docs" / version / requirement_id


def build_json_output_path(project: Path, version: str, requirement_id: str, requirement_name: str) -> Path:
    safe_name = sanitize_filename(requirement_name)
    return build_output_dir(project, version, requirement_id) / f"{version}-{safe_name}-测试用例.json"


def build_md_output_path(project: Path, version: str, requirement_id: str, requirement_name: str) -> Path:
    safe_name = sanitize_filename(requirement_name)
    return build_output_dir(project, version, requirement_id) / f"{version}-{safe_name}-测试用例.md"


def build_xmind_output_path(project: Path, version: str, requirement_id: str, requirement_name: str) -> Path:
    safe_name = sanitize_filename(requirement_name)
    return build_output_dir(project, version, requirement_id) / f"{version}-{safe_name}-测试用例.xmind"


def publish_artifacts(
    project: str,
    input_file: str,
    version: str,
    requirement_id: str,
    requirement_name: str,
    title: str = None,
    archive_draft: bool = False,
    skip_memory: bool = False,
) -> dict:
    project_path = Path(project).resolve()
    source_path = Path(input_file).resolve()

    if not source_path.exists():
        raise FileNotFoundError(f"源文件不存在: {source_path}")

    cases = json.loads(source_path.read_text(encoding="utf-8"))
    if not isinstance(cases, list):
        raise ValueError("输入数据必须是 JSON 数组")

    output_dir = build_output_dir(project_path, version, requirement_id)
    output_dir.mkdir(parents=True, exist_ok=True)

    json_output = build_json_output_path(project_path, version, requirement_id, requirement_name)
    md_output = build_md_output_path(project_path, version, requirement_id, requirement_name)
    xmind_output = build_xmind_output_path(project_path, version, requirement_id, requirement_name)

    # 正式 JSON 永远落到 test-docs
    if source_path != json_output:
        shutil.copy2(source_path, json_output)

    markdown_title = title or f"{version} {requirement_name} 测试用例"
    xmind_title = title or f"{version} {requirement_name}"
    generate_markdown(cases, str(md_output), markdown_title)
    generate_xmind(cases, str(xmind_output), xmind_title)

    archived_draft = None
    if archive_draft:
        archived_draft = archive_cases(
            project=str(project_path),
            input_file=str(source_path),
            version=version,
            requirement_id=requirement_id,
            requirement_name=requirement_name,
            copy_only=True,
        )

    outputs = {
        "json": str(json_output),
        "markdown": str(md_output),
        "xmind": str(xmind_output),
        "draft": str(archived_draft) if archived_draft else None,
    }

    if not skip_memory:
        ensure_memory(str(project_path))
        record_from_publish(
            str(project_path),
            cases,
            version,
            requirement_id,
            requirement_name,
            outputs,
        )

    return outputs


def main():
    parser = argparse.ArgumentParser(description="发布测试产物到 test-docs")
    parser.add_argument("--project", default=".", help="项目根目录，默认当前目录")
    parser.add_argument("--input", required=True, help="输入 JSON 文件路径")
    parser.add_argument("--version", required=True, help="版本号，如 v2.6.3")
    parser.add_argument("--requirement-id", required=True, help="需求包 ID，如 alpha-home-redesign")
    parser.add_argument("--requirement-name", required=True, help="需求名称，如 Alpha首页重构")
    parser.add_argument("--title", help="文档标题；默认使用 版本号 + 需求名称")
    parser.add_argument(
        "--archive-draft",
        action="store_true",
        help="将输入文件按草稿方式额外归档到 tmp 目录",
    )
    parser.add_argument(
        "--skip-memory",
        action="store_true",
        help="跳过写入 .memory/generation-history（调试用）",
    )
    args = parser.parse_args()

    try:
        outputs = publish_artifacts(
            project=args.project,
            input_file=args.input,
            version=args.version,
            requirement_id=args.requirement_id,
            requirement_name=args.requirement_name,
            title=args.title,
            archive_draft=args.archive_draft,
            skip_memory=args.skip_memory,
        )
        print(json.dumps(outputs, ensure_ascii=False, indent=2))
    except json.JSONDecodeError as exc:
        print(f"JSON 解析错误: {exc}", file=sys.stderr)
        sys.exit(1)
    except ValueError as exc:
        print(f"数据错误: {exc}", file=sys.stderr)
        sys.exit(1)
    except Exception as exc:
        print(f"发布失败: {exc}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
