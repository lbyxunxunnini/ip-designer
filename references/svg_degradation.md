# SVG 与图片精稿策略

## 核心原则

SVG 不是所有视觉风格的低成本替代品。IP Designer 必须先保证最终观感，再决定 SVG 的角色：

- **单一主尺寸 PNG 精稿**：有图片生成能力时，承担复杂质感、柔和光影、可爱 Q 版、手绘、3D、写实、柔和像素等最终视觉。
- **image.svg 高质量矢量精稿**：只有 SVG 能力时，作为主视觉最终稿；必须用 path、circle、ellipse、polygon、gradient、mask/filter、分层 group 等矢量语言完成，不得用密集 rect 网格冒充。
- **SVG 最终稿**：也适用于扁平几何、极简符号、线条风、品牌标识、明确低分辨率像素 icon 等矢量天然适配场景。
- **structure.svg 结构稿**：用于锁定剪影、头身比、五官位置、配饰位置、关键色块和安全区；它是规范稿，不是最终插画。
- **prompts.md**：无论是否生成图片，都必须沉淀可直接投喂生图模型的精细 Midjourney / DALL·E / Stable Diffusion 或 SDXL Prompt。

禁止把 16x16、20x20、24x24、64x64 这类 rect 网格 SVG 当作萌系 IP 或复杂插画的最终交付物。

失败案例约束：如果用户要的是“生成图、单张图、IP 主图、萌系角色、柔和像素插画”，最终目录只有 `character.svg` / `structure.svg` 且没有 `image.png` 或 `image.svg`，该结果必须判定为失败。SVG-only 模型必须交付 `image.svg`，而不是把结构稿当最终图。

## 风格适配矩阵

| 风格 | SVG 适配度 | SVG 输出策略 |
|------|-----------|-------------|
| 高质量矢量插画 | ★★★★★ | SVG-only 模型默认输出 `image.svg`，用矢量形状/渐变/分层完成 |
| 扁平几何 | ★★★★★ | image.svg / character.svg 可作为最终稿 |
| 极简符号 | ★★★★★ | character.svg / icon.svg 可作为最终稿 |
| 线条风 | ★★★★☆ | character.svg 可作为最终稿，注意统一 stroke |
| 明确低分辨率像素 icon | ★★★★☆ | pixel.svg 可作为最终稿，建议 48x48+ 网格 |
| 柔和像素 IP / 像素插画 | ★★☆☆☆ | 有图片能力用 PNG；SVG-only 用像素感矢量插画 `image.svg`，不要用密集 rect 网格 |
| 萌系Q版 | ★★☆☆☆ | 有图片能力用 PNG；SVG-only 用高质量 `image.svg` + prompts.md |
| 日系动漫 | ★☆☆☆☆ | 单一主尺寸 PNG 或文档输出，必须附 prompts.md；可选 structure.svg |
| 3D/粘土风 | ★☆☆☆☆ | 单一主尺寸 PNG 或文档输出，必须附 prompts.md；可选 structure.svg |
| 手绘水彩 | ★☆☆☆☆ | 单一主尺寸 PNG 或文档输出，必须附 prompts.md；可选 structure.svg |
| 写实风格 | ★☆☆☆☆ | 单一主尺寸 PNG 或文档输出，必须附 prompts.md；可选 structure.svg |

## 降级链路

```
能力检测
├── 有生图能力 → 单一主尺寸 PNG 精稿 + structure.svg + 设计文档 + 精细 prompts.md + IP 宇宙扩展建议
└── 无生图能力 → 进入风格适配判断：
    ├── SVG-only 视觉生成 → image.svg 高质量矢量精稿 + 文档 + 精细 prompts.md
    ├── 扁平几何/极简符号/线条风 → image.svg 或 character.svg 作为最终稿 + 文档 + 精细 prompts.md
    ├── 明确低分辨率像素 icon → pixel.svg 作为最终稿（48x48+ 优先）+ PNG 预览 + 文档 + 精细 prompts.md
    ├── 萌系Q版/柔和像素/复杂插画 → structure.svg + 设计文档 + 精细 prompts.md
    └── 日系动漫/3D/手绘/写实 → 设计文档 + 精细 prompts.md；需要构图时补 structure.svg
```

## SVG 输出规范

### image.svg 高质量矢量精稿规范

当模型只能生成 SVG 时，输出 `image.svg` 作为主视觉最终稿。

要求：

- 使用 `<path>`、`<circle>`、`<ellipse>`、`<polygon>`、`<linearGradient>`、`<radialGradient>`、`<clipPath>`、`<mask>`、`<filter>`、`<g>` 分层组织画面。
- 允许“像素风/方块感”，但必须是设计化的块面、轮廓、阴影和层次，不得逐像素铺满 64x64 rect 网格。
- 萌系角色必须有清晰五官、表情、身体比例、配饰、色彩层次和可识别剪影。
- 文件内添加 `<title>` 和 `<desc>`，说明角色、风格、用途和核心识别特征。
- 主视觉文件名使用 `image.svg`。`structure.svg` 只做结构规范稿，不能替代 `image.svg`。
- 若确实要像素 sprite/icon，文件名用 `pixel.svg`，并在 `prompts.md` 中说明用户明确要求低分辨率像素资产。

### SVG Generation Prompt 模板

生成 `image.svg` 前，必须把当前角色设定填入以下模板，并把完整模板写入 `prompts.md` 的 `SVG Generation Prompt` 章节。不得只写“画一只可爱猫咪”。

```text
Generate a high-quality standalone SVG vector illustration named image.svg.
Canvas: viewBox="0 0 1024 1024". Output exactly one SVG file.

Subject:
- Character identity: {角色身份}
- Personality: {人格关键词}
- Pose and composition: {姿态与构图}
- Core recognizable features: {剪影、五官、配饰、标志色块}
- Color palette: {主色/辅色/点缀色，含 HEX}
- Use case: {头像/IP主图/封面/表情等}

SVG implementation requirements:
- Use layered <g> groups with clear ids: background, shadow, body, head, ears, face, eyes, nose_mouth, accessories, highlights.
- Use <path>, <circle>, <ellipse>, <polygon>, <linearGradient>, <radialGradient>, <clipPath>, <mask>, and subtle <filter> where appropriate.
- Use gradients and grouped shapes to create soft light, shadow, highlights, volume, and readable facial details.
- Add <title> and <desc> describing the character, style, use case, and core identifiers.
- Keep the silhouette recognizable at small size.
- Keep all styling self-contained inside the SVG. No external images, fonts, links, scripts, watermarks, or text labels inside the artwork.

Style requirements:
- {风格描述，例如 cute mascot, rounded vector illustration, pixel-inspired hard-edged shading but not pixel grid}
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

### structure.svg 结构稿规范

当 SVG 不适合作为最终视觉时，输出 `structure.svg`，内容必须明确标注“结构规范稿 / Not final artwork”。

```
structure.svg 内容：
├── 角色剪影（可单色识别）
├── 头身比、五官、四肢、尾巴、配饰的定位
├── 关键色块和色值标注
├── 安全区 / 裁切区 / 图标使用区
├── 简短文字标注核心识别特征
└── 附注：最终视觉以 image.png、image.svg 或 prompts.md 生图结果为准
```

结构稿要求：

- 不追求质感，不模拟复杂光影。
- 不用大量低分辨率方块伪装精稿。
- 必须通过剪影可识别测试。
- 必须服务后续生成、复刻、图标裁切和表情延展。

### 像素 SVG 最终稿规范

```svg
<svg viewBox="0 0 48 48" width="480" height="480" xmlns="http://www.w3.org/2000/svg" shape-rendering="crispEdges">
  <!-- 每个像素是一个 1x1 的 rect -->
  <rect x="18" y="8" width="1" height="1" fill="#FF6B35"/>
  <rect x="19" y="8" width="1" height="1" fill="#FF8A4A"/>
  <!-- ... 逐像素绘制 -->
</svg>
```

- 仅当用户明确要像素 icon、游戏 sprite、favicon、低分辨率像素资产时使用。
- 如果用户只是说“像素风插画 / 像素猫 / 像素 IP”，不能自动理解为低分辨率 icon；有图片能力时按 PNG 精稿处理，SVG-only 模型按高质量 `image.svg` 处理。
- 默认使用 48x48 或 64x64 网格；16x16 / 24x24 只用于 favicon 或缩略 sprite。
- 每个像素用 `<rect>` 表示，并设置 `shape-rendering="crispEdges"`。
- 至少包含轮廓色、主色、亮部、暗部、点缀色；复杂 IP 不少于 6 个色阶。
- 需要可读的眼睛、鼻口、核心配饰和剪影，不要只做色块占位。
- 文件大小可放宽到 20KB；可读性优先于强行压缩。

### 扁平/极简 SVG 规范

- 使用基础形状（circle、rect、polygon）和 path 组合。
- 填充色建议 3-8 种，附 HEX 值。
- 可使用 linearGradient/radialGradient 实现简单渐变。
- 必须通过"剪影可识别"测试。
- 文件大小建议控制在 20KB 以内。

### 线条风 SVG 规范

- stroke 为主，fill 为辅。
- 统一线条粗细（建议 2-4px）。
- 使用 stroke-linecap="round" 保持圆润。
- 文件大小建议控制在 20KB 以内。

### 萌系Q版 / 柔和像素风处理

当风格为萌系Q版、柔和像素 IP、带渐变光影的可爱插画时，SVG 输出为**结构规范稿**而非最终交付物：

```
输出内容：
├── image.png（有生图能力时，单一主尺寸）或 image.svg（SVG-only 模型）
├── structure.svg（构图、配色、识别特征）
├── prompts.md（任何情况下都必须导出，作为复刻/迭代/跨模型生成入口）
├── palette.json
└── design-doc.md
```

structure.svg 内容：

```
├── 基础构图（头身比、五官位置、配饰位置）
├── 配色方案（主色/辅色/点缀色色块展示）
├── 核心识别特征标注（箭头+文字说明）
└── 附注："此为结构规范稿，最终质感以单一主尺寸 PNG 或 prompts.md 生图结果为准"
```

必须告知用户：`structure.svg` 展示构图、剪影和规范，不代表最终质感。建议使用 `prompts.md` 生成或复刻精稿。

## SVG 优势

- 无限缩放不损失质量
- 可用 CSS 控制样式（变色、动画）
- 可用 JavaScript 实现交互
- 文件体积小，加载快
- 支持无障碍属性（aria）

## SVG 边界

- SVG 不擅长还原柔和笔触、复杂材质、自然渐变、毛发质感、3D 光照和生成式插画细节。
- 对这类任务，强行输出 SVG 会降低 IP 观感和商业可用性。
- 若用户追求“像 ChatGPT / Midjourney 出图那样精致”，默认走单一主尺寸 PNG 精稿路线，SVG 只做结构、图标裁切、剪影、色彩和角色锁定。
- 大量 `<rect>` 组成的像素 SVG 不是通用图片生成方案；它只适合明确的低分辨率资产，不适合萌系角色主图。SVG-only 情况下应改用高质量矢量插画 `image.svg`。
