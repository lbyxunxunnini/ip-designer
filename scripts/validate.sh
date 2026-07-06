#!/bin/bash
# IP Designer - 文档完整性校验
# 用法: ./validate.sh <version_dir>
# 示例: ./validate.sh ip-designer-output/my-mascot/V1-初版

set -e

VERSION_DIR="${1:?用法: ./validate.sh <version_dir>}"

if [ ! -d "$VERSION_DIR" ]; then
  echo "错误: 目录不存在: $VERSION_DIR"
  exit 1
fi

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "IP Designer 完整性校验"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "目录: $VERSION_DIR"
echo ""

PASS=0
WARN=0
FAIL=0

check_file() {
  local file="$1"
  local required="$2"
  local desc="$3"

  if [ -f "$VERSION_DIR/$file" ]; then
    SIZE=$(wc -c < "$VERSION_DIR/$file" | tr -d ' ')
    if [ "$SIZE" -gt 0 ]; then
      echo "  ✓ $desc ($file) - ${SIZE}B"
      PASS=$((PASS + 1))
    else
      echo "  ✗ $desc ($file) - 文件为空"
      FAIL=$((FAIL + 1))
    fi
  else
    if [ "$required" = "required" ]; then
      echo "  ✗ $desc ($file) - 缺失（必需）"
      FAIL=$((FAIL + 1))
    else
      echo "  ⚠ $desc ($file) - 缺失（可选）"
      WARN=$((WARN + 1))
    fi
  fi
}

echo "图片文件"
echo "────────"
check_file "image.png" "optional" "PNG 主图"
check_file "image.svg" "optional" "SVG 主图"
check_file "character.svg" "optional" "SVG 最终稿"
check_file "structure.svg" "optional" "结构规范稿"

if [ ! -f "$VERSION_DIR/image.png" ] && [ ! -f "$VERSION_DIR/image.svg" ]; then
  echo "  ✗ 缺少主视觉文件：必须提供 image.png 或 image.svg"
  FAIL=$((FAIL + 1))
fi

DERIVED_FILES=$(find "$VERSION_DIR" -maxdepth 1 -type f \( -name 'image@2x.png' -o -name 'image@3x.png' -o -name 'icon-*.png' -o -name 'avatar-*.png' -o -name 'favicon*' -o -name '*.webp' \) 2>/dev/null | wc -l | tr -d ' ')
if [ "$DERIVED_FILES" -gt 0 ]; then
  echo "  ✗ 检测到 $DERIVED_FILES 个派生尺寸/格式文件；默认只允许一个主尺寸，除非用户明确要求多尺寸"
  FAIL=$((FAIL + 1))
fi

if [ ! -f "$VERSION_DIR/image.png" ] && [ ! -f "$VERSION_DIR/image.svg" ] && { [ -f "$VERSION_DIR/character.svg" ] || [ -f "$VERSION_DIR/structure.svg" ]; }; then
  echo "  ✗ 只有 character.svg/structure.svg 而缺少 image.png 或 image.svg：主视觉交付不合格"
  FAIL=$((FAIL + 1))
fi

for svg_candidate in "$VERSION_DIR/image.svg" "$VERSION_DIR/character.svg"; do
  if [ -f "$svg_candidate" ]; then
    svg_name=$(basename "$svg_candidate")
    RECT_COUNT=$(grep -c "<rect" "$svg_candidate" 2>/dev/null || true)
    PATH_COUNT=$(grep -c "<path" "$svg_candidate" 2>/dev/null || true)
    SHAPE_COUNT=$(grep -cE "<(circle|ellipse|polygon|path|linearGradient|radialGradient|filter|mask|clipPath)" "$svg_candidate" 2>/dev/null || true)
    if [ "$RECT_COUNT" -gt 200 ] && [ "$PATH_COUNT" -lt 20 ]; then
      echo "  ✗ $svg_name 包含大量 rect（${RECT_COUNT} 个）且 path 很少（${PATH_COUNT} 个），疑似 64x64 网格像素稿冒充高质量 SVG"
      FAIL=$((FAIL + 1))
    fi
    if [ "$svg_name" = "image.svg" ] && [ "$SHAPE_COUNT" -lt 12 ]; then
      echo "  ✗ image.svg 矢量层次不足（关键形状/渐变/滤镜数量 ${SHAPE_COUNT}），不符合高质量 SVG 主图要求"
      FAIL=$((FAIL + 1))
    fi
  fi
done

echo ""
echo "文档文件"
echo "────────"
check_file "design-doc.md" "required" "设计文档 (MD)"
check_file "design-doc.html" "optional" "设计文档 (HTML)"
check_file "design-doc.pdf" "optional" "设计文档 (PDF)"

echo ""
echo "配置文件"
echo "────────"
check_file "palette.json" "optional" "配色文件"

echo ""
echo "新增文件"
echo "────────"
check_file "prompts.md" "required" "AI 生图 Prompt"
check_file "character-sheet.md" "optional" "角色锁定规范"

echo ""
echo "Prompt 质量校验"
echo "──────────────"

if [ -f "$VERSION_DIR/prompts.md" ]; then
  PROMPTS="$VERSION_DIR/prompts.md"

  check_prompt_section() {
    local section="$1"
    if grep -qi "$section" "$PROMPTS" 2>/dev/null; then
      echo "  ✓ prompts.md 包含: $section"
      PASS=$((PASS + 1))
    else
      echo "  ✗ prompts.md 缺少: $section"
      FAIL=$((FAIL + 1))
    fi
  }

  check_prompt_section "Midjourney"
  check_prompt_section "DALL"
  check_prompt_section "Stable Diffusion\\|SDXL"
  check_prompt_section "反向\\|Negative"
  check_prompt_section "角色一致性\\|一致性锁定"
  check_prompt_section "Universal Prompt"
  check_prompt_section "变体\\|Variant"
  check_prompt_section "Output File Prompt Map\\|输出文件"

  if [ -f "$VERSION_DIR/image.svg" ]; then
    check_prompt_section "SVG Generation Prompt"
    check_prompt_section "viewBox"
    check_prompt_section "path"
    check_prompt_section "linearGradient\\|radialGradient"
    check_prompt_section "No dense repeated <rect>\\|不要.*rect"
  fi

  if grep -qE "\\[填写|\\[complete|\\[Write|\\{MJ_PROMPT\\}|\\{DALLE_PROMPT\\}|\\{SD_POSITIVE\\}|在此填写" "$PROMPTS" 2>/dev/null; then
    echo "  ✗ prompts.md 仍包含占位符，必须替换为当前方案的精细提示词"
    FAIL=$((FAIL + 1))
  else
    echo "  ✓ prompts.md 未发现模板占位符"
    PASS=$((PASS + 1))
  fi

  if grep -qiE "text, watermark|水印|extra limbs|bad anatomy|畸形|多余肢体" "$PROMPTS" 2>/dev/null; then
    echo "  ✓ prompts.md 包含负面提示词约束"
    PASS=$((PASS + 1))
  else
    echo "  ✗ prompts.md 缺少负面提示词约束"
    FAIL=$((FAIL + 1))
  fi

  VISUAL_FILES=$(find "$VERSION_DIR" -maxdepth 1 -type f \( -name '*.png' -o -name '*.svg' -o -name '*.webp' \) 2>/dev/null)
  while IFS= read -r visual_file; do
    [ -z "$visual_file" ] && continue
    base_name=$(basename "$visual_file")
    if grep -qF "$base_name" "$PROMPTS" 2>/dev/null; then
      echo "  ✓ prompts.md 映射输出文件: $base_name"
      PASS=$((PASS + 1))
    else
      echo "  ✗ prompts.md 缺少输出文件对应 Prompt: $base_name"
      FAIL=$((FAIL + 1))
    fi
  done <<EOF
$VISUAL_FILES
EOF
else
  echo "  ✗ prompts.md 不存在，无法校验精细提示词"
fi

# 校验文档内容完整性
echo ""
echo "文档内容校验"
echo "────────────"

if [ -f "$VERSION_DIR/design-doc.md" ]; then
  DOC="$VERSION_DIR/design-doc.md"

  check_section() {
    local section="$1"
    if grep -qi "$section" "$DOC" 2>/dev/null; then
      echo "  ✓ 包含章节: $section"
      PASS=$((PASS + 1))
    else
      echo "  ✗ 缺少章节: $section"
      FAIL=$((FAIL + 1))
    fi
  }

  check_section "项目概述"
  check_section "设计决策"
  check_section "视觉规范"
  check_section "色彩"
  check_section "形象详情"
  check_section "应用场景"
  check_section "迭代历史"

  # 检查是否包含色值
  if grep -qE "#[0-9A-Fa-f]{6}" "$DOC" 2>/dev/null; then
    echo "  ✓ 包含 HEX 色值"
    PASS=$((PASS + 1))
  else
    echo "  ⚠ 未发现 HEX 色值"
    WARN=$((WARN + 1))
  fi

  # 检查是否包含新增章节
  check_section "核心识别特征"
  check_section "角色锁定"
  check_section "AI 生图"
  check_section "世界观"
  check_section "IP 宇宙扩展"
else
  echo "  ✗ 文档不存在，跳过内容校验"
fi

# 汇总
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "校验结果"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  通过: $PASS"
echo "  警告: $WARN"
echo "  失败: $FAIL"
echo ""

if [ $FAIL -eq 0 ]; then
  echo "状态: ✓ 完整性校验通过"
  exit 0
else
  echo "状态: ✗ 校验失败，必须返工后再交付"
  exit 1
fi
