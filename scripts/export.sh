#!/bin/bash
# IP Designer - 导出脚本
# 用法: ./export.sh <project_dir> <version>
# 示例: ./export.sh ip-designer-output/my-mascot V1

set -e

PROJECT_DIR="${1:?用法: ./export.sh <project_dir> <version>}"
VERSION="${2:?用法: ./export.sh <project_dir> <version>}"
VERSION_DIR="${PROJECT_DIR}/${VERSION}"

if [ ! -d "$VERSION_DIR" ]; then
  echo "错误: 版本目录不存在: $VERSION_DIR"
  exit 1
fi

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "IP Designer 导出"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "项目: $(basename "$PROJECT_DIR")"
echo "版本: $VERSION"
echo ""

# 检查必要文件
echo "检查文件完整性..."
MISSING=0

if [ ! -f "$VERSION_DIR/image.png" ] && [ ! -f "$VERSION_DIR/image.svg" ]; then
  echo "  缺少: image.png 或 image.svg"
  MISSING=$((MISSING + 1))
fi

for file in design-doc.md character-sheet.md prompts.md; do
  if [ ! -f "$VERSION_DIR/$file" ]; then
    echo "  缺少: $file"
    MISSING=$((MISSING + 1))
  fi
done

if [ $MISSING -gt 0 ]; then
  echo "警告: 缺少 $MISSING 个文件"
fi

# 生成 HTML 版本（如果不存在）
if [ ! -f "$VERSION_DIR/design-doc.html" ] && [ -f "$VERSION_DIR/design-doc.md" ]; then
  echo "生成 HTML 版本..."
  cat > "$VERSION_DIR/design-doc.html" << 'HTMLEOF'
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>IP 设计文档</title>
<style>
  body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif; max-width: 800px; margin: 0 auto; padding: 40px 20px; color: #333; line-height: 1.6; }
  h1 { color: #1a1a1a; border-bottom: 2px solid #eee; padding-bottom: 10px; }
  h2 { color: #444; margin-top: 30px; }
  table { border-collapse: collapse; width: 100%; margin: 15px 0; }
  th, td { border: 1px solid #ddd; padding: 10px; text-align: left; }
  th { background: #f5f5f5; font-weight: 600; }
  .color-swatch { display: inline-block; width: 24px; height: 24px; border-radius: 4px; vertical-align: middle; margin-right: 8px; border: 1px solid #ddd; }
  code { background: #f5f5f5; padding: 2px 6px; border-radius: 3px; font-size: 0.9em; }
  blockquote { border-left: 3px solid #0074D9; margin: 0; padding: 10px 20px; background: #f8f9fa; }
  @media print { body { padding: 20px; } }
</style>
</head>
<body>
MARKDOWN_CONTENT_PLACEHOLDER
</body>
</html>
HTMLEOF
  echo "  HTML 模板已生成（需手动填充内容）"
fi

# 生成 PDF（如果有 pandoc）
if [ ! -f "$VERSION_DIR/design-doc.pdf" ] && [ -f "$VERSION_DIR/design-doc.md" ]; then
  if command -v pandoc &> /dev/null; then
    echo "生成 PDF 版本..."
    pandoc "$VERSION_DIR/design-doc.md" \
      -o "$VERSION_DIR/design-doc.pdf" \
      --pdf-engine=wkhtmltopdf \
      -V geometry:margin=2.5cm \
      2>/dev/null || echo "  PDF 生成失败（需要 wkhtmltopdf）"
  else
    echo "  跳过 PDF（需要 pandoc + wkhtmltopdf）"
  fi
fi

# 单尺寸默认：不自动生成 WebP、@2x/@3x、icon、avatar、favicon 等派生文件。
# 如用户明确要求多尺寸，应由执行者按需生成，并在 prompts.md 中为每个输出文件补充对应 Prompt。

# 生成 SVG 模板（如果文档明确需要 SVG 最终稿或结构规范稿）
if [ ! -f "$VERSION_DIR/character.svg" ]; then
  # 检查 design-doc.md 是否标记为 SVG 最终稿
  if [ -f "$VERSION_DIR/design-doc.md" ] && grep -qiE "SVG 最终稿|character\\.svg|矢量最终稿" "$VERSION_DIR/design-doc.md" 2>/dev/null; then
    echo "检测到 SVG 最终稿需求，生成 character.svg 模板..."
    cat > "$VERSION_DIR/character.svg" << 'SVGEOF'
<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200" width="200" height="200">
  <!-- IP 角色 SVG 最终稿 -->
  <!-- 请根据设计方案在此绘制 -->
</svg>
SVGEOF
    echo "  请根据设计方案编辑 character.svg"
  fi
fi

if [ ! -f "$VERSION_DIR/structure.svg" ]; then
  if [ -f "$VERSION_DIR/design-doc.md" ] && grep -qiE "structure\\.svg|结构规范稿|Not final artwork|萌系|柔和像素|复杂插画" "$VERSION_DIR/design-doc.md" 2>/dev/null; then
    echo "检测到结构规范稿需求，生成 structure.svg 模板..."
    cat > "$VERSION_DIR/structure.svg" << 'SVGEOF'
<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200" width="200" height="200">
  <title>结构规范稿 / Not final artwork</title>
  <!-- 用于锁定剪影、构图、关键色块、安全区和角色规范，不代表最终插画质感 -->
</svg>
SVGEOF
    echo "  请根据设计方案编辑 structure.svg"
  fi
fi

# 生成 palette.json（如果不存在）
if [ ! -f "$VERSION_DIR/palette.json" ]; then
  echo "生成 palette.json 模板..."
  cat > "$VERSION_DIR/palette.json" << 'JSONEOF'
{
  "name": "IP Name",
  "version": "VERSION",
  "colors": {
    "primary": { "hex": "#FF6B35", "name": "主色", "usage": "主体、强调" },
    "secondary": { "hex": "#004E89", "name": "辅色", "usage": "点缀、辅助" },
    "background": { "hex": "#FFFFFF", "name": "背景色", "usage": "默认背景" },
    "text": { "hex": "#333333", "name": "文字色", "usage": "正文文字" }
  }
}
JSONEOF
  echo "  请手动更新色值"
fi

# 生成 prompts.md 模板（如果不存在）
if [ ! -f "$VERSION_DIR/prompts.md" ]; then
  echo "生成 prompts.md 精细模板..."
  cat > "$VERSION_DIR/prompts.md" << 'PROMPTEOF'
# AI 生图 Prompt

> 必需交付物。请将所有占位内容替换为当前方案的精确信息；不要保留泛化短词或空占位。

## 设计摘要

- 角色身份：[填写角色物种/职业/品牌身份]
- 人格关键词：[填写 3-5 个性格词]
- 核心识别特征：[填写剪影、五官、配饰、标志色块]
- 主色与辅助色：[填写 HEX/RGB 与使用位置]
- 目标用途：[头像 / 表情包 / App 图标 / 封面 / 品牌 IP 等]

## 角色一致性锁定

- 头身比：[填写]
- 眼睛：[填写形状、大小、神态、高光]
- 鼻口：[填写位置、形状、表情]
- 配饰：[填写不可变更配饰]
- 姿态：[填写默认姿态和手脚/尾巴位置]
- 禁止改变：[填写禁改项，如颜色、配饰、比例、表情基调]

## Universal Prompt (English)

```
[Write a complete English image-generation prompt here. Include subject, identity, personality, silhouette, facial features, outfit/accessories, pose, composition, camera/view, lighting, material/texture, color palette with HEX references, background, mood, output format, and quality requirements.]
```

## Output File Prompt Map

| Output file | Purpose | Reusable prompt |
|-------------|---------|-----------------|
| image.png | 主图 | [填写可直接复刻 image.png 的完整提示词] |
| image.svg | SVG-only 主图（如有） | [填写可直接复刻 image.svg 的完整 SVG 生成提示词] |
| character.svg | SVG 最终稿（如有） | [填写可直接复刻 character.svg 的结构/矢量提示词] |
| structure.svg | 结构规范稿（如有） | [填写可直接复刻 structure.svg 的构图、剪影、色彩和标注提示词] |

## SVG Generation Prompt (for image.svg)

```text
Generate a high-quality standalone SVG vector illustration named image.svg.
Canvas: viewBox="0 0 1024 1024". Output exactly one SVG file.

Subject:
- Character identity: [填写角色身份]
- Personality: [填写人格关键词]
- Pose and composition: [填写姿态与构图]
- Core recognizable features: [填写剪影、五官、配饰、标志色块]
- Color palette: [填写主色/辅色/点缀色，含 HEX]
- Use case: [填写用途]

SVG implementation requirements:
- Use layered <g> groups with clear ids: background, shadow, body, head, ears, face, eyes, nose_mouth, accessories, highlights.
- Use <path>, <circle>, <ellipse>, <polygon>, <linearGradient>, <radialGradient>, <clipPath>, <mask>, and subtle <filter> where appropriate.
- Use gradients and grouped shapes to create soft light, shadow, highlights, volume, and readable facial details.
- Add <title> and <desc> describing the character, style, use case, and core identifiers.
- Keep the silhouette recognizable at small size.
- Keep all styling self-contained inside the SVG. No external images, fonts, links, scripts, watermarks, or text labels inside the artwork.

Style requirements:
- [填写风格描述，例如 cute mascot, rounded vector illustration, pixel-inspired hard-edged shading but not pixel grid]
- If pixel-inspired, express it through blocky silhouettes, hard-edged shadows, limited color steps, and crisp contours.
- Do not use a 48x48 or 64x64 rect grid. Do not create pixel sprite art unless explicitly requested.

Quality bar:
- Clear eyes, nose, mouth, ears, body proportion, and accessories.
- At least 8 meaningful color levels.
- Use main light, shadow, cast shadow, and local highlights.
- Professional SVG structure with readable grouping and reusable gradients.

Negative constraints:
- No dense repeated <rect> grid.
- No low-resolution pixel sprite.
- No placeholder structure diagram.
- No text, watermark, signature, external image, broken anatomy, duplicate character, or cropped head.
```

## Midjourney

```
/imagine prompt: [complete English prompt], [style keywords], [composition], [lighting], [material], [color palette], high quality character design, clean silhouette, consistent mascot identity --ar 1:1 --v 6 --stylize 150 --no text, watermark, logo, signature, extra limbs, malformed paws, deformed eyes, duplicate character, blurry, low resolution
```

## DALL·E

```
Create [asset type] of [character identity]. The character must keep these exact identifying features: [locked features]. Use [style], [color palette], [composition], [lighting], and [background]. The image should feel [mood/personality]. Do not include text, watermark, extra characters, extra limbs, distorted anatomy, or unrelated props.
```

## Stable Diffusion / SDXL

```
正向: [complete English positive prompt with subject, style, composition, lighting, material, color palette, background, quality tags]
反向: text, watermark, signature, logo, lowres, blurry, bad anatomy, extra limbs, missing limbs, malformed paws, deformed eyes, duplicate character, cropped head, out of frame, noisy background, inconsistent colors, wrong accessories
参数: size 1024x1024, sampler DPM++ 2M Karras, steps 30-40, CFG 6.5-8, seed fixed for consistency when iterating
```

## 变体 Prompt

### Avatar / Icon

```
[填写头像或图标版本提示词，强调居中构图、安全区、清晰剪影、小尺寸可读性]
```

### Full-body Character

```
[填写全身主图提示词，强调头身比、姿态、四肢/尾巴/配饰完整]
```

### Emoji / Sticker

```
[填写表情包版本提示词，强调透明背景、夸张表情、粗轮廓、小尺寸可读性]
```

### Cover / Banner

```
[填写封面版本提示词，强调横向构图、留白区域、背景层次、主体位置]
```
PROMPTEOF
  echo "  请根据设计方案填写精细 Prompt，不能保留占位符"
fi

# 生成 character-sheet.md 模板（如果不存在）
if [ ! -f "$VERSION_DIR/character-sheet.md" ]; then
  echo "生成 character-sheet.md 模板..."
  cat > "$VERSION_DIR/character-sheet.md" << 'CHARSHEETEOF'
# 角色锁定规范

## 固定参数

| 参数 | 值 | 说明 |
|------|-----|------|
| 头身比 | [填写] | 不可变更 |
| 眼睛 | [填写] | 不可变更 |
| 核心配饰 | [填写] | 不可变更 |
| 标志色块 | [填写] | 不可变更 |
| 线条风格 | [填写] | 不可变更 |

## 禁止变更项
- [列出所有不可修改的特征]

## 三视图描述
- 正面：[描述]
- 侧面：[描述]
- 3/4 侧面：[描述]
CHARSHEETEOF
  echo "  请根据设计方案填写角色规范"
fi

# 更新 versions.json
echo "更新版本索引..."
VERSIONS_FILE="${PROJECT_DIR}/versions.json"
if [ ! -f "$VERSIONS_FILE" ]; then
  cat > "$VERSIONS_FILE" << JSONEOF
{
  "project": "$(basename "$PROJECT_DIR")",
  "created_at": "$(date +%Y-%m-%dT%H:%M:%S)",
  "current_version": "$VERSION",
  "versions": []
}
JSONEOF
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "导出完成"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "文件清单:"
ls -la "$VERSION_DIR" 2>/dev/null | grep -v "^total\|^\." || echo "  (空)"
echo ""
echo "版本目录: $VERSION_DIR"
