#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
将测试用例 JSON 草稿归档到结构化 tmp 目录。

默认目录结构：
tmp/<版本号>/<requirement_id>/cases_<时间戳>.json

若输入文件不是时间戳命名，则回退保存为：
tmp/<版本号>/<requirement_id>/draft-<源文件名>.json
"""

import argparse
import re
import shutil
import sys
from pathlib import Path


INVALID_FILENAME_CHARS = r'[\\/:*?"<>|]'


def sanitize_filename(name: str) -> str:
    """将需求名称清洗为可安全落盘的文件名片段。"""
    cleaned = re.sub(INVALID_FILENAME_CHARS, "-", name).strip()
    cleaned = re.sub(r"\s+", " ", cleaned)
    return cleaned.rstrip(".") or "未命名需求"


def build_output_path(
    project: Path,
    input_path: Path,
    version: str,
    requirement_id: str,
    requirement_name: str,
) -> Path:
    del requirement_name  # 仅保留参数兼容性，tmp 中只保存草稿文件名

    source_name = input_path.name
    if re.fullmatch(r"cases_\d{14}\.json", source_name):
        filename = source_name
    else:
        source_stem = sanitize_filename(input_path.stem)
        filename = f"draft-{source_stem}.json"
    return project / "tmp" / version / requirement_id / filename


def archive_cases(
    project: str,
    input_file: str,
    version: str,
    requirement_id: str,
    requirement_name: str,
    copy_only: bool = False,
) -> Path:
    project_path = Path(project).resolve()
    source_path = Path(input_file).resolve()

    if not source_path.exists():
        raise FileNotFoundError(f"源文件不存在: {source_path}")

    target_path = build_output_path(
        project_path,
        source_path,
        version,
        requirement_id,
        requirement_name,
    )
    target_path.parent.mkdir(parents=True, exist_ok=True)

    if copy_only:
        shutil.copy2(source_path, target_path)
    else:
        shutil.move(str(source_path), str(target_path))

    return target_path


def main():
    parser = argparse.ArgumentParser(description="归档测试用例草稿 JSON 到结构化 tmp 目录")
    parser.add_argument("--project", default=".", help="项目根目录，默认当前目录")
    parser.add_argument("--input", required=True, help="待归档的草稿 JSON 文件路径")
    parser.add_argument("--version", required=True, help="版本号，如 v2.6.3")
    parser.add_argument("--requirement-id", required=True, help="需求包 ID，如 alpha-home-redesign")
    parser.add_argument("--requirement-name", required=True, help="需求名称，如 Alpha首页重构")
    parser.add_argument(
        "--copy",
        action="store_true",
        help="复制而不是移动源文件；默认移动到草稿归档路径",
    )
    args = parser.parse_args()

    try:
        output_path = archive_cases(
            project=args.project,
            input_file=args.input,
            version=args.version,
            requirement_id=args.requirement_id,
            requirement_name=args.requirement_name,
            copy_only=args.copy,
        )
        print(output_path)
    except Exception as exc:
        print(f"归档失败: {exc}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
