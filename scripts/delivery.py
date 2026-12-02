"""Check the files and prompt mappings for a saved design delivery."""

import argparse
from collections import Counter, defaultdict
from fnmatch import fnmatchcase
from hashlib import sha256
from pathlib import Path
import re
import sys


PRIMARY_FILES = {
    "ip": ("image.png", "image.svg"),
    "single": ("image.png", "image.svg"),
    "icon": ("icon.png", "icon.svg"),
    "cover": ("cover.png", "cover.svg"),
    "emoji": (),
}
PALETTE_MODES = {"single", "icon", "cover"}
VISUAL_FORMATS = {".png", ".svg", ".webp", ".gif", ".jpg", ".jpeg", ".ico"}
EMOJI_FORMATS = {".png", ".gif", ".svg"}
EMOJI_SUPPORT_FILES = {"structure.svg", "emoji-sprite.svg", "character.svg"}
DERIVED_PATTERNS = ("*@2x.*", "*@3x.*", "icon-*.png", "avatar-*.png", "favicon*", "*.webp")
DIMENSION_SUFFIX = re.compile(r"(?:^|[-_@])\d+x\d+$")
HTML_PLACEHOLDER = "MARKDOWN_CONTENT_PLACEHOLDER"
HTML_SOURCE_MARKER = re.compile(r"<!-- ip-designer: source design-doc\.md sha256=([a-f0-9]{64}) -->")
PROMPT_PLACEHOLDERS = re.compile(
    r"\[(?:填写|complete|Write|该文件的完整复刻提示词|完整英文描述|完整自然语言描述|详细英文描述|不希望出现的元素)"
    r"|\{(?:MJ_PROMPT|DALLE_PROMPT|SD_POSITIVE|IP_NAME|方案名称|按用途和画面比例填写)\}|在此填写",
    re.IGNORECASE,
)
PROMPT_SECTIONS = (
    "Midjourney", "DALL", "Stable Diffusion|SDXL", "反向|Negative",
    "角色一致性|一致性锁定", "Universal Prompt", "变体|Variant",
    "text, watermark|水印|extra limbs|bad anatomy|畸形|多余肢体",
)
IP_SECTIONS = (
    "项目概述", "设计决策", "视觉规范", "色彩", "形象详情", "应用场景", "迭代历史",
    "核心识别特征", "角色锁定", "AI 生图", "世界观", "IP 宇宙扩展",
)
OUTPUT_MAP_HEADER = re.compile(r"^\s*(#{1,6})\s+.*(?:Output File Prompt Map|输出文件)", re.IGNORECASE)
MAPPING_SEPARATOR = re.compile(r"\s*[：:]\s*|\s+[—–-]\s+")


def add_delivery_options(parser):
    parser.add_argument("--mode", choices=PRIMARY_FILES, default="ip", help="交付模式（默认 ip）")
    parser.add_argument("--draft", action="store_true", help="按生图受阻的设计方案校验")
    parser.add_argument("--allow-derived", action="store_true", help="用户已明确要求附加尺寸或格式")
    parser.add_argument("--emoji-count", choices=(8, 12, 16), type=int, default=8, help="表情包张数（默认 8）")


def has_content(path):
    return path.is_file() and path.stat().st_size > 0


def source_digest(source):
    return sha256(source).hexdigest()


def visual_files(root):
    return sorted(
        path.relative_to(root).as_posix()
        for path in root.rglob("*")
        if path.is_file() and path.suffix.lower() in VISUAL_FORMATS
    )


def output_map(text):
    lines = text.splitlines()
    for index, line in enumerate(lines):
        header = OUTPUT_MAP_HEADER.match(line)
        if not header:
            continue
        mapped_names = set()
        for line in lines[index + 1:]:
            heading = re.match(r"^\s*(#{1,6})\s+", line)
            if heading and len(heading[1]) <= len(header[1]):
                break
            entry = re.sub(r"^\s*(?:[-*+]\s+|\d+[.)]\s+)", "", line).strip()
            if entry.startswith("|"):
                row = entry[1:-1] if entry.endswith("|") else entry[1:]
                columns = re.split(r"(?<!\\)\|", row)
                if len(columns) != 3:
                    continue
            else:
                columns = MAPPING_SEPARATOR.split(entry, maxsplit=1)
            if len(columns) > 1 and columns[-1].strip(" `\t"):
                mapped_names.add(columns[0].strip().strip("`"))
        return mapped_names
    return set()


def check_prompts(root, prompts, visuals, errors):
    if not has_content(prompts):
        errors.append(f"缺少提示词或文件为空：{prompts.relative_to(root)}")
        return

    text = prompts.read_text(encoding="utf-8")
    for section in PROMPT_SECTIONS:
        if not re.search(section, text, re.IGNORECASE):
            errors.append(f"prompts.md 缺少 {section}")
    if PROMPT_PLACEHOLDERS.search(text):
        errors.append("prompts.md 仍含占位内容")

    mapping = output_map(text)
    if visuals and not mapping:
        errors.append("prompts.md 缺少输出文件提示词映射")
        return

    basenames = Counter(Path(name).name for name in visuals)
    for name in visuals:
        basename = Path(name).name
        accepted_names = {name}
        if basename != name and basenames[basename] == 1:
            accepted_names.add(basename)
        if mapping.isdisjoint(accepted_names):
            errors.append(f"prompts.md 缺少输出文件对应提示词：{name}")

    if "image.svg" in visuals:
        for section in (r"SVG Generation Prompt", r"viewBox"):
            if not re.search(section, text, re.IGNORECASE):
                errors.append(f"prompts.md 缺少 SVG 规范：{section}")


def check_design_doc(root, mode, draft, errors):
    doc = root / "design-doc.md"
    if mode != "ip" and not draft and not doc.exists():
        return
    if not has_content(doc):
        errors.append("缺少设计文档或文件为空：design-doc.md")
        return
    text = doc.read_text(encoding="utf-8")
    if not text.strip() or HTML_PLACEHOLDER in text:
        errors.append("design-doc.md 缺少设计正文")
        return
    if mode == "ip" and not draft:
        for section in IP_SECTIONS:
            if section not in text:
                errors.append(f"design-doc.md 缺少 {section}")


def check_emoji(root, options, errors):
    pack = root / "emoji-pack" if (root / "emoji-pack").is_dir() else root
    stickers = [
        path for path in pack.iterdir()
        if path.suffix.lower() in EMOJI_FORMATS
        and path.name not in EMOJI_SUPPORT_FILES
        and has_content(path)
    ]
    # A PNG and an SVG of the same expression are one sticker.
    count = len({path.stem for path in stickers})
    if count != options.emoji_count:
        errors.append(f"表情包实际包含 {count} 个表情，预期 {options.emoji_count} 个")


def check_delivery(root, options, replacing_html=False):
    errors, warnings = [], []
    if not root.is_dir():
        return [f"版本目录不存在：{root}"], warnings

    mode = options.mode
    if not options.draft:
        required = PRIMARY_FILES[mode]
        if required and not any(has_content(root / name) for name in required):
            errors.append(f"缺少主视觉文件或文件为空：{' 或 '.join(required)}")
        if mode in PALETTE_MODES and not has_content(root / "palette.json"):
            errors.append("缺少配色文件或文件为空：palette.json")
        if mode == "emoji":
            check_emoji(root, options, errors)

    visuals = visual_files(root)
    variants = defaultdict(list)
    for name in visuals:
        asset = root / name
        variants[asset.with_suffix("")].append(name)
        if not has_content(asset):
            errors.append(f"视觉文件为空：{name}")
        is_derived = DIMENSION_SUFFIX.search(asset.stem.lower()) or any(
            fnmatchcase(asset.name.lower(), pattern) for pattern in DERIVED_PATTERNS
        )
        if not options.allow_derived and is_derived:
            errors.append(f"附加尺寸或格式需由用户明确要求：{name}")
        if name in ("image.svg", "character.svg"):
            text = asset.read_text(encoding="utf-8")
            if len(re.findall(r"<rect\b", text)) > 200 and len(re.findall(r"<path\b", text)) < 20:
                warnings.append(f"{name} 疑似密集 rect 网格，请按用途检查实际画面")

    if not options.allow_derived:
        for names in variants.values():
            if len(names) > 1:
                errors.append(f"附加格式需由用户明确要求：{'、'.join(names)}")

    prompts = root / "prompts.md"
    if mode == "emoji" and not prompts.exists() and (root / "emoji-pack" / "prompts.md").is_file():
        prompts = root / "emoji-pack" / "prompts.md"
    check_prompts(root, prompts, visuals, errors)
    check_design_doc(root, mode, options.draft, errors)

    html = root / "design-doc.html"
    if html.exists() and not replacing_html:
        if not has_content(html):
            errors.append("设计文档为空：design-doc.html")
        else:
            text = html.read_text(encoding="utf-8")
            marker = HTML_SOURCE_MARKER.search(text)
            source = root / "design-doc.md"
            if HTML_PLACEHOLDER in text:
                errors.append("design-doc.html 仍为占位模板，可用 export.sh --html 重新生成")
            elif marker and (not has_content(source) or marker[1] != source_digest(source.read_bytes())):
                errors.append("design-doc.html 与 Markdown 正文不一致，可用 export.sh --html 刷新")

    return errors, warnings


def print_result(errors, warnings, draft):
    for message in warnings:
        print(f"警告：{message}")
    for message in errors:
        print(f"失败：{message}", file=sys.stderr)
    if not errors:
        result = "设计方案校验通过（精稿待生成）" if draft else "交付完整性校验通过"
        print(result)
    return int(bool(errors))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("version_dir", type=Path)
    add_delivery_options(parser)
    args = parser.parse_args()
    try:
        errors, warnings = check_delivery(args.version_dir, args)
    except (OSError, UnicodeError) as error:
        parser.exit(1, f"无法校验交付文件：{error}\n")
    return print_result(errors, warnings, args.draft)


if __name__ == "__main__":
    sys.exit(main())
