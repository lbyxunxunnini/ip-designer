"""Verify a delivery and register the saved version."""

import argparse
from datetime import datetime
import fcntl
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
from tempfile import NamedTemporaryFile, TemporaryDirectory

from delivery import (
    HTML_PLACEHOLDER, HTML_SOURCE_MARKER, add_delivery_options, check_delivery, has_content,
    print_result, source_digest,
)


def write_text_atomic(path, text):
    with NamedTemporaryFile(dir=path.parent, mode="w", encoding="utf-8", delete=False) as temporary:
        temporary_path = Path(temporary.name)
        try:
            temporary.write(text)
            temporary.close()
            temporary_path.replace(path)
        finally:
            temporary_path.unlink(missing_ok=True)


def render_html(source):
    try:
        from markdown_it import MarkdownIt
    except ImportError as error:
        raise ValueError("生成 HTML 需要 markdown-it-py。可在运行脚本的 Python 环境安装后重试") from error

    markdown = source.read_bytes()
    body = MarkdownIt("commonmark", {"html": False}).enable("table").render(markdown.decode("utf-8"))
    if not body.strip() or HTML_PLACEHOLDER in body:
        raise ValueError("设计文档缺少可导出的正文")

    return f"""<!doctype html>
<!-- ip-designer: source design-doc.md sha256={source_digest(markdown)} -->
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>设计文档</title>
<style>
body {{ max-width: 56rem; margin: auto; padding: clamp(1rem, 4vw, 3rem);
  color: #20242a; font: 1rem/1.65 system-ui, sans-serif; overflow-wrap: anywhere; }}
img {{ max-width: 100%; height: auto; }}
table {{ border-collapse: collapse; width: 100%; }}
td, th {{ border: 1px solid #cbd1d8; padding: .5rem; text-align: left; }}
pre {{ overflow: auto; padding: .75rem; background: #f4f5f6; }}
@media print {{ body {{ max-width: none; padding: 0; }} }}
</style>
</head>
<body>
<main>
{body}</main>
</body>
</html>
"""


def should_render_html(html, source):
    if not html.exists():
        return True
    text = html.read_text(encoding="utf-8")
    if not text.strip() or HTML_PLACEHOLDER in text:
        return True
    marker = HTML_SOURCE_MARKER.search(text)
    return bool(marker and (not has_content(source) or marker[1] != source_digest(source.read_bytes())))


def update_index(index, project, options):
    now = datetime.now().astimezone().isoformat(timespec="seconds")
    version, _, description = options.version.partition("-")
    version = f"V{int(version[1:])}"
    if index.exists():
        state = json.loads(index.read_text(encoding="utf-8"))
    else:
        state = {"project": project.name, "created_at": now, "versions": []}

    entries = state.get("versions") if isinstance(state, dict) else None
    if not isinstance(entries, list) or any(not isinstance(entry, dict) for entry in entries):
        raise ValueError("versions.json 格式错误，现有索引已保留")

    status = "draft" if options.draft else "final"
    for entry in entries:
        if entry.get("version") != version and entry.get("path") != options.version:
            continue
        if entry.get("path") != options.version:
            raise ValueError(f"{version} 已登记到 {entry.get('path')}，请选择新版本号")
        if entry.get("status", "final") == "final" and status == "draft":
            raise ValueError(f"{version} 已登记为精稿，无法登记为待生成")
        entry["version"] = version
        break
    else:
        entry = {"version": version, "description": description, "created_at": now,
                 "changes": "", "path": options.version}
        entries.append(entry)
        state["current_version"] = version

    if state.get("current_version") == options.version or not state.get("current_version"):
        state["current_version"] = version
    entry.update(mode=options.mode, status=status)
    if options.changes is not None:
        entry["changes"] = options.changes
    return json.dumps(state, ensure_ascii=False, indent=2) + "\n"


def export_pdf_if_available(version_dir):
    source = version_dir / "design-doc.md"
    target = version_dir / "design-doc.pdf"
    if target.exists() or not source.is_file():
        return
    if not (shutil.which("pandoc") and shutil.which("wkhtmltopdf")):
        return

    with TemporaryDirectory(dir=version_dir) as temporary:
        rendered = Path(temporary) / target.name
        result = subprocess.run([
            "pandoc", str(source), "-o", str(rendered), "--pdf-engine=wkhtmltopdf",
            "--resource-path", str(version_dir), "-V", "geometry:margin=2.5cm",
        ], stderr=subprocess.DEVNULL, stdout=subprocess.DEVNULL, check=False)
        if result.returncode == 0 and rendered.is_file() and rendered.stat().st_size > 0:
            rendered.replace(target)
        else:
            print("警告：PDF 转换失败，已保留 Markdown 设计文档")


def export_delivery(args):
    project = args.project_dir
    root = project / args.version
    if not root.is_dir() or root.is_symlink():
        raise ValueError(f"找不到项目内的版本目录：{root}")

    with (project / ".versions.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        html = root / "design-doc.html"
        source = root / "design-doc.md"
        replace_html = args.html and should_render_html(html, source)
        errors, warnings = check_delivery(root, args, replacing_html=replace_html)
        if print_result(errors, warnings, args.draft):
            return 1

        index = project / "versions.json"
        next_index = update_index(index, project, args)
        if replace_html:
            if not source.is_file():
                raise ValueError("生成 HTML 需要 design-doc.md")
            write_text_atomic(html, render_html(source))

        export_pdf_if_available(root)
        if not index.exists() or next_index != index.read_text(encoding="utf-8"):
            write_text_atomic(index, next_index)

    result = "设计方案已保存（精稿待生成）" if args.draft else "导出完成"
    print(f"{result}：{root}")
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("project_dir", type=Path)
    parser.add_argument("version", help="版本目录名，例如 V1 或 V1-初稿")
    parser.add_argument("--changes", help="本版设计改动摘要")
    parser.add_argument("--html", action="store_true", help="按需从设计 Markdown 导出 HTML")
    add_delivery_options(parser)
    args = parser.parse_args()

    if not re.fullmatch(r"V[0-9]+(?:-[^/\\]+)?", args.version):
        parser.error("版本目录名应为 V序号 或 V序号-简短说明")
    try:
        return export_delivery(args)
    except (OSError, ValueError) as error:
        parser.exit(1, f"导出失败：{error}\n")


if __name__ == "__main__":
    sys.exit(main())
