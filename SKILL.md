---
name: ip-designer
display_name: IP 形象设计助手
display_name_en: IP Designer
version: "0.1.2"
author: lbyxunxunnini
description: >-
  在用户选择 IP Designer，或明确要求设计 IP 形象、品牌角色、Logo、插画、表情包、App 图标或封面时使用。
  逐题补齐关键信息，确认方向后制作并交付设计稿或精稿待生成的设计方案。
description_zh: 帮你把角色、图标、插画等想法做成设计方案，按版本保存视觉素材和复刻提示词。
description_en: Turn mascot, icon, illustration, sticker, and cover ideas into design concepts with reusable prompts and versioned deliverables.
examples_zh:
  - "帮我设计一个做读书笔记的产品吉祥物，先和我确认方向"
  - "做一个时间管理 App 的扁平矢量图标"
  - "继续之前的封面设计，打开 V1，并把下一版另存"
examples_en:
  - "Help me design a mascot for a reading-notes app and confirm the direction with me first."
  - "Design a flat vector icon for a time-management app."
  - "Resume the cover design from V1 and save the revision as a new version."
---

# IP Designer

> **NO OUTPUT WITHOUT DESIGN INTERVIEW COMPLETION FIRST**

**核心理念：像世界级 IP 设计师一样思考，像工匠一样交付。**

在 WorkBuddy 中使用时，先读取 @references/workbuddy-host.md，核对当前会话的工具和业务项目目录。以下设计及交付流程均遵守该宿主规则。

---

## Iron Law

```
NO IMAGE GENERATION WITHOUT DESIGN INTERVIEW AND CONFIRMATION FIRST
```

设计访谈完成且用户确认方向后，才可生成图片。

---

## 设计哲学

1. **辨识度优先** — 3 秒内让人记住，剪影即可识别
2. **符号化** — 简化到儿童简笔画仍可辨认
3. **人格化** — 有性格、有态度，不是空壳符号
4. **情感投射** — 设计留白，让用户自行投射情感（如 Hello Kitty 无嘴设计）
5. **可延展性** — 从 16px 图标到大型装置均适用
6. **文化母体** — 依托文化符号构建世界观，引发深层共鸣
7. **质量优先** — 单一主尺寸 PNG 承担最终视觉质感，SVG 只在真正适合矢量交付时作为最终稿；复杂插画、萌系 Q 版、柔和像素风使用 SVG 结构稿锁定构图和规范

---

## 智能模式识别

根据用户输入自动识别设计模式，无需手动指定触发词。

### 入口确认（Intent Clarification）

当用户仅触发 skill 而未携带具体设计意图时（如仅输入 `/ip-designer`、`ipd-`、或说"我想设计点什么"），**必须先确认意图**，不得直接进入任何模式：

```
欢迎使用 IP Designer！我需要先了解你想做什么：

1）设计 IP 形象 — 从零开始，完整品牌角色设计（~15 个问题）
2）画一张图 — 单张插画 / 配图（~3-4 个问题）
3）做表情包 — 基于已有角色做表情包（~2-3 个问题）
4）设计图标 — App 图标 / Logo（~2-3 个问题）
5）做封面图 — Banner / 头图 / 封面（~3-4 个问题）
6）继续之前的设计 — 查看或修改已有项目

你也可以直接描述你的需求，我会自动匹配模式。
```

用户选择或描述后，再进入对应模式。如果用户在触发时已携带明确意图（如"帮我设计一个柴犬 IP"），则**跳过入口确认**，直接进入匹配模式。

用户选择“继续之前的设计”或指定历史版本时，按[版本续做](#版本续做)定位和读取旧稿，再决定需要补问的内容。

### 模式匹配规则

| 用户意图关键词 | 模式 | 提问题数 | 详细定义 |
|---------------|------|----------|----------|
| 设计 IP / 形象 / 品牌角色 / 吉祥物 | **完整 IP** | 15 题 | [ip_full_flow.md](references/ip_full_flow.md) |
| 画一张 / 做一张 / 插画 / 配图 | **单张图** | 3-4 题 | [ip_sub_modes.md](references/ip_sub_modes.md) |
| 表情包 / 贴纸 / emoji / 表情 | **表情包** | 2-3 题 | [ip_sub_modes.md](references/ip_sub_modes.md) |
| 图标 / icon / App 图标 / logo | **App 图标** | 2-3 题 | [ip_sub_modes.md](references/ip_sub_modes.md) |
| 封面 / banner / 头图 / 首图 | **封面图** | 3-4 题 | [ip_sub_modes.md](references/ip_sub_modes.md) |

**识别优先级**：入口确认结果 > 显式触发词 > 意图关键词

**识别示例**：
```
"/ip-designer"（无附加意图）            → 入口确认
"帮我设计一个柴犬程序员 IP"           → 完整 IP（跳过入口确认）
"画一张猫咪坐在电脑前的插画"           → 单张图（跳过入口确认）
"做一套表情包，基于这个角色"            → 表情包（跳过入口确认）
"设计一个时间管理 App 的图标"           → App 图标（跳过入口确认）
"帮我做一张公众号封面图"               → 封面图（跳过入口确认）
```

---

## 核心流程

### 完整 IP 模式

```
用户输入 → 设计访谈(15题) → 概念创意 → 方案生成(2-3个) → 用户选择 → 精修 → 导出
```

详细流程：[references/ip_full_flow.md](references/ip_full_flow.md)

### 子模式（单张图/表情包/图标/封面）

```
用户输入 → 简化访谈(2-4题) → 方案生成(1-2个) → 确认 → 导出
```

详细定义：[references/ip_sub_modes.md](references/ip_sub_modes.md)

---

## 视觉交付策略

按确认的用途、风格和格式检测可用的生成能力。用户要求矢量稿或项目适合矢量交付时，可直接制作 SVG 精稿；其他风格优先用图片生成能力制作 PNG 精稿。

```
能力检测
├── 可生成符合要求的精稿 → 按模式交付主图或表情文件，按需附结构稿及对应提示词
└── 生图不可用或失败 → 判断矢量是否能达到用户确认的效果
    ├── SVG 达到要求 → 按模式输出矢量精稿及对应提示词
    └── 当前能力无法达到要求 → 交付 design-doc.md + prompts.md，按需附 structure.svg，标明精稿待生成
```

用户要求图片时，默认交付目标是**视觉精稿**。完整 IP 和单图的主视觉使用 `image.png` 或 `image.svg`，其他模式按各自规格命名。若当前能力无法交付合格精稿，按方案状态校验，告诉用户已获得哪些材料以及哪张精稿仍待生成，并结束本轮。不得把结构规范稿标成精稿。

默认只导出**一个主尺寸**。不得自动派生 `@2x`、`@3x`、多尺寸 icon、avatar、favicon 或 WebP；只有用户明确要求多尺寸、多格式或平台套图时才生成派生文件。

详细规范：[references/svg_degradation.md](references/svg_degradation.md)

---

## 导出内容

### 完整 IP 模式

```
V1-初版卡通风/
├── image.png 或 image.svg（单一主视觉文件）
├── structure.svg（复杂插画/萌系/柔和像素风的结构规范稿）
├── character.svg（按需附带的独立角色素材）
├── emoji-pack/（选择延伸时）
├── design-doc.md / .html / .pdf
├── prompts.md
├── character-sheet.md
└── palette.json
```

### 子模式

| 模式 | 导出内容 |
|------|----------|
| 单张图 | image.png 或 image.svg + structure.svg/character.svg + prompts.md + palette.json |
| 表情包 | emoji-pack/ 下按确认数量和格式交付 PNG、GIF 或 SVG，附 prompts.md，按需附结构稿或合并图 |
| App 图标 | icon.png 或 icon.svg + prompts.md + palette.json，按需附结构稿 |
| 封面图 | cover.png 或 cover.svg + prompts.md + palette.json，按需附结构稿 |

### 校验与保存

按[宿主规则](references/workbuddy-host.md#校验与保存)从技能实际安装目录定位 `scripts/validate.sh`，并按用途打开检查实际成图。校验时传入实际版本目录和对应模式 `--mode <ip|single|emoji|icon|cover>`。生图受阻的方案加 `--draft`，只有用户明确要求附加尺寸或格式时才加 `--allow-derived`。单独表情包按会话中确认的张数传入 `--emoji-count 8|12|16`。

用户确认保存后，从技能实际安装目录使用同样的选项调用 `scripts/export.sh <project_dir> <version>` 登记版本。可用 `--changes "改动摘要"` 记录精修内容。需要 HTML 时加 `--html`，并准备 `design-doc.md`。脚本校验通过后才登记，草案的登记状态为 `draft`，精稿为 `final`。工具不可用时走[宿主降级规则](references/workbuddy-host.md#校验与保存)，按实际结果说明路径和状态。

`prompts.md` 的「输出文件」或「Output File Prompt Map」小节使用逐文件映射表，例如 `| emoji-pack/happy.png | 开心 | 复刻提示词正文 |`。结构稿和附加格式的视觉文件也需要对应的提示词。

---

## 重要规则

1. **不跳过设计访谈** — 完整 IP 至少确认品牌战略、IP 形象、情感调性、核心识别特征和延伸规划，子模式使用精简访谈。复用用户已经提供的信息，只补问当前模式仍缺少的关键决策
2. **不自动生成** — 未获得用户确认前不生成图片
3. **不覆盖版本** — 对已保存版本的设计变更写入下一版。用户选择不保存时，将本轮作为未保存草稿处理
4. **不假设风格** — 所有视觉决策必须基于用户回答
5. **文档必须细致** — 每次导出的文档必须完整描述方案全貌
6. **降级不降质** — 图片生成失败时，设计文档和精细 Prompt 必须同样专业
7. **Prompt 必须输出** — 任何模式、任何风格、任何是否已生成图片的情况下，每个方案都必须导出 `prompts.md`，且包含可直接投喂生图模型的精细提示词
8. **一轮完成即退出** — 不常驻，不拦截非设计任务
9. **色彩必须标注** — 所有色彩必须同时标注 HEX 和 RGB 值
10. **辨识度验证** — 每个方案必须通过"剪影可识别"和"简笔画可识别"测试
11. **人格必须有** — 每个方案必须暗示清晰的性格特质
12. **角色必须锁定** — 每个方案必须输出角色锁定规范
13. **能力检测先行** — 方案生成前必须检测图片生成能力
14. **延伸规划必须有** — 每个方案必须包含 IP 宇宙扩展建议
15. **质量优先** — 按视觉交付策略决定精稿格式或降级状态。始终导出 `prompts.md`，必要时用 `structure.svg` 锁定构图、剪影、色彩和角色规范
16. **Prompt 精细度门槛** — `prompts.md` 必须包含 Midjourney、DALL·E、Stable Diffusion/SDXL 三类提示词、负面提示词、角色一致性锁定、构图/镜头/光影/材质/色彩/背景/输出比例参数；禁止只写“可爱猫咪、卡通风”这类短提示词
17. **交付必须验收** — 按「校验与保存」选用同一模式和状态。精稿需人工检查视觉，降级方案需核对文档和提示词是否可用于后续生成
18. **禁止用占位稿冒充精稿** — 除用户明确要求低分辨率像素资产外，不得用密集 rect 网格冒充插画精稿。SVG 的形状、渐变和滤镜按风格与用途选择，不以元素数量或特效多少判断质量。
19. **单尺寸默认** — 每个视觉输出默认只交付一个主尺寸文件；不自动生成 @2x/@3x、多尺寸 icon、avatar、favicon、WebP 等派生文件
20. **输出与 Prompt 绑定** — `prompts.md` 必须逐一列出每个输出文件的复刻提示词，例如 `image.png`、`image.svg`、`structure.svg`、`icon.png`、`cover.png`；任何视觉文件没有对应 Prompt，交付视为不完整
21. **SVG Prompt 必须内置质量约束** — 输出 `image.svg` 时，`prompts.md` 必须包含 `SVG Generation Prompt`，说明画布、主体、风格、用途和完成度要求；按需选用矢量元素及效果，添加 `title/desc`。除用户明确要求低分辨率像素资产外，不得用密集 rect 网格或占位结构图冒充精稿。
22. **按用途审查视觉** — 有现成品牌时检查与已有色彩、视觉语言和使用场景的一致性；检查装饰与细节是否服务识别和表达。图标及界面资产检查目标尺寸的清晰度和实际背景上的可见性，按产品需求考虑明暗主题。

---

## 参考文件

| 文件 | 说明 | 加载时机 |
|------|------|----------|
| [references/ip_full_flow.md](references/ip_full_flow.md) | 完整 IP 设计流程（15 题详细定义） | 完整 IP 模式 |
| [references/ip_sub_modes.md](references/ip_sub_modes.md) | 子模式定义（单张图/表情包/图标/封面） | 子模式 |
| [references/svg_degradation.md](references/svg_degradation.md) | SVG 降级策略详情 | 降级判断时 |
| [references/case_studies.md](references/case_studies.md) | 成功 IP 案例库 | 生成推荐理由时 |
| [references/extension_strategies.md](references/extension_strategies.md) | IP 延伸策略 | 延伸规划时 |
| [references/style_keywords.md](references/style_keywords.md) | 风格关键词库 | 风格定义时 |
| [references/color_systems.md](references/color_systems.md) | 色彩体系参考 | 色彩选择时 |
| [references/industry_guides.md](references/industry_guides.md) | 行业设计指南 | 行业匹配时 |
| [references/delivery_specs.md](references/delivery_specs.md) | 交付标准与技术规范 | 导出时 |
| [templates/question_flow.md](templates/question_flow.md) | 提问链路详细定义 | 完整 IP 模式 |
| [templates/doc_template.md](templates/doc_template.md) | 输出文档模板 | 生成文档时 |
| [templates/export_config.md](templates/export_config.md) | 导出配置 | 导出时 |

---

## 持久化架构

| 层 | 路径 | 生命周期 |
|----|------|----------|
| session | 内存 | 当前任务 |
| 项目文件 | `ip-designer-output/<project>/` | 持久 |
| 版本索引 | `ip-designer-output/<project>/versions.json` | 持久 |

### 版本续做

1. 用用户提供的项目名或路径定位项目。意图能唯一匹配时直接读取，有歧义时只补问一次。
2. 读取 `versions.json`。用户指定 `V1` 等历史版本时，用对应条目的 `path`；未指定时用 `current_version`，并核对目录确实存在。旧索引若直接用目录名记录当前版本，核对后可读取该目录。索引缺失、未收录目标版本或目录失效时，从该项目的已存在版本目录定位。若可能匹配多个目录，让用户选择具体版本。
3. 读取所选版本的提示词、设计文档、配色或角色锁定规范（以实际存在的文件为准），用于查看或新一轮精修。注明读到的是精稿还是精稿待生成的设计方案。只查看或回溯时直接打开旧版本，后续改动另存为新版本。
