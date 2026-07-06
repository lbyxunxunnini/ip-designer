# 导出配置

## 导出目录结构

```
ip-designer-output/{project_name}/
├── V1-{description}/
│   ├── image.png
│   ├── image.svg          # SVG-only 模型的主视觉最终稿
│   ├── character.svg      # SVG 可作为最终稿时生成
│   ├── structure.svg      # 复杂插画/萌系/柔和像素风的结构规范稿
│   ├── emoji-pack/
│   │   ├── happy.png
│   │   ├── sad.png
│   │   ├── angry.png
│   │   └── ...
│   ├── design-doc.md
│   ├── design-doc.html
│   ├── design-doc.pdf
│   ├── prompts.md
│   ├── character-sheet.md
│   └── palette.json
├── V2-{description}/
│   └── ...
└── versions.json
```

**说明**：默认只导出一个主尺寸文件。不要自动生成 @2x/@3x、多尺寸 icon、avatar、favicon、WebP 等派生文件；仅在用户明确要求时生成。

## 图片导出规格

| 文件名 | 尺寸 | 格式 | 说明 |
|--------|------|------|------|
| image.png | 用户确认的单一主尺寸 | PNG-24 | 有图片生成能力时的主视觉 |
| image.svg | 自适应 viewBox | SVG | SVG-only 模型的主视觉最终稿 |
| character.svg | 自适应 viewBox | SVG | 扁平/极简/线条/符号/像素 icon 最终稿 |
| structure.svg | 自适应 viewBox | SVG | 复杂插画/萌系/柔和像素风的构图、剪影、色彩和裁切规范稿 |

### SVG 交付规则

- `character.svg` / `icon.svg` / `cover.svg` 只在 SVG 能达到最终观感时交付。
- `structure.svg` 不是最终插画，必须在文件内或文档中标注“结构规范稿 / Not final artwork”。
- 像素 SVG 最终稿默认使用 48x48 或 64x64 网格；16x16 / 24x24 只用于 favicon 或极小 sprite。
- 萌系 Q 版、柔和像素 IP、复杂插画、3D、手绘、写实风格必须以单一主尺寸 PNG 精稿或文档方案作为交付入口，并始终导出精细 `prompts.md` 作为生图入口。
- 默认不导出派生尺寸；如果用户明确要多尺寸，必须在 `prompts.md` 中为每个输出文件写明对应复刻提示词和用途。

### 图标裁切规则

- 主体居中
- 上下左右留 10% 边距
- 圆角裁切（iOS 风格）可选
- 保持主体完整性

## Prompt 导出规格 (prompts.md)

`prompts.md` 是所有模式的必需交付物。无论是否已经生成 PNG、是否使用 SVG 最终稿、是否只是导出结构规范稿，每个方案都必须包含可直接投喂生图模型的精细 Prompt。

每个方案至少包含：

- 设计摘要：角色身份、人格、用途、核心识别特征。
- 一致性锁定：头身比、眼睛、鼻口、配饰、标志色块、姿态、禁改项。
- 通用英文主 Prompt：完整描述主体、风格、构图、光影、材质、背景、情绪、色彩。
- Midjourney Prompt：含 `--ar`、版本、风格化参数，必要时含 `--no`。
- DALL·E Prompt：自然语言长提示词，明确不要文字、水印、额外角色。
- Stable Diffusion / SDXL：正向、反向、推荐尺寸、采样器、步数、CFG、seed 策略。
- 变体 Prompt：头像/icon、全身主图、表情包、封面/横幅至少按项目用途提供。
- Negative Prompt：畸形、错手脚、多余肢体、文字、水印、低清晰度、风格漂移等。
- 输出文件映射：逐一列出每个实际输出文件及对应 Prompt，方便其他 agent 直接复刻。

```markdown
# {IP_NAME} AI 生图 Prompt

## 方案 A：{方案名称}

### 设计摘要
- 角色身份：
- 人格关键词：
- 核心识别特征：
- 主色与辅助色：
- 目标用途：

### 角色一致性锁定
- 头身比：
- 眼睛：
- 鼻口：
- 配饰：
- 姿态：
- 禁止改变：

### Universal Prompt (English)
[完整英文描述，覆盖 subject, style, composition, pose, expression, lighting, material, color palette, background, rendering quality]

### Output File Prompt Map

| Output file | Purpose | Reusable prompt |
|-------------|---------|-----------------|
| image.png | 主图 | [该文件的完整复刻提示词] |
| image.svg | SVG-only 主图（如有） | [该文件的完整复刻提示词] |
| character.svg | SVG 最终稿（如有） | [该文件的完整复刻提示词] |
| structure.svg | 结构规范稿（如有） | [该文件的完整复刻提示词] |

### SVG Generation Prompt (for image.svg)
Generate a high-quality standalone SVG vector illustration named image.svg.
Canvas: viewBox="0 0 1024 1024". Output exactly one SVG file.
Use layered <g> groups with clear ids: background, shadow, body, head, ears, face, eyes, nose_mouth, accessories, highlights.
Use <path>, <circle>, <ellipse>, <polygon>, <linearGradient>, <radialGradient>, <clipPath>, <mask>, and subtle <filter> where appropriate.
Use gradients and grouped shapes to create soft light, shadow, highlights, volume, and readable facial details.
Add <title> and <desc>. Keep all styling self-contained. No external images, fonts, links, scripts, watermarks, or text labels inside the artwork.
If pixel-inspired, express it through blocky silhouettes, hard-edged shadows, limited color steps, and crisp contours.
Do not use a 48x48 or 64x64 rect grid. Do not create pixel sprite art unless explicitly requested.
No dense repeated <rect> grid, no low-resolution pixel sprite, no placeholder structure diagram.

### Midjourney
/imagine prompt: [完整英文描述], [风格关键词], [色彩关键词], [构图关键词], [光影材质], [质量关键词] --ar 1:1 --v 6 --stylize 150 --no text, watermark, extra limbs, deformed eyes

### DALL·E
[完整自然语言描述，包含角色、风格、色彩、构图、情绪、背景、输出要求、禁止项]

### Stable Diffusion / SDXL
正向: [详细英文描述]
反向: [不希望出现的元素]
参数: size [尺寸], sampler [采样器], steps [步数], CFG [数值], seed [固定/随机策略]

### Variants
- Avatar/Icon:
- Full-body:
- Emoji/Sticker:
- Cover/Banner:
```

## 角色锁定规格 (character-sheet.md)

```markdown
# {IP_NAME} 角色锁定规范

## 固定参数
| 参数 | 值 | 说明 |
|------|-----|------|
| 头身比 | [比例] | 不可变更 |
| 眼睛 | [描述] | 不可变更 |
| 核心配饰 | [描述] | 不可变更 |
| 标志色块 | [位置+色值] | 不可变更 |
| 线条风格 | [描述] | 不可变更 |

## 禁止变更项
- [列出所有不可修改的特征]

## 三视图描述
- 正面：[描述]
- 侧面：[描述]
- 3/4 侧面：[描述]
```

---

## 文档导出规格

### Markdown (design-doc.md)

- 使用标准 CommonMark 语法
- 色值使用代码块标记
- 表格对齐规范
- 图片使用相对路径

### HTML (design-doc.html)

- 内联样式，无外部依赖
- 色值用色块可视化展示
- 响应式布局，移动端友好
- 打印友好

### PDF (design-doc.pdf)

- A4 尺寸
- 包含封面页
- 色值附带色块
- 高分辨率输出

## 配色文件格式 (palette.json)

```json
{
  "name": "{IP_NAME}",
  "version": "{VERSION}",
  "colors": {
    "primary": {
      "hex": "#FF6B35",
      "rgb": "rgb(255, 107, 53)",
      "name": "主色",
      "usage": "主体、强调元素"
    },
    "secondary": {
      "hex": "#004E89",
      "rgb": "rgb(0, 78, 137)",
      "name": "辅色",
      "usage": "点缀、辅助元素"
    },
    "background": {
      "hex": "#FFFFFF",
      "rgb": "rgb(255, 255, 255)",
      "name": "背景色",
      "usage": "默认背景"
    },
    "text": {
      "hex": "#333333",
      "rgb": "rgb(51, 51, 51)",
      "name": "文字色",
      "usage": "正文文字"
    },
    "accent": {
      "hex": "#FFD700",
      "rgb": "rgb(255, 215, 0)",
      "name": "强调色",
      "usage": "特殊强调、高亮"
    }
  },
  "metadata": {
    "style": "卡通可爱",
    "mood": "亲和温暖",
    "generated_at": "2026-05-22",
    "tool": "IP Designer"
  }
}
```

## versions.json 格式

```json
{
  "project": "{PROJECT_NAME}",
  "created_at": "2026-05-22",
  "current_version": "V3",
  "versions": [
    {
      "version": "V1",
      "description": "初版卡通风",
      "created_at": "2026-05-22T10:00:00",
      "changes": "初始生成",
      "path": "V1-初版卡通风"
    },
    {
      "version": "V2",
      "description": "调整比例",
      "created_at": "2026-05-22T11:00:00",
      "changes": "头部比例增大，更符合 Q 版风格",
      "path": "V2-调整比例"
    },
    {
      "version": "V3",
      "description": "红帽守护者",
      "created_at": "2026-05-22T12:00:00",
      "changes": "帽子颜色从蓝色改为红色",
      "path": "V3-红帽守护者"
    }
  ]
}
```
