# IP Designer 项目摘要

## 定位与技术

IP 形象、品牌角色、Logo、图标、插画、表情包和封面设计的 skill。主要由 Markdown 指令与参考资料组成，使用 Bash 脚本处理导出和完整性检查。

## 结构与核心模块

- `SKILL.md`：模式识别、设计流程、视觉交付和质量规则。
- `references/`：完整 IP 和子模式流程、风格、色彩、交付及 SVG 降级参考。
- `templates/`：提问、设计文档与导出配置模板。
- `scripts/export.sh`：设计版本导出辅助；`scripts/validate.sh`：交付完整性检查；`scripts/release_checks/metadata.sh`：版本元数据检查。
- `README.md`、`QUICKSTART.md`、`CHEATSHEET.md`：使用说明；`VERSION`、`.skillhub.json`、`CHANGELOG.md`：版本与发布记录。

## 运行与检查

- 导出辅助：`bash scripts/export.sh <project_dir> <version>`。
- 检查交付：`bash scripts/validate.sh <version_dir>`。
- 检查版本元数据：`bash scripts/release_checks/metadata.sh`。
- 项目未发现需要构建的应用或统一测试命令。

## 约定与当前状态

- `SKILL.md` 描述完整 IP 及单张图、表情包、图标和封面模式；默认单一主尺寸，交付提示词与视觉文件对应。
- `VERSION` 为 `v0.1.0`。仓库存在未跟踪的 `CLAUDE.md`，应保留其现有内容。
- 文档存在待核实的不一致：README 描述多尺寸导出，而 `SKILL.md` 默认单尺寸；`.skillhub.json` 和 `CHANGELOG.md` 的项目描述与实际 IP 形象设计定位不符。
- `scripts/export.sh` 生成的 HTML 包含待手动填充的占位内容；`scripts/validate.sh` 对 SVG 元素数量和部分交付文件名有固定要求，适用性需结合具体模式检查。
